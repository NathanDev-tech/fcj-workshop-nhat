---
title: "Week 8 Worklog"
date: 2026-09-21
weight: 8
chapter: false
pre: " <b> 1.8. </b> "
---

### Week 8 Objectives:

* Learn how to manage EC2 instances centrally with AWS Systems Manager.
* Learn Patch Manager and Run Command.
* Understand Infrastructure as Code with AWS CloudFormation.
* Learn CloudFormation templates, stacks, parameters, resources and outputs.
* Understand VPC Flow Logs and their role in network monitoring.
* Practice monitoring AWS infrastructure, then check and clean up resources after each lab.

### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 2 |  | 21/09/2026 | 21/09/2026 |  |
| 3 |  | 22/09/2026 | 22/09/2026 |  |
| 4 | - AWS Systems Manager - Patch Manager and Run Command. | 23/09/2026 | 23/09/2026 | [AWS Systems Manager](https://000031.awsfcaj.com/vi/) |
| 5 | - AWS CloudFormation - Infrastructure as Code. | 24/09/2026 | 24/09/2026 | [AWS CloudFormation](https://000037.awsfcaj.com/vi/) |
| 6 | - VPC Flow Logs - Network Monitoring. | 25/09/2026 | 25/09/2026 | [VPC Flow Logs](https://000074.awsfcaj.com/vi/) |

### Week 8 Achievements:

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ Learned how AWS Systems Manager manages multiple EC2 instances from one place.
<br>&emsp;&emsp;○ Practiced configuring IAM Role for EC2 and registering instances as managed nodes in Systems Manager.
<br>&emsp;&emsp;○ Practiced Patch Manager using the Scan and install option to manage patches on Windows EC2 instances.
<br>&emsp;&emsp;○ Practiced Run Command with AWS-RunPowerShellScript and executed commands on multiple managed instances.
<br>&emsp;&emsp;○ Learned how Systems Manager can reduce the need to manage EC2 instances individually.

&emsp;◉ Thursday:
<br>&emsp;&emsp;○ Studied AWS CloudFormation and the Infrastructure as Code approach.
<br>&emsp;&emsp;○ Used AWS CloudShell to work with CloudFormation.
<br>&emsp;&emsp;○ Learned the main CloudFormation template sections including Parameters, Resources and Outputs.
<br>&emsp;&emsp;○ Created a CloudFormation template containing Security Group, IAM Role, Instance Profile and EC2 resources.
<br>&emsp;&emsp;○ Used cfn-lint to validate the CloudFormation template before deployment.
<br>&emsp;&emsp;○ Created a CloudFormation Stack and checked the deployment result.

&emsp;◉ Friday:
<br>&emsp;&emsp;○ Studied how to monitor network traffic with VPC Flow Logs.
<br>&emsp;&emsp;○ Created and configured VPC Flow Logs for the workshop environment.
<br>&emsp;&emsp;○ Configured CloudWatch Logs as the destination for VPC Flow Logs.
<br>&emsp;&emsp;○ Learned to use Flow Logs to check traffic and look into Security Group issues.
<br>&emsp;&emsp;○ Reviewed the relationship between VPC, Network Interface, VPC Flow Logs and CloudWatch Logs.
<br>&emsp;&emsp;○ Reviewed and cleaned up AWS resources after completing the workshop.
