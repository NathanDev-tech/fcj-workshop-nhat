---
title: "Week 18 Worklog"
date: 2026-11-30
weight: 18
chapter: false
pre: " <b> 1.18. </b> "
---

### Week 18 Objectives:

- Review data protection and recovery workflows using AWS Backup, including Backup Plans, Backup Vaults, notifications, and Restore verification.
- Learn AWS Security Hub and how to centralize security findings and assess the system against security standards.
- Understand the process of packaging and deploying applications with Docker, from a local environment to an EC2 instance.
- Distinguish between deploying with a Docker Image directly versus using Docker Compose.
- Learn how to store and distribute Docker Images using Amazon ECR or Docker Hub.

### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 2 |  | 30/11/2026 | 30/11/2026 |  |
| 3 |  | 01/12/2026 | 01/12/2026 |  |
| 4 | - Studied AWS Backup – Workshop 000013.<br>&emsp; - Explored Backup Plans, Backup Vaults, resource assignment, SNS notifications, and Restore verification.<br>&emsp; - Understood the role of RPO (Recovery Point Objective) and RTO (Recovery Time Objective).<br>&emsp; - Practiced the data recovery verification workflow from a backup. | 02/12/2026 | 02/12/2026 | [FCJ Workshop 000013 – AWS Backup](https://000013.awsfcaj.com/) |
| 5 | - Studied AWS Security Hub – Workshop 000018.<br>&emsp; - Enabled Security Hub CSPM in a lab environment.<br>&emsp; - Explored three standards: AWS Foundational Security Best Practices, CIS AWS Foundations Benchmark, and PCI DSS.<br>&emsp; - Reviewed Security Score and evaluation results for individual controls.<br>&emsp; - Distinguished between overall Security Score and individual Security Findings. | 03/12/2026 | 03/12/2026 | [FCJ Workshop 000018 – Security Hub](https://000018.awsfcaj.com/) |
| 6 | - Studied Containerization with Docker – Workshop 000015.<br>&emsp; - Deployed a local application and prepared VPC/Security Group/IAM resources.<br>&emsp; - Configured EC2 and RDS for the application.<br>&emsp; - Compared deployment using a Docker Image versus Docker Compose.<br>&emsp; - Pushed a Docker Image to Amazon ECR or Docker Hub.<br>&emsp; - Completed lab resource cleanup. | 04/12/2026 | 04/12/2026 | [FCJ Workshop 000015 – Deploy on Docker](https://000015.awsfcaj.com/) |

### Week 18 Achievements:

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ Completed `aws-backup-notes.md` covering Backup Plan, Backup Vault, and Recovery Point concepts.
<br>&emsp;&emsp;○ Drew a workflow diagram: Backup Plan → Backup Vault → Recovery Point → Restore.
<br>&emsp;&emsp;○ Created a Restore verification checklist and noted SNS notification integration.

&emsp;◉ Thursday:
<br>&emsp;&emsp;○ Completed `security-hub-notes.md` covering security standards.
<br>&emsp;&emsp;○ Built a comparison table for AWS Foundational Security Best Practices, CIS AWS Foundations Benchmark, and PCI DSS.
<br>&emsp;&emsp;○ Saved a checklist for reviewing Security Score and Findings.

&emsp;◉ Friday:
<br>&emsp;&emsp;○ Completed `docker-deployment-notes.md` covering the Docker deployment workflow.
<br>&emsp;&emsp;○ Drew a deployment diagram: local → EC2 → RDS using Docker Image and Docker Compose.
<br>&emsp;&emsp;○ Saved notes on ECR/Docker Hub commands and database connection configuration.
