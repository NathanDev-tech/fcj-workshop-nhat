---
title : "Clean up"
date : 2024-01-01
weight : 7
chapter : false
pre : " <b> 5.6. </b> "
---

## Objectives

After completing the RakiBookery project, our team reviewed the AWS resources that had been used for the application. The purpose of this cleanup was to remove resources that were no longer needed, reduce possible AWS charges, and keep important project data safe. our team also needed to make sure that resources shared with other projects were not affected.

&emsp;&#8211; **AWS account:** `987989461846`
<br>&emsp;&#8211; **Main region:** `ap-southeast-1` (Singapore)
<br>&emsp;&#8211; **Other region:** CloudFront and the CloudWatch Dashboard were located in `us-east-1`.
<br>&emsp;&#8211; **Cleanup script:** `rakibookery-cleanup.sh`. The script uses AWS CLI and CloudFormation. It runs in dry-run mode by default, so it does not make changes unless the `--confirm` option is provided.

**Download:** {{< download "scripts/rakibookery-cleanup.sh" "rakibookery-cleanup.sh" >}}

---

## 1. AWS resource inventory

our team checked the AWS account on 30/11/2026 and recorded the resources that appeared to be related to RakiBookery. our team grouped them by service so that our team could review their purpose and decide what action was appropriate.

&emsp;&#8211; **CloudFormation:** Four stacks were identified: `rakibookery-prod-edge`, `rakibookery-compute`, `rakibookery-data-prep`, and `rakibookery-cdn-monitoring`.
<br>&emsp;&#8211; **Compute:** The resources included the ECS cluster and services named `rakibookery-prod-*`, the Application Load Balancer `rakibookery-prod-edge-alb`, a Target Group, and the ECR repository `rakibookery/php-app`.
<br>&emsp;&#8211; **Networking:** The project used VPC `vpc-08044b94fc7838a77` (`RakiBookery-vpc-01`), together with subnets, route tables, an Internet Gateway, security groups, three VPC endpoints, NAT Gateway `nat-0124e1eac14458ad6`, and three Elastic IP addresses. The NAT Gateway and Elastic IP addresses were important to review because they could continue to generate charges.
<br>&emsp;&#8211; **Database:** The account contained the RDS MySQL instance `rakibookery-db-instance` (`db.t4g.micro`), 11 automated snapshots, and the Secrets Manager secret `rakibookery/prod/rds/credentials`.
<br>&emsp;&#8211; **Amazon S3:** The buckets included `rakibookery-prod-static-…`, `rakibookery-prod-media-…` (with versioning enabled), `rakibookery-prod-logs-…`, and `rakibookery-bedrock-…`.
<br>&emsp;&#8211; **Content delivery:** Two CloudFront distributions were found: `E37AXMCR8I32ZB` and `EL1LL96GOXSJG`. The related resources also included an Origin Access Identity (OAI) and a CloudWatch Dashboard.
<br>&emsp;&#8211; **Serverless services:** The Lambda functions included `rakibookery-assistant`, `rakibookery-prod-image-process`, `rakibookery-prod-notify`, `rakibookery-prod-admin-notify`, and `raki-update-db`. our team also found the API Gateway API `raki-chatbot-api` and the SNS topic `rakibookery-prod-notifications`.
<br>&emsp;&#8211; **Logs and alarms:** The account contained Lambda log groups, the `/ecs/rakibookery-prod` log group, and four Auto Scaling alarms.
<br>&emsp;&#8211; **IAM:** Several roles had project-related names, including `rakibookery-*`, `RakiBookery-AI-Handler-*`, `raki-update-db-role-*`, and `github-rakibookery-deploy`.
<br>&emsp;&#8211; **Resources with uncertain ownership:** These included the secret `raki-bookery/bedrock-api-key`, the Bedrock Knowledge Base role and log group, `ecsTaskExecutionRole`, `rds-monitoring-role`, `VPC-FlowLogs-CloudWatch-Role`, buckets matching `cf-templates-*` and `elasticbeanstalk-*`, and an IAM user. our team marked these resources for further review rather than assuming that they belonged only to RakiBookery.

