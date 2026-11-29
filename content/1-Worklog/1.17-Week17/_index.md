---
title: "Week 17 Worklog"
date: 2026-11-23
weight: 17
chapter: false
pre: " <b> 1.17. </b> "
---

### Week 17 Objectives:

### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 2 | - Reviewed the RakiBookery system architecture.<br>&emsp; - Checked how ECS, Application Load Balancer, CloudFront, S3 and RDS work together.<br>&emsp; - Checked the diagram against the AWS setup and listed the resources in use and the parts that needed changes. | 23/11/2026 | 23/11/2026 | [AWS – ECS Troubleshooting](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/troubleshooting.html) |
| 3 | - Worked through FCJ Lab – Amazon CloudWatch Observability.<br>&emsp; - Used CloudWatch Logs Insights to find errors in ECS and Lambda, checked metrics and reviewed CloudWatch Alarms.<br>&emsp; - Used existing log groups without enabling extra paid monitoring features. | 24/11/2026 | 24/11/2026 | [FCJ Workshop 000008 – CloudWatch](https://000008.awsfcaj.com/vi/) |
| 4 | - Tested Session and Payment.<br>&emsp; - Checked admin sign-in, navigation in the admin pages, PHP cookies and sessions, and the CloudFront setup for dynamic content.<br>&emsp; - Reviewed callbacks, webhooks, order status and how the application could handle repeated payment events.<br>&emsp; - Tested payments in the sandbox. | 25/11/2026 | 25/11/2026 | [AWS – CloudFront Cookies](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Cookies.html) |
| 5 | - Worked on Amazon Bedrock Agent & Knowledge Base Testing.<br>&emsp; - Checked the Knowledge Base connection, model permissions, bookstore information retrieval, and the Agent's response to questions outside the source data.<br>&emsp; - Used Test and Trace to look for the cause of the errors. | 26/11/2026 | 26/11/2026 | [AWS – Test Bedrock Agents](https://docs.aws.amazon.com/bedrock/latest/userguide/agents-test.html) |
| 6 | - Worked on End-to-End Testing & Technical Documentation.<br>&emsp; - Tested flows from the frontend through CloudFront/ALB to ECS, RDS and the chatbot features.<br>&emsp; - Took screenshots and recorded Pass/Fail for the tests. Listed open issues and finished the testing section of the report. | 27/11/2026 | 27/11/2026 | [FCJ – CI/CD với ECS (tham khảo quy trình kiểm tra triển khai)](https://000017.awsfcaj.com/vi/) |

### Week 17 Achievements:

&emsp;◉ Monday:
<br>&emsp;&emsp;○ Updated the architecture diagram.
<br>&emsp;&emsp;○ Prepared a configuration table and listed issues to address.

&emsp;◉ Tuesday:
<br>&emsp;&emsp;○ Saved the Logs Insights queries.
<br>&emsp;&emsp;○ Prepared an error summary table and took screenshots of the results.

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ Prepared sign-in and payment test cases.
<br>&emsp;&emsp;○ Saved evidence of errors and recorded possible fixes.

&emsp;◉ Thursday:
<br>&emsp;&emsp;○ Saved the chatbot test questions, evaluation results and Trace evidence.

&emsp;◉ Friday:
<br>&emsp;&emsp;○ Finished the E2E test table and screenshots folder.
<br>&emsp;&emsp;○ Finished the results report and Week 17 summary.
