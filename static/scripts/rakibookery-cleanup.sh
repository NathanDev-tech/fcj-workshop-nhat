#!/usr/bin/env bash
# RakiBookery cleanup (CloudFormation-based). DRY-RUN by default: nothing is changed
# unless --confirm is passed. Scope: account 987989461846, region ap-southeast-1.
#
# Usage:
#   ./rakibookery-cleanup.sh --backup-bucket NAME            # dry run (read-only)
#   ./rakibookery-cleanup.sh --backup-bucket NAME --confirm  # execute
# Optional (all OFF by default):
#   --include-extras   delete non-stack Lambdas / API / log groups (see EXTRAS below)
#   --include-network  delete NAT gateway, release its EIP, delete VPC if EMPTY
#   --delete-automated-backups  also delete RDS automated backups (default: KEEP them)
#   --profile NAME     AWS CLI profile (default: aws-1)
# NEVER touched: IAM users, shared roles, Bedrock resources, cf-templates-*/elasticbeanstalk-*
# buckets, manual/final snapshots, the backup bucket.
set -uo pipefail

ACCOUNT=987989461846; REGION=ap-southeast-1; PROFILE=aws-1
DB=rakibookery-db-instance
VPC=vpc-08044b94fc7838a77; NAT=nat-0124e1eac14458ad6
BUCKETS=(rakibookery-prod-static-$ACCOUNT rakibookery-prod-media-$ACCOUNT rakibookery-prod-logs-$ACCOUNT)
# Deletion order matters: data-prep exports are used by the others, so it goes last.
STACKS=(rakibookery-cdn-monitoring rakibookery-prod-edge rakibookery-compute)
EXTRA_LAMBDAS=(rakibookery-assistant raki-update-db rakibookery-prod-admin-notify)
EXTRA_API_NAME=raki-chatbot-api
EXTRA_LOGS=(/aws/lambda/rakibookery-assistant /aws/lambda/raki-update-db /aws/lambda/rakibookery-prod-admin-notify /aws/lambda/rakibookery-prod-image-process /aws/lambda/rakibookery-prod-notify)

CONFIRM=0; BACKUP_BUCKET=""; EXTRAS=0; NETWORK=0; DEL_AUTO=0
while [ $# -gt 0 ]; do case $1 in
  --confirm) CONFIRM=1;; --backup-bucket) BACKUP_BUCKET=$2; shift;;
  --include-extras) EXTRAS=1;; --include-network) NETWORK=1;;
  --delete-automated-backups) DEL_AUTO=1;; --profile) PROFILE=$2; shift;;
  *) echo "unknown arg $1"; exit 2;; esac; shift; done

export AWS_PAGER="" AWS_PROFILE=$PROFILE AWS_DEFAULT_REGION=$REGION
log(){ echo "[$(date +%T)] $*"; }
# run: executes only with --confirm, otherwise prints
run(){ if [ $CONFIRM = 1 ]; then log "RUN: $*"; "$@" || { log "FAILED: $*"; FAILED+=("$*"); }; else log "DRY-RUN: $*"; fi; }
FAILED=()

[ "$(aws sts get-caller-identity --query Account --output text)" = "$ACCOUNT" ] || { echo "Wrong account"; exit 1; }
[ -n "$BACKUP_BUCKET" ] || { echo "--backup-bucket is required (S3 data is copied there before deletion)"; exit 1; }
case "$BACKUP_BUCKET" in rakibookery-prod-*) echo "Backup bucket must not be a project bucket being deleted"; exit 1;; esac
[ $CONFIRM = 1 ] && { read -r -p "Type DELETE-RAKIBOOKERY to proceed: " a; [ "$a" = DELETE-RAKIBOOKERY ] || exit 1; }

# ---------- Phase 1: backups ----------
log "== Phase 1: backups"
SNAP=rakibookery-final-$(date +%Y%m%d-%H%M)
if aws rds describe-db-instances --db-instance-identifier $DB >/dev/null 2>&1; then
  run aws rds create-db-snapshot --db-instance-identifier $DB --db-snapshot-identifier $SNAP
  [ $CONFIRM = 1 ] && { aws rds wait db-snapshot-available --db-snapshot-identifier $SNAP && log "snapshot $SNAP available" || { log "snapshot failed - abort"; exit 1; }; }