our team did not find DynamoDB, Kinesis, AWS Glue, or Amazon Redshift resources in `ap-southeast-1`. I also did not find resources tagged as RakiBookery in `us-west-2`, `ap-southeast-2`, `ap-northeast-1`, or `eu-west-1`.

> **Follow-up check:** A second check, performed a few minutes after the first audit, showed that the four CloudFormation stacks, the RDS instance, all automated RDS snapshots, the ECS cluster, and the NAT Gateway no longer existed. The cleanup script had not caused this change. our team therefore needed to find out which person or process had removed them and check whether any manual RDS snapshot or database export was still available. The AWS account should be audited again before the script is run.
>
> At the time of the second check, the following resources were still present: two CloudFront distributions, four S3 buckets, Lambda functions, API Gateway, IAM roles, and the VPC.

## 2. Resource review categories

To make the cleanup process easier to manage, our team divided the resources into three categories:

&emsp;&#8211; **Category A. Suitable for deletion:** Resources confirmed to be used only by RakiBookery, such as its CloudFormation stacks, ECS resources, ALB, CloudFront distributions, Lambda functions, and related logs.
<br>&emsp;&#8211; **Category B. Back up before deletion:** Resources that may contain important project data, including the RDS database, S3 buckets, and snapshots. Their contents should be checked and backed up before removal.
<br>&emsp;&#8211; **Category C. Require confirmation:** Resources that may be shared or whose ownership is unclear, such as IAM resources and shared networking components. The script does not delete IAM roles, Bedrock resources, manual snapshots, or shared buckets.

This classification helped our team avoid deleting resources before confirming their purpose and ownership.

## 3. Cleanup order in the script

The script follows a specific order because some AWS resources depend on others.

1. **Create backups:** If the RDS instance still exists, the script creates a final snapshot. It also copies each project S3 bucket to a separate backup bucket and compares the source and backup results. The process stops if the comparison does not match.

2. **Delete CloudFormation stacks:** The script deletes `rakibookery-cdn-monitoring`, followed by `rakibookery-prod-edge` and `rakibookery-compute`.

3. **Remove the RDS instance:** The script deletes the database instance after creating a final snapshot. Automated backups are kept by default. The script does not turn off deletion protection automatically.

4. **Clean up S3 and the data-preparation stack:** The script removes objects from the selected buckets, including object versions and delete markers. It then deletes the `rakibookery-data-prep` stack. This stack is handled last because other stacks use its exports.

5. **Remove additional resources (optional):** With `--include-extras`, the script can delete Lambda functions, API Gateway, and log groups that are not managed by a CloudFormation stack.

6. **Clean up networking resources (optional):** With `--include-network`, the script can delete the NAT Gateway, release its Elastic IP address, and delete the VPC only if no network interfaces remain.

7. **Verify the remaining resources:** At the end, the script performs read-only checks for remaining CloudFormation stacks, RDS instances, NAT Gateways, unattached Elastic IP addresses, available EBS volumes, CloudFront distributions, and S3 buckets.

## 4. Steps to run the cleanup script

### Step 1. Check the current AWS resources again

Before running the script, our team needs to perform another inventory because some resources disappeared after the first audit. our team also needs to check whether any manual RDS snapshots or database exports remain and decide whether the database data needs to be restored or kept.

### Step 2. Review resources in Category C

our team needs to confirm the ownership of resources that may be shared or may belong to another service.

&emsp;&#8211; Are the Bedrock resources used only by RakiBookery?
<br>&emsp;&#8211; Which IAM roles were created specifically for this project and can be removed?
<br>&emsp;&#8211; Should the automated RDS backups be kept?

These questions should be answered before deleting any of these resources.

