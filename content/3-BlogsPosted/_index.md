---
title: "Blogs Posted"
date: 2024-01-01
weight: 3
chapter: false
pre: " <b> 3. </b> "
---

<!-- {{% notice warning %}}
**Note:** The information below is for reference purposes only. Please **do not copy verbatim** for your own report, including this warning.
{{% /notice %}} -->

###  [Blog 1 - I Tried to "Break" an AWS Architecture by Removing Each Service](3.1-Blog1/)

This post looks at what happens when AWS services are removed one at a time, from networking and content delivery to security, the database, and monitoring.

###  [Blog 2 - Aurora PostgreSQL + Embedded DuckDB: Querying the Data Lake Without ETL — But at What Cost?](3.2-Blog2/)
This blog dissecting Aurora PostgreSQL with embedded DuckDB for zero-ETL Data Lake querying: Underlying mechanics, query_mem pitfalls, dead tuple risks, and real-world cost trade-offs.

###  [Blog 3 - Boto3 + DynamoDB: When scan() Returns "Enough" Yet Data Is "Missing", and the Decimal Serialization Nightmare](3.3-Blog3/)
This blog dissects the internal mechanics of Amazon DynamoDB and Python Boto3: The 1MB physical pagination limit of Scan, the empty result paradox while data remains, the root cause behind TypeError Decimal during JSON serialization, and production-grade solutions.
