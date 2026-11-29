---
title: "Week 16 Worklog"
date: 2026-11-16
weight: 16
chapter: false
pre: " <b> 1.16. </b> "
---

### Week 16 Objectives:

* Draft and refine the RakiBookery technical report and workshop documentation, ensuring the content matches the project's AWS architecture and implementation sequence.
* Complete the Amazon Bedrock Agent setup for RakiBookery, building on the bookstore information Knowledge Base prepared in Week 14.
* Finish Section 5.2 – Prerequisites on Tuesday, 17 November 2026.
* Finish Section 5.3 – Design and Build Infrastructure on AWS on Wednesday, 18 November 2026, following all five subsections in the workshop outline.
* Standardize the documentation of prerequisites, IAM service permissions, implementation steps, and component relationships while distinguishing writing the documentation from provisioning new AWS resources.

### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 2 | - Reviewed the RakiBookery workshop report and checked that the architecture sections agreed. Continued setting up Amazon Bedrock Agent. | 16/11/2026 | 16/11/2026 | [Amazon Bedrock Agents – Create and Configure](https://docs.aws.amazon.com/bedrock/latest/userguide/agents-create.html) |
| 3 | - Finished 5.2 – Prerequisites and recorded the existing AWS environment, what to prepare and the IAM permissions the services need. | 17/11/2026 | 17/11/2026 | [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html) |
| 4 | - Finished 5.3 – Design and Build Infrastructure on AWS, covering IAM, VPC, S3, RDS, the ECR repository and the Dockerfile.<br>&emsp; - Finished the Bedrock Agent setup for RakiBookery. | 18/11/2026 | 18/11/2026 | [Amazon VPC](https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html), [Amazon ECR](https://docs.aws.amazon.com/AmazonECR/latest/userguide/what-is-ecr.html), [Bedrock Agents](https://docs.aws.amazon.com/bedrock/latest/userguide/agents-create.html) |
| 5 |  | 19/11/2026 | 19/11/2026 |  |
| 6 |  | 20/11/2026 | 20/11/2026 |  |

### Week 16 Achievements:

&emsp;◉ Monday:
<br>&emsp;&emsp;○ Reviewed the RakiBookery workshop report and organized its sequence from project introduction through prerequisites and infrastructure design.
<br>&emsp;&emsp;○ Consolidated documentation of IAM, VPC, S3, RDS MySQL, Amazon ECR, and Dockerfile, connecting the infrastructure discussion with the earlier Lambda and Amazon Bedrock work.
<br>&emsp;&emsp;○ Continued configuring the Amazon Bedrock Agent, reviewing the components needed for a bookstore assistant and considering the project-specific Knowledge Base prepared in Week 14.
<br>&emsp;&emsp;○ Improved consistency across headings, technical descriptions, and implementation steps.

&emsp;◉ Tuesday:
<br>&emsp;&emsp;○ Wrote and completed 5.2 – Prerequisites for the RakiBookery workshop report.
<br>&emsp;&emsp;○ Covered the AWS environment, selected Region, required permissions, existing resources, and settings to check before proceeding with infrastructure work.
<br>&emsp;&emsp;○ Described the IAM roles and policies that give each service its permissions. Kept IAM user and group setup separate.
<br>&emsp;&emsp;○ Checked the prerequisites against the existing architecture to avoid instructions that unnecessarily recreate AWS resources.

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ Completed Section 5.3 – Design and Build Infrastructure on AWS in the report, matching the workshop outline:
<br>&emsp;&emsp;&emsp;– 5.3.1 Initialize and Configure IAM: service roles and required permissions.
<br>&emsp;&emsp;&emsp;– 5.3.2 Initialize and Configure VPC: subnet design, routing, and connectivity considerations.
<br>&emsp;&emsp;&emsp;– 5.3.3 Initialize and Configure S3: object storage for application-related files.
<br>&emsp;&emsp;○ Finalized the Amazon Bedrock Agent setup within the scope of the RakiBookery project, documenting its intended role and relationship to the bookstore data already prepared in the Knowledge Base.
<br>&emsp;&emsp;○ Reviewed technical vocabulary and the ordering of the workflow documentation to make it easier to follow.
