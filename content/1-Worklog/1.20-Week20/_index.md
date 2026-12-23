---
title: "Week 20 Worklog"
date: 2026-12-14
weight: 20
chapter: false
pre: " <b> 1.20. </b> "
---

### Week 20 Objectives:
- Learn about AWS KMS, customer managed keys, key policies and SSE-KMS for data stored in S3.
- Understand Amazon Macie, sensitive data discovery and the scope of a data scan job.
- Learn about Amazon GuardDuty, sample findings and the difference between sample data and real alerts.
- Connect these topics to data protection, access permissions and activity monitoring for the RakiBookery project.
### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 2 |  | 14/12/2026 | 14/12/2026 |  |
| 3 |  | 15/12/2026 | 15/12/2026 |  |
| 4 | Read AWS KMS workshop 000033. Studied customer managed keys, aliases, key policies and SSE-KMS. Reviewed an example with two roles that have the same S3 read permissions but different key permissions. | 16/12/2026 | 16/12/2026 | [FCAJ 000033 – AWS KMS](https://000033.awsfcaj.com/), [SSE-KMS permissions](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingKMSEncryption.html) |
| 5 | Read Amazon Macie workshop 000090. Compared managed and custom data identifiers. Studied fake employee IDs in a CSV file, a One-time job and how to read findings. | 17/12/2026 | 17/12/2026 | [FCAJ 000090 – Amazon Macie](https://000090.awsfcaj.com/) |
| 6 | Read Amazon GuardDuty workshop 000098 and the sample findings guide. Studied IAM/S3 finding fields, sample labels and the difference between GuardDuty and Security Hub. | 18/12/2026 | 18/12/2026 | [FCAJ 000098 – Amazon GuardDuty](https://000098.awsfcaj.com/), [Sample findings guide](https://docs.aws.amazon.com/guardduty/latest/ug/sample_findings.html) |

### Week 20 Achievements:

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ I learned about customer managed keys, aliases and key policies. I compared key administrators with key users. I also learned how KMS supports S3 objects that use SSE-KMS.
<br>&emsp;&emsp;○ I reviewed an example with two roles that have the same S3 read permissions. Role A has `kms:Decrypt`; role B does not. Under the example's conditions, the expected result is a successful read for A and a denied read for B.
<br>&emsp;&emsp;○ I read that an SSE-KMS upload needs `kms:GenerateDataKey`, while reading the file needs `kms:Decrypt`. I learned to check the key ARN, Region and active identity when reviewing access to project data.

&emsp;◉ Thursday:
<br>&emsp;&emsp;○ I learned about managed and custom data identifiers. In the `EmpID` example, the regex `[a-z]{2}-[0-9]{4}` identifies fake values such as `ab-1234` in a CSV file.
<br>&emsp;&emsp;○ I read the steps for choosing a private bucket, limiting files to `csv`, selecting an identifier and creating a One-time job. I learned why the scan scope and job status matter when checking results.
<br>&emsp;&emsp;○ I learned how to compare a finding with its bucket, object and input data. A finding alone does not prove a data leak. This knowledge can help with checks of RakiBookery data files before sharing them.

&emsp;◉ Friday:
<br>&emsp;&emsp;○ I read the sample findings guide and learned to identify the `[SAMPLE]` prefix and `sample: true` in JSON. These findings use sample data to help users learn how to read alerts.
<br>&emsp;&emsp;○ I studied the fields in IAM/S3 finding examples: type, severity, resource, time and related action. I learned the difference between detecting unusual activity and taking steps to check or fix an issue.
<br>&emsp;&emsp;○ I compared GuardDuty with Security Hub, which I studied before. GuardDuty detects threats. Security Hub brings findings together and checks security controls. I connected this knowledge to monitoring RakiBookery accounts, credentials and workloads.