### Step 3. Upload the script to AWS CloudShell

Download `rakibookery-cleanup.sh` using the **Download** button above, then upload it to AWS CloudShell.

1. Open **AWS CloudShell** from the AWS Management Console toolbar (the terminal icon at the top right).

2. In the CloudShell toolbar, choose **Actions → Upload file**, select `rakibookery-cleanup.sh`, and click **Upload**.

3. Confirm the file is present and grant execute permission:

```bash
ls -l rakibookery-cleanup.sh
chmod +x rakibookery-cleanup.sh
```

### Step 4. Run the script in dry-run mode

First, run the script without `--confirm`:

```bash
./rakibookery-cleanup.sh \
  --backup-bucket rakibookery-archive-987989461846 \
  --include-extras \
  --include-network
```

In this mode, the script displays the actions it would perform but does not execute the deletion commands. we should review every `DRY-RUN:` message and compare it with the latest resource inventory.

### Step 5. Execute the cleanup

Only after checking the dry-run output, confirming the backup bucket, and reviewing the resources, can we run the script with `--confirm`:

```bash
./rakibookery-cleanup.sh \
  --backup-bucket rakibookery-archive-987989461846 \
  --include-extras \
  --include-network \
  --confirm
```

The script also asks us to enter `DELETE-RAKIBOOKERY` before it proceeds.

The `--delete-automated-backups` option should only be added if we have confirmed that the automated RDS backups are no longer needed.

### Step 6. Review resources that need manual cleanup

Some resources are intentionally not removed by the script. After confirming that they belong only to RakiBookery and are no longer needed, our team can review the related IAM roles and the Bedrock secret manually. The backup bucket should also be removed only after we have confirmed that the backup data is no longer required.

### Step 7. Verify the cleanup

After the script finishes, we should review the `Verification` output and check the AWS account again. our team can also open **Billing → Cost Explorer** a few days later to review charges related to NAT Gateway, Elastic IP, EBS, CloudFront, and S3.

---

## 5. Costs and risks

During the review, our team identified several resources that could continue to generate charges if they were left running:

&emsp;&#8211; The NAT Gateway, Elastic IP addresses, ALB, ECS, and RDS were among the main resources to review for ongoing costs.
<br>&emsp;&#8211; The backup bucket created for this process can also generate S3 storage charges while it contains data.
<br>&emsp;&#8211; The S3 media bucket has versioning enabled. Removing objects from a versioned bucket requires checking and removing object versions and delete markers as well. The backup should be verified before this data is permanently removed.

For these reasons, our team should check the resource list and backup results carefully before confirming the deletion.

## 6. Conclusion

Throughout the RakiBookery project, our team had the opportunity to learn and apply various AWS services to build, deploy, and operate the application. We worked with services such as Amazon EC2, Amazon RDS, Amazon S3, Amazon CloudFront, Amazon ECS, AWS Lambda, Amazon API Gateway, Amazon CloudWatch, and other AWS services to develop the system.

After completing the deployment tasks, our team reviewed the AWS resources used by the project. We classified these resources based on their usage and cleanup requirements, identifying which resources could be deleted, which required backups, and which needed further inspection to avoid affecting shared services.

In addition, our team developed the `rakibookery-cleanup.sh` script using AWS CLI and CloudFormation to support the resource cleanup process. The script uses dry-run mode by default, allowing us to review the planned operations before executing any deletion commands. We also considered the importance of backing up RDS and S3 data and checking the remaining resources after cleanup.

Through this project, our team gained a better understanding of AWS infrastructure deployment and management, the relationships between different AWS services, and the importance of cost management, data protection, and resource monitoring after a project is completed. It also provided an opportunity to apply our academic knowledge to a practical project and gain more experience working with Cloud Computing.

Overall, the RakiBookery project helped our team strengthen our AWS knowledge and improve our skills in deploying, managing, and troubleshooting cloud infrastructure.