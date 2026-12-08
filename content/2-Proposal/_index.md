---
title: "Proposal"
date: 2026-09-09
weight: 2
chapter: false
pre: "<b>2. </b>"
---

# RakiBookery
## CI/CD Pipeline Automation on AWS
### 1. Project Overview

RakiBookery is an e-commerce platform specialized in online book management and sales services. The system integrates core functionalities including: product catalog, shopping cart, order management (Order), promotions (Promo), uploaded image resource processing, intelligent product recommendations, and order notification delivery. Given its nature of handling real-time purchase transactions and storing multimedia resources, the system requires deployment on an infrastructure with flexible scalability, high security, and ease of operation.

This proposal presents a solution for deploying the RakiBookery system on Amazon Web Services (AWS) in the Singapore Region (`ap-southeast-1`) following a Cloud-Native architecture, meeting requirements for high availability, multi-layered security, and operational automation. The goal of this solution is to build a reusable infrastructure that standardizes processes in alignment with DevOps principles in a Production environment.

- **Project Duration:** 4 Sprints / 4 weeks
- **Team Size:** 4 members

---

### 2. Problem Statement

#### Current State
Prior to implementing this proposal, the RakiBookery project only existed as application source code (PHP Web Application & MySQL Database) running locally, facing several limitations:

- **Insufficient Security Hardening:** No enforcement of Multi-Factor Authentication (Force MFA Policy) for all IAM users, no application of the Least Privilege principle, and Database connection credentials stored in plain-text.
- **Single-tier Infrastructure, Lack of Network Segmentation:** The application and Database run together or have not been clearly separated into Private Subnets within a VPC.
- **Manual Processing Workflows:** Product image upload and processing has not been automated; the system lacks automatic notification mechanisms and AI-powered product recommendation support for users.

#### Objectives
- Standardize PHP application packaging using **Docker Images** and centrally manage them on **Amazon ECR**.
- Deploy the application as a Serverless Container with **Amazon ECS Fargate** combined with an **Application Load Balancer (ALB)**.
- Build a private **Amazon VPC** network infrastructure with separated Public/Private Subnets in the Singapore region (`ap-southeast-1`).
- Enforce **Force MFA Policy** activation, manage IAM Least Privilege, and store sensitive credentials securely on **AWS Secrets Manager**.
- Automate image upload event processing with **AWS Lambda**, send order alerts/notifications via **Amazon SNS**, and integrate AI book recommendations using **Amazon Bedrock**.
- Enhance PHP Web application security with **AWS WAF** at the CloudFront layer.

#### Solution
- Design and provision a Multi-Subnet VPC infrastructure and RDS MySQL in a Private Subnet.
- Package the PHP application with a Dockerfile and push it to Amazon ECR.
- Route user traffic through CloudFront CDN and Application Load Balancer to ECS Fargate.
- Centrally manage secrets with AWS Secrets Manager and protect authentication credentials.
- Establish a Serverless Event-driven workflow with S3 Event Trigger, Lambda, and SNS.
- Monitor the entire system with CloudWatch Dashboards, Alarms, and Log Groups.

#### Return on Investment
- **Cost Efficiency:** Using the Serverless model (ECS Fargate, Lambda) ensures payment only for actual resources consumed.
- **Security First:** Ensures data safety with Force MFA, Secrets Manager, Private Subnet database isolation, and AWS WAF to protect against PHP Web attacks.
- **Operational Excellence:** Minimizes manual operations in infrastructure management and media data processing.

---

### 3. Architecture Diagrams

#### Overall Architecture

![AWS Diagram](/images/5-Workshop/5.1-Workshop-overview/aws_diagram.jpg)
The deployment architecture is built across two Availability Zones to improve high availability:

* **Domain Name & Entry Protection (Edge & Security)**
    * Users access the system via **Amazon Route 53** for domain name resolution.
    * **AWS WAF** is placed in front of the distribution layer to filter traffic and protect the system against web vulnerabilities and cyberattacks.


* **Frontend & Static Asset Distribution**
    * Static content is hosted on **Amazon S3 (Static Web)** and globally distributed through **Amazon CloudFront** to reduce latency for users.


* **API Processing & Compute Layer**
    * API traffic from **Amazon CloudFront** is forwarded to the **Application Load Balancer (ALB)** located in the Public Subnets.
    * The ALB routes API calls (**2.4 Route API Call**) to the application layer running inside an **Auto Scaling group** spanned across two Private Subnets in 2 AZs.
    * The backend processing layer connects directly out to **Amazon S3 (Media)** via **VPC Endpoints** to execute file upload/fetch operations.


* **Generative AI Integration (AI & RAG Architecture)**
    * The system integrates AI capabilities using **Amazon Bedrock**.
    * Knowledge queries are processed through the RAG Embeddings Query flow (**2.8**), connecting to **S3 Vector** and **KB Bucket (Knowledge Base)** to fetch vector knowledge data (**2.9 Fetch Vector Knowledge**).