fi
if ! aws s3api head-bucket --bucket "$BACKUP_BUCKET" 2>/dev/null; then
  run aws s3api create-bucket --bucket "$BACKUP_BUCKET" --region $REGION --create-bucket-configuration LocationConstraint=$REGION
fi
for b in "${BUCKETS[@]}"; do
  aws s3api head-bucket --bucket $b >/dev/null 2>&1 || continue
  log "$b versioning: $(aws s3api get-bucket-versioning --bucket $b --query Status --output text)"
  run aws s3 sync s3://$b s3://$BACKUP_BUCKET/$b/ --only-show-errors
  if [ $CONFIRM = 1 ]; then # verify copy before any deletion
    S=$(aws s3 ls s3://$b --recursive --summarize | tail -2 | tr '\n' ' ')
    D=$(aws s3 ls s3://$BACKUP_BUCKET/$b/ --recursive --summarize | tail -2 | tr '\n' ' ')
    log "source: $S | backup: $D"
    [ "$S" = "$D" ] || { log "Backup mismatch for $b - abort"; exit 1; }
  fi
done

# ---------- Phase 2: CloudFormation stacks (edge/CDN/compute) ----------
log "== Phase 2: stacks"
del_stack(){ aws cloudformation describe-stacks --stack-name $1 >/dev/null 2>&1 || { log "stack $1 absent"; return; }
  run aws cloudformation delete-stack --stack-name $1
  [ $CONFIRM = 1 ] && { aws cloudformation wait stack-delete-complete --stack-name $1 || { log "stack $1 did not delete: $(aws cloudformation describe-stack-events --stack-name $1 --query 'StackEvents[?ResourceStatus==`DELETE_FAILED`].[LogicalResourceId,ResourceStatusReason]|[0]' --output text)"; FAILED+=("stack $1"); }; }; }
for s in "${STACKS[@]}"; do del_stack $s; done

# ---------- Phase 3: RDS (before data-prep: its SG is attached to the DB) ----------
log "== Phase 3: RDS"
if aws rds describe-db-instances --db-instance-identifier $DB >/dev/null 2>&1; then
  PROT=$(aws rds describe-db-instances --db-instance-identifier $DB --query 'DBInstances[0].DeletionProtection' --output text)
  [ "$PROT" = True ] && log "Deletion protection is ON - script will NOT change it; disable manually if intended"
  if [ "$PROT" != True ]; then
    if [ $DEL_AUTO = 1 ]; then KEEP=(); else KEEP=(--no-delete-automated-backups); fi
    run aws rds delete-db-instance --db-instance-identifier $DB --final-db-snapshot-identifier rakibookery-predelete-$(date +%Y%m%d-%H%M) "${KEEP[@]}"
    [ $CONFIRM = 1 ] && aws rds wait db-instance-deleted --db-instance-identifier $DB
  fi
fi

# ---------- Phase 4: empty buckets (incl. versions), then data-prep stack ----------
log "== Phase 4: buckets + data-prep"
empty_bucket(){ b=$1; aws s3api head-bucket --bucket $b >/dev/null 2>&1 || return
  log "emptying $b (all versions) - verified backed up in Phase 1"
  [ $CONFIRM = 1 ] || { log "DRY-RUN: empty $b"; return; }
  aws s3 rm s3://$b --recursive --only-show-errors
  while :; do
    J=$(aws s3api list-object-versions --bucket $b --max-items 1000 --query '{Objects: [Versions,DeleteMarkers][].{Key:Key,VersionId:VersionId}}' --output json)
    echo "$J" | grep -q '"Key"' || break
    aws s3api delete-objects --bucket $b --delete "$J" >/dev/null || break
  done; }
for b in "${BUCKETS[@]}"; do empty_bucket $b; done
del_stack rakibookery-data-prep

# ---------- Phase 5: optional extras (outside stacks) ----------
if [ $EXTRAS = 1 ]; then
  log "== Phase 5: extras"
  for f in "${EXTRA_LAMBDAS[@]}"; do aws lambda get-function --function-name $f >/dev/null 2>&1 && run aws lambda delete-function --function-name $f; done
  for id in $(aws apigatewayv2 get-apis --query "Items[?Name=='$EXTRA_API_NAME'].ApiId" --output text); do run aws apigatewayv2 delete-api --api-id $id; done
  for g in "${EXTRA_LOGS[@]}"; do aws logs describe-log-groups --log-group-name-prefix $g --query 'logGroups[0].logGroupName' --output text | grep -qx "$g" && run aws logs delete-log-group --log-group-name $g; done
  log "IAM roles (rakibookery-lambda-role, github-rakibookery-deploy, RakiBookery-AI-Handler-*, raki-update-db-role-*, rakibookery-assistant-role-*) NOT deleted: review manually."
fi

# ---------- Phase 6: optional network ----------
if [ $NETWORK = 1 ]; then
  log "== Phase 6: network"
  EIP=$(aws ec2 describe-nat-gateways --nat-gateway-ids $NAT --query 'NatGateways[0].NatGatewayAddresses[0].AllocationId' --output text 2>/dev/null)
  run aws ec2 delete-nat-gateway --nat-gateway-id $NAT
  [ $CONFIRM = 1 ] && aws ec2 wait nat-gateway-deleted --nat-gateway-ids $NAT
  [ -n "$EIP" ] && [ "$EIP" != None ] && run aws ec2 release-address --allocation-id $EIP
  N=$(aws ec2 describe-network-interfaces --filters Name=vpc-id,Values=$VPC --query 'length(NetworkInterfaces)' --output text)
  if [ "$N" != 0 ]; then log "VPC $VPC still has $N network interfaces (other workloads?) - NOT deleting VPC"
  else
    for r in vpc-endpoints; do for e in $(aws ec2 describe-vpc-endpoints --filters Name=vpc-id,Values=$VPC --query 'VpcEndpoints[].VpcEndpointId' --output text); do run aws ec2 delete-vpc-endpoints --vpc-endpoint-ids $e; done; done
    for i in $(aws ec2 describe-internet-gateways --filters Name=attachment.vpc-id,Values=$VPC --query 'InternetGateways[].InternetGatewayId' --output text); do run aws ec2 detach-internet-gateway --internet-gateway-id $i --vpc-id $VPC; run aws ec2 delete-internet-gateway --internet-gateway-id $i; done
    for s in $(aws ec2 describe-subnets --filters Name=vpc-id,Values=$VPC --query 'Subnets[].SubnetId' --output text); do run aws ec2 delete-subnet --subnet-id $s; done
    for t in $(aws ec2 describe-route-tables --filters Name=vpc-id,Values=$VPC --query 'RouteTables[?Associations[0].Main!=`true`].RouteTableId' --output text); do run aws ec2 delete-route-table --route-table-id $t; done
    for g in $(aws ec2 describe-security-groups --filters Name=vpc-id,Values=$VPC --query 'SecurityGroups[?GroupName!=`default`].GroupId' --output text); do run aws ec2 delete-security-group --group-id $g; done
    run aws ec2 delete-vpc --vpc-id $VPC
  fi
fi

# ---------- Phase 7: verification ----------
log "== Verification (read-only)"
aws cloudformation list-stacks --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE DELETE_FAILED --query 'StackSummaries[?contains(StackName,`rakibookery`)].[StackName,StackStatus]' --output text
aws rds describe-db-instances --query 'DBInstances[].[DBInstanceIdentifier,DBInstanceStatus]' --output text
aws ec2 describe-nat-gateways --filter Name=state,Values=available --query 'NatGateways[].NatGatewayId' --output text
aws ec2 describe-addresses --query 'Addresses[?AssociationId==null].AllocationId' --output text
aws ec2 describe-volumes --filters Name=status,Values=available --query 'Volumes[].VolumeId' --output text
aws cloudfront list-distributions --query 'DistributionList.Items[?contains(Comment,`rakibookery`)].Id' --output text
aws s3api list-buckets --query 'Buckets[?contains(Name,`rakibookery`)].Name' --output text
[ ${#FAILED[@]} -gt 0 ] && { log "FAILED STEPS:"; printf ' - %s\n' "${FAILED[@]}"; }
log "Done. $([ $CONFIRM = 1 ] && echo EXECUTED || echo 'DRY-RUN only - nothing was changed.')"