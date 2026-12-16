---
title: "Week 19 Worklog"
date: 2026-12-07
weight: 19
chapter: false
pre: " <b> 1.19. </b> "
---

### Week 19 Objectives:
* Learn how to convert database schemas and move data by using AWS Schema Conversion Tool (SCT) and AWS Database Migration Service (DMS).
* Understand the main parts of Amazon ECS and how to deploy container applications.
* Learn how to build and deploy ECS applications by using GitLab CI, GitHub Actions, and AWS CodeBuild.
* Understand how to monitor container applications and collect application logs.
* Review IAM permissions, network settings, and resource cleanup to help control AWS costs.
### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 2 |  | 07/12/2026 | 07/12/2026 |  |
| 3 |  | 08/12/2026 | 08/12/2026 |  |
| 4 | - Studied Database Schema Conversion & Migration – Workshop 000043.<br>&emsp; - Learned the roles of AWS SCT and AWS DMS in database migration.<br>&emsp; - Reviewed source and target database settings, replication instances, endpoints, and migration tasks.<br>&emsp; - Learned about Full Load and Change Data Capture (CDC).<br>&emsp; - Reviewed how to monitor migration tasks with CloudWatch metrics, task logs, and table statistics. | 09/12/2026 | 09/12/2026 | [FCJ Workshop 000043 – Database Schema Conversion & Migration](https://000043.awsfcaj.com/) |
| 5 | - Studied Deploy Applications on Amazon Elastic Container Service – Workshop 000016.<br>&emsp; - Learned the roles of ECS Cluster, Task Definition, Task, and Service.<br>&emsp; - Reviewed how to store container images in Amazon ECR or Docker Hub.<br>&emsp; - Learned how AWS Cloud Map supports service discovery.<br>&emsp; - Reviewed ECS Service, Target Group, Application Load Balancer, and service scaling. | 10/12/2026 | 10/12/2026 | [FCJ Workshop 000016 – Deploy Applications on Amazon ECS](https://000016.awsfcaj.com/) |
| 6 | - Studied Deploying CI/CD with ECS Container – Workshop 000017.<br>&emsp; - Learned the basic CI/CD flow with GitLab CI, GitHub Actions, and AWS CodeBuild.<br>&emsp; - Reviewed GitLab Runner, pipeline variables, and IAM permissions.<br>&emsp; - Learned how to build frontend and backend parts of an application.<br>&emsp; - Explored CloudWatch Container Insights and FireLens for logs.<br>&emsp; - Reviewed the resource cleanup steps after the workshop. | 11/12/2026 | 11/12/2026 | [FCJ Workshop 000017 – Deploying CI/CD with ECS Container](https://000017.awsfcaj.com/) |

### Week 19 Achievements:

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ Understood the different roles of AWS SCT and AWS DMS in a database migration process.
<br>&emsp;&emsp;○ Reviewed the main steps: source and target setup, replication instance, endpoints, and migration task.
<br>&emsp;&emsp;○ Learned how Full Load and CDC help move data and keep it updated.
<br>&emsp;&emsp;○ Summarized the main monitoring points, including CloudWatch metrics, task logs, and table statistics.

&emsp;◉ Thursday:
<br>&emsp;&emsp;○ Understood the main parts of Amazon ECS: Cluster, Task Definition, Task, and Service.
<br>&emsp;&emsp;○ Reviewed how container images are stored in ECR or Docker Hub and used by ECS.
<br>&emsp;&emsp;○ Learned how Cloud Map, Target Groups, and Application Load Balancer support application deployment.
<br>&emsp;&emsp;○ Improved my understanding of ECS service deployment and scaling.

&emsp;◉ Friday:
<br>&emsp;&emsp;○ Compared the basic CI/CD steps in GitLab CI, GitHub Actions, and AWS CodeBuild.
<br>&emsp;&emsp;○ Understood how pipeline settings and IAM permissions are used in the deployment process.
<br>&emsp;&emsp;○ Learned the roles of CloudWatch Container Insights and FireLens in monitoring and log collection.
<br>&emsp;&emsp;○ Reviewed the cleanup steps to avoid keeping unused AWS resources.