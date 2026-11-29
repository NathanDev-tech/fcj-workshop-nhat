---
title: "Week 4 Worklog"
date: 2026-08-26
weight: 4
chapter: false
pre: " <b> 1.4. </b> "
---

### Week 4 Objectives:

* Learn how to build a Data Lake on AWS, from collecting and storing data to cataloging, processing and analyzing it.

### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 4 | - Studied the AWS Data Lake architecture, the types of data it can store and the Ingest, Store, Catalog, Transform and Analyze steps.<br>&emsp; + Reviewed how Amazon S3 stores raw and processed data, how AWS Glue Crawler finds the schema and how AWS Glue Data Catalog manages metadata.<br>&emsp; + Learned how Amazon Athena uses SQL to query data in Amazon S3.<br>&emsp; + Drew a diagram with AWS service icons and reviewed the costs of Amazon S3, AWS Glue and Amazon Athena. | 26/08/2026 | 26/08/2026 | [AWS Cloud Journey](https://cloudjourney.awsfcaj.com/)<br>[Amazon S3 User Guide](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html)<br>[Using AWS Glue Crawlers with Amazon Athena](https://docs.aws.amazon.com/athena/latest/ug/schema-crawlers.html) |
| 5 | - Worked through the Data Lake on AWS workshop. Set up S3 storage and configured Amazon Kinesis Data Firehose to send streaming data to S3.<br>&emsp; + Studied how AWS Glue Crawler finds schemas and how AWS Glue Data Catalog stores table names, schemas and data locations.<br>&emsp; + Used Amazon Athena to check and query the S3 data with SQL.<br>&emsp; + Checked the lab resources and recorded the cleanup step to avoid extra charges.<br>&emsp; + Watched ExamPro's AWS Certified Cloud Practitioner CLF-C02 course. Reviewed AWS Global Infrastructure, including Regions, Availability Zones, Edge Locations and how they support availability, scaling and low latency. | 27/08/2026 | 27/08/2026 | [AWS Cloud Journey](https://cloudjourney.awsfcaj.com/)<br>[Data Lake on AWS Workshop](https://000035.awsfcaj.com/)<br>[AWS Certified Cloud Practitioner CLF-C02 Full Course - ExamPro](https://www.youtube.com/watch?v=7HKot-brXFE) |
| 6 | - Analyzed Data Lake data from the First Cloud Journey workshop with SQL in Amazon Athena. Checked the resource list and confirmed that Thursday's data pipeline was ready for analysis.<br>&emsp; + Used `SHOW TABLES` and `DESCRIBE` to check the tables and schema in Glue Data Catalog before querying the S3 data.<br>&emsp; + Checked NULL values, duplicate UUIDs and invalid activity values. Counted events and unique devices, checked activity distribution and found the most played tracks.<br>&emsp; + Studied how to reduce costs by limiting the data Athena scans and how to use `CREATE TABLE AS SELECT` (CTAS) to save processed data in Parquet format.<br>&emsp; + Used AWS CloudTrail to review API activity and resource changes. Checked costs in Billing/Cost Management.<br>&emsp; + Cleaned up the lab resources after the analysis, including Firehose, Glue, CloudFormation, IAM and S3 data. Recorded the lab results in the weekly summary. | 28/08/2026 | 28/08/2026 | Athena SQL, Audit, Cleanup and Summary Guide<br>[AWS CloudTrail Documentation](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/view-cloudtrail-events.html)<br>[Amazon Athena Documentation](https://docs.aws.amazon.com/athena/latest/ug/getting-started.html) |

### Week 4 Achievements:

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ Learned the difference between structured, semi-structured and unstructured data, and between raw and processed data in a Data Lake.
<br>&emsp;&emsp;○ Explained the flow in the diagram. S3 stores the data and query results, Glue Crawler scans files and finds the schema, Glue Data Catalog manages metadata, and Athena queries S3 with SQL without a database server.
<br>&emsp;&emsp;○ Identified the metadata in Data Catalog, including table names, columns, data types, file formats and data locations.
<br>&emsp;&emsp;○ Learned how to limit the data Athena scans and run Glue Crawler only when the schema needs an update to keep costs down.
<br>&emsp;&emsp;○ Completed the diagram with AWS service icons, connectors and English labels.

{{< figure src="images/Week8_Wednesday_S3_DataLake.png" title="Figure 1: AWS Data Lake Architecture with Amazon S3, AWS Glue and Amazon Athena" width="850" >}}

&emsp;◉ Thursday:
<br>&emsp;&emsp;○ Finished the setup in the workshop and checked the data flow from Firehose to S3, Glue and Athena.
<br>&emsp;&emsp;○ Learned to check the schema in Glue Data Catalog and query the S3 data in Athena.
<br>&emsp;&emsp;○ Learned the difference between Regions, Availability Zones and Edge Locations, and how AWS Global Infrastructure supports high availability, fault tolerance and low latency.

&emsp;◉ Friday:
<br>&emsp;&emsp;○ Finished the SQL analysis in Amazon Athena and checked the schema before running the queries.
<br>&emsp;&emsp;○ Checked NULL values, duplicate UUIDs and invalid activity values. Summarized events, device counts, activity distribution and the most played tracks.
<br>&emsp;&emsp;○ Learned how CTAS creates a table from query results and saves the processed data in Parquet format.
<br>&emsp;&emsp;○ Checked API activity, resource changes and costs after the lab. Finished cleaning up the lab resources.
