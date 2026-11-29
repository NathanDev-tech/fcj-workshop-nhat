---
title: "Week 14 Worklog"
date: 2026-11-02
weight: 14
chapter: false
pre: " <b> 1.14. </b> "
---

### Week 14 Objectives:

* Review `lambda_handler`, `event`, `context` and logging in AWS Lambda with Python.
* Practice reading and validating CSV files, identifying invalid records and troubleshooting input formatting errors.
* Complete the AWS Lambda connection to Amazon RDS MySQL and invoke an AI model through Amazon Bedrock for RakiBookery.
* Set up an Amazon Bedrock Knowledge Base with information about the RakiBookery bookstore.
* Improve troubleshooting skills across input data, database connectivity, permissions and AI services.

### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 2 |  | 02/11/2026 | 02/11/2026 |  |
| 3 | - Reviewed Python-based AWS Lambda handlers, `event`/`context`, logging and local JSON test events (hands-on completion has not been separately confirmed). | 03/11/2026 | Not confirmed | [Lambda Python Handler](https://docs.aws.amazon.com/lambda/latest/dg/python-handler.html), [Lambda Python Logging](https://docs.aws.amazon.com/lambda/latest/dg/python-logging.html) |
| 4 | - Wrote and checked a script that reads laptop data from CSV.<br>&emsp; - Fixed a blank line at the start of the CSV that stopped the script from reading the header. | 04/11/2026 | 04/11/2026 | [Python CSV](https://docs.python.org/3/library/csv.html), [Python Decimal](https://docs.python.org/3/library/decimal.html) |
| 5 | - Connected AWS Lambda to Amazon RDS MySQL and called a model through Amazon Bedrock for RakiBookery. | 05/11/2026 | 05/11/2026 | [Lambda with RDS](https://docs.aws.amazon.com/lambda/latest/dg/services-rds.html), [Bedrock Inference API](https://docs.aws.amazon.com/bedrock/latest/userguide/inference-api.html) |
| 6 | - Set up an Amazon Bedrock Knowledge Base with information about the RakiBookery bookstore. | 06/11/2026 | 06/11/2026 | [Knowledge Base Data Sync](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-data-source-sync-ingest.html), [Knowledge Base Retrieval](https://docs.aws.amazon.com/bedrock/latest/userguide/kb-how-retrieval.html) |

### Week 14 Achievements:

&emsp;◉ Tuesday:
<br>&emsp;&emsp;○ Reviewed the structure of Python AWS Lambda functions, including `lambda_handler(event, context)`, event input and logging during request handling.
<br>&emsp;&emsp;○ Prepared sample JSON events and a Python handler for local practice. The Tuesday test run was not confirmed.

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ Practiced processing laptop records from `samples/laptops_week14.csv`, with the fields `laptop_id`, `brand`, `model`, `ram_gb`, `price` and `quantity`.
<br>&emsp;&emsp;○ Worked with CSV structure checks, invalid numeric values and duplicate laptop IDs. The six-row sample was designed to contain four valid rows and two invalid rows.
<br>&emsp;&emsp;○ Encountered `ValueError: CSV không có header` while running `day04_validate_csv.py`. An inspection of the file size and leading bytes showed that the file was not empty, but started with `\r\n`, indicating a blank line before the actual header.
<br>&emsp;&emsp;○ Identified why `csv.DictReader` failed to detect the intended header, addressed the leading blank line and completed Wednesday's exercise.

&emsp;◉ Thursday:
<br>&emsp;&emsp;○ Completed the connection between AWS Lambda and the Amazon RDS MySQL database used by RakiBookery.
<br>&emsp;&emsp;○ Continued troubleshooting the Lambda–RDS connection through relevant networking and access settings, distinguishing connectivity issues from code execution problems.
<br>&emsp;&emsp;○ Called an AI model through Amazon Bedrock in the RakiBookery workflow with the bookstore data.

&emsp;◉ Friday:
<br>&emsp;&emsp;○ Completed the setup of an Amazon Bedrock Knowledge Base containing data about the RakiBookery bookstore.
<br>&emsp;&emsp;○ Reviewed how a Knowledge Base can organize private source information and support information retrieval in bookstore-related AI features.
<br>&emsp;&emsp;○ Distinguished Knowledge Base setup from detailed retrieval-quality testing, application integration and end-to-end RAG validation; these additional steps have not been confirmed as completed.