* **Database Layer**
    * **Amazon RDS MySQL** is deployed in a Multi-AZ configuration across isolated Private Subnets.
    * Data is continuously synchronized between the Primary Database and Standby Database (**2.6 Sync Replication**) to ensure fault tolerance and maintain high availability.


* **CI/CD Pipeline & Automated Deployment**
    * Developers push source code to **GitHub**.
    * **GitHub Actions** securely authenticates with **AWS STS** via OIDC (**1.2 OIDC Auth**), builds the container image, and pushes it to **Amazon ECR** (**1.3 Push Image**).
    * The process of pulling the image and automatically deploying the new version is managed and orchestrated via **Amazon API Gateway** (**1.4 Pull & Deploy**).


* **Security, Identity & Infrastructure as Code**
    * **AWS IAM** manages fine-grained access control for each resource.
    * **AWS Secrets Manager** stores and manages sensitive credentials (API keys, DB credentials).
    * **AWS CloudFormation** is used to automate, standardize, and manage the provisioning of all infrastructure as code (IaC).


* **System Observability & Alerting**
    * **Amazon CloudWatch** collects metrics and VPC Flow Logs (**3.1**).
    * Logs are archived long-term to **Amazon S3 (Logs)** (**3.2 Archive Logs**).
    * When issues or alerts are triggered, **Amazon SNS** automatically dispatches email notifications to the DevOps / EndUser team (**3.3 Send Alert**).

#### Service Connection Architecture

![AWS Diagram](/images/5-Workshop/5.1-Workshop-overview/aws_diagram2.jpg)

- Users access the application through the Internet Gateway and Application Load Balancer (ALB).
- The frontend and backend are packaged into containers and run on Amazon ECS Fargate inside the ECS Cluster.
- AWS Cloud Map is used for Service Discovery between containers in the ECS Cluster, allowing services to communicate internally without needing to update IP addresses when task revisions change.

#### Architecture Components

| Well-Architected Pillar | AWS Service | Role & Function in the System |
| --- | --- | --- |
| **Operational Excellence** | **Amazon ECR, Docker** | Write Dockerfile to package the PHP application, store and manage Container Image versions on ECR. |
| **Security** | **AWS IAM, AWS Secrets Manager, AWS WAF** | Enforce Force MFA Policy, apply IAM Least Privilege, secure DB credentials with Secrets Manager, attach AWS WAF to block PHP Web attacks. |
| **Reliability** | **Amazon VPC, Amazon RDS MySQL** | Set up VPC in Singapore (`ap-southeast-1`) with Public/Private Subnets and Internet Gateway; RDS MySQL runs in a Private Subnet with automatic Backup & Encryption enabled. |
| **Performance Efficiency** | **Amazon ECS Fargate, ALB, CloudFront** | Run the application as a Serverless Container on ECS Fargate in a Private Subnet, distribute traffic through ALB, and accelerate static/media content delivery via CloudFront CDN. |
| **Cost Optimization** | **Amazon S3, AWS Fargate** | Classify storage capacity across 3 dedicated S3 Buckets (Static Web, Media with Encryption & Versioning enabled, Logs); Fargate charges based on actual resource usage. |
| **Sustainability & Integration** | **AWS Lambda, Amazon SNS, Amazon Bedrock** | Lambda automatically processes images uploaded to S3 & sends messages; Amazon SNS sends order/error notifications; Amazon Bedrock experiments with intelligent book recommendations. |

---

### 4. Timeline & Milestones

| Sprint / Phase | Key Work Items |
| :--- | :--- |
| **SPRINT 1: Foundation & Infrastructure** | - **VPC Setup (`AWS-001`):** Create VPC, Internet Gateway, Public/Private Subnets, Route Tables, Security Groups.<br>- **RDS MySQL Provisioning (`AWS-002`):** Provision RDS MySQL in a Private Subnet, enable Backup/Encryption, import `bookstoredb.sql`.<br>- **S3 Buckets (`AWS-003`):** Create 3 S3 Buckets (Static Web, Media, Logs), configure Block Public Access & Encryption.<br>- **IAM & Secrets Manager (`IAM-001`):** Create IAM Users/Groups, configure Force MFA, store DB credentials in Secrets Manager.<br>- **ECR + Dockerfile (`AWS-004`):** Write PHP application Dockerfile, create ECR Repository, build & push image.<br>- **Order + Promo Fullstack (`BE-001`):** Update Order database schema and complete the Promotion feature. |
| **SPRINT 2: Compute & Core Services** | - **Fargate & Task Definition (`AWS-005`):** Initialize ECS Cluster (Fargate), create Task Definition connecting env/secrets from Secrets Manager.<br>- **ALB + Target Group (`AWS-006`):** Create Application Load Balancer, Target Group, and Health Check.<br>- **CloudFront & CDN (`AWS-007`):** Distribute static/media content from S3 & ALB through CloudFront Distribution.<br>- **Connect PHP App to RDS (`APP-001`):** Configure secret connection strings and test basic CRUD functionality. |
| **SPRINT 3: Serverless, Monitoring & Finalization** | - **SNS Notification (`AWS-008`):** Create SNS Topic to send order/error notifications via Email.<br>- **Lambda Functions (`AWS-009`):** Write Lambda functions to process images uploaded to S3 & send automatic notifications.<br>- **CloudWatch Monitoring (`OPS-001`):** Create CloudWatch Dashboard, configure Alarms (CPU, 5xx, RDS) and Log Groups.<br>- **Amazon Bedrock & AWS WAF (`BEDROCK-001`):** |
| **SPRINT 4: Testing & Documentation** | - **E2E Testing & Runbook (`QA-001` / `DOCS-001`):** Test the complete purchase flow, image upload, and package the operational documentation (Runbook). |

