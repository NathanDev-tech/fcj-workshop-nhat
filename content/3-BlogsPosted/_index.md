---
title: "Blogs Posted"
date: 2024-01-01
weight: 3
chapter: false
pre: " <b> 3. </b> "
---

### [Blog 1 - I Tried to "Break" an AWS Architecture by Removing Each Service](3.1-Blog1/)

This post looks at what happens when AWS services are removed one at a time, from networking and content delivery to security, the database, and monitoring.

### [Blog 2 - Aurora PostgreSQL + Embedded DuckDB: Querying the Data Lake Without ETL — But at What Cost?](3.2-Blog2/)

This post shows how Aurora PostgreSQL uses DuckDB to read Parquet and Iceberg data in Amazon S3. It compares direct queries with an ETL pipeline and explains the effects on memory, database operations, and cost.

### [Blog 3 - Boto3 and DynamoDB: When the "Seemingly Simple" Scan Becomes an Architectural Trap](3.3-Blog3/)

This post shows how to read all DynamoDB scan pages with Boto3, export decimal values to JSON, and choose between Scan, Query, and Export to S3.