---

### 5. Estimated Budget

The system uses the **AWS Pay-As-You-Go** model in the Singapore Region (`ap-southeast-1`). The table below is a preliminary monthly estimate for continuous operation across two AZs with low traffic; actual costs depend on configuration and usage.

| AWS Service | Estimation assumptions | Estimated cost (USD/month) |
| --- | --- | ---: |
| **Amazon ECS Fargate** | 2 continuously running tasks, each with 0.5 vCPU and 1 GiB memory. | $35–45 |
| **Amazon RDS MySQL** | Small Multi-AZ instance with approximately 20 GB of storage. | $70–110 |
| **Application Load Balancer** | 1 continuously running ALB with low LCU usage. | $20–35 |
| **NAT Gateway** | 2 NAT Gateways across two AZs with low data processing; S3 accessed through a VPC Endpoint. | $85–120 |
| **Amazon S3 & CloudFront** | 3 buckets with low storage and data delivery volumes. | $5–30 |
| **AWS WAF** | 1 Web ACL and low request volume. | $10–25 |
| **Secrets Manager, ECR, CloudWatch, Route 53, Lambda & SNS** | Low secret, image, log, and invocation volumes; excludes traffic spikes. | $15–40 |
| **Amazon Bedrock** | Limited experimentation; budget up to $50/month, usage-based. | $0–50 |
| **Estimated total** | Estimate for the configuration and assumptions above. | **$240–455** |

The estimate assumes 730 hours per month and excludes taxes, discounts/free tier, support fees, and costs from traffic beyond the assumptions. It is a planning estimate, not a quote; enter the actual deployment configuration and usage into the [AWS Pricing Calculator](https://calculator.aws/) for an updated estimate. Set up AWS Budgets and cost alerts before deployment.

---

### 6. Risk Assessment

#### Risk Matrix & Response Plan

| Identified Risk | Likelihood | Impact | Mitigation & Response Plan |
| --- | --- | --- | --- |
| **Exposure of Sensitive Information / DB Credentials** | Low | Very High | Store all credentials on Secrets Manager; enforce **Force MFA Policy** for all IAM Accounts. |
| **Database Connection Failure from Fargate** | Medium | High | Place RDS MySQL in a Private Subnet; configure Security Groups to only allow internal access from ECS Fargate Tasks. |
| **PHP Web Security Vulnerability Attack** | Medium | High | Integrate **AWS WAF** at the CloudFront layer to block common attack vectors targeting PHP applications. |
| **Errors During Image Upload Processing** | Medium | Medium | Decouple image processing logic into separate **AWS Lambda** functions running independently via S3 Event Trigger. |

---

### 7. Expected Outcomes

Upon completion of the RakiBookery project deployment, the system is expected to achieve the following outcomes:

- **Standardized Cloud-Native Infrastructure:** The entire RakiBookery Web E-commerce system operates stably and securely on AWS ECS Fargate and RDS MySQL in the Singapore region.
- **Automation & AI Integration:** Automate media resource processing workflows with Serverless Lambda, broadcast order alerts via SNS, and experiment with AI product recommendation features powered by Amazon Bedrock.
- **Security and Operational Best Practices:** Comply with Force MFA regulations, enforce IAM Least Privilege controls, encrypt S3/Secrets resources, and package a complete operational guide (Runbook) for the team.

---

### 8. References

[1]: [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

[2]: [Amazon ECS Documentation](https://docs.aws.amazon.com/ecs/)

[3]: [AWS Secrets Manager Developer Guide](https://docs.aws.amazon.com/secretsmanager/)

[4]: [AWS Pricing Calculator](https://calculator.aws/)

[5]: [Amazon ECS Pricing](https://aws.amazon.com/ecs/pricing/)

[6]: [Amazon RDS for MySQL Pricing](https://aws.amazon.com/rds/mysql/pricing/)

[7]: [Amazon VPC Pricing](https://aws.amazon.com/vpc/pricing/)
