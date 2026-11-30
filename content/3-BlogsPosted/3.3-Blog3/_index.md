---
title: "Blog 3"
date: 2026-10-30
weight: 3
chapter: false
pre: " <b> 3.3. </b> "
---

# Boto3 and DynamoDB: When the "Seemingly Simple" Scan Becomes an Architectural Trap

## Introduction: A Tale from a "10-Minute" Task

When working with data services on AWS using Python, **Boto3** and **Amazon DynamoDB** are practically the most familiar duo for every cloud engineer. The initial scenario is usually deceptively simple:

> *"I have a DynamoDB table storing a product catalog. The requirement is straightforward: write a quick Python script to extract data, filter products by certain criteria, and export the report to JSON or CSV format."*

I would start with `scan()` and a filter, then write the results with `json.dump()`. Two things can go wrong. A scan page can be empty while later pages still have data. When writing JSON, `json.dump()` can raise `TypeError: Object of type Decimal is not JSON serializable`. This post explains how to handle both cases and check the script's read usage.

---

## Context & Under the Hood Mechanics

The diagram shows the path from a Python client to DynamoDB and back to the output file. The main detail is the order of a single `Scan` request. DynamoDB reads a page first and then applies `FilterExpression` before returning matching items. [AWS guide to DynamoDB Scan](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Scan.html)

![DynamoDB data extraction architecture](/fcj-workshop-nhat/images/aws_blog3.png)

---

## Deep Dive 1: The 1 MB Page Limit and Empty Results

### A scan page can be empty

One `Scan` request reads up to 1 MB of data or up to the number of items in `Limit`, whichever it reaches first. DynamoDB evaluates the filter after reading those items. `ScannedCount` is the number of items evaluated on that page. `Count` is the number of items left after filtering. [AWS Scan API reference](https://docs.aws.amazon.com/amazondynamodb/latest/APIReference/API_Scan.html)

Suppose a product table has about 20,000 items in 10 MB. The filter looks for laptops priced above $3,000. If nothing in the first page matches, the response can contain `Items: []`, `Count: 0` and a `LastEvaluatedKey`. A later page can still contain matching products.

### Use the key to get the next page

Pass the `LastEvaluatedKey` from the response as `ExclusiveStartKey` in the next request. Continue while the key is non-empty. A returned key tells the client where to continue. It does not guarantee that the next page contains matching items.

This example takes a Boto3 DynamoDB `Table` resource. Pass a filter through `scan_options` if needed. The generator yields the items from each page and still moves on when a page returns no items.

```python
def scan_items(table, **scan_options):
    while True:
        page = table.scan(**scan_options)
        yield from page.get("Items", [])

        last_key = page.get("LastEvaluatedKey")
        if not last_key:
            return

        scan_options["ExclusiveStartKey"] = last_key
```

---

## Deep Dive 2: Decimal and JSON Serialization

DynamoDB `Number` supports up to 38 digits of precision. In the Boto3 DynamoDB resource interface, numbers are returned as Python `decimal.Decimal`. The low-level client instead returns typed attributes such as `{"N": "3000.50"}`. Python's standard `json` encoder raises `TypeError` for `Decimal` unless the caller provides a handler. [Boto3 number deserialization](https://boto3.amazonaws.com/v1/documentation/api/latest/_modules/boto3/dynamodb/types.html) · [Python JSON encoder](https://docs.python.org/3/library/json.html)

### Choose an output format based on what reads the file

- If the consumer needs the exact decimal value, export it as a string and document the field type. This works for a field such as a price.
- If the consumer requires a JSON number, use a serializer that supports `Decimal` and check how the consumer reads the number. A consumer that reads it as a binary `float` can still round it.
- Convert to `float` only where approximate values fit the use case. For fields that are defined as whole numbers, converting an integral `Decimal` to `int` is another option.

```python
import json
from decimal import Decimal


def encode_decimal(value):
    if isinstance(value, Decimal):
        return str(value)
    raise TypeError(f"Cannot encode {type(value).__name__} as JSON")


sample = {"price": Decimal("3000.50")}
print(json.dumps(sample, default=encode_decimal))
# {"price": "3000.50"}
```

---

## Deep Dive 3: The Cost of Scan and FilterExpression

### Read capacity depends on the items read

If a full scan evaluates 10 GB of table data and the filter leaves 50 MB of results, capacity is based on the items evaluated across all pages. `FilterExpression` does not reduce the read capacity used by that scan. The read type also matters. An eventually consistent read uses half the capacity of a strongly consistent read for the same read size. [AWS read operations](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/read-write-operations.html) · [AWS guide to DynamoDB Scan](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Scan.html)

To see what a script consumes, pass `ReturnConsumedCapacity="TOTAL"` and record `ConsumedCapacity` on each response. Provisioned tables use read capacity units (RCUs). On-demand tables are billed in read request units (RRUs). Repeated full scans can increase cost and compete with other reads for throughput. Smaller pages and a controlled rate can reduce sudden load, but a full scan still reads through the table. [AWS best practices for Scan](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/bp-query-scan.html)

### When to use Query or Export to S3

- Use `Query` when you know the partition key. A sort key condition can further narrow the items read. [AWS key conditions for Query](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Query.KeyConditionExpressions.html)
- If the app often looks up products by category or another non-key attribute, consider a global secondary index (GSI) that supports that access pattern. Include the extra index storage and write costs when comparing options.
- For a large export, DynamoDB Export to S3 requires point-in-time recovery (PITR). It runs asynchronously and does not consume table read capacity. It writes **DynamoDB JSON** or **Amazon Ion**. To use Parquet, convert the export in a later step. Export and S3 charges still apply. [AWS guide to DynamoDB Export to S3](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/S3DataExport.HowItWorks.html)

---

## Summary & Architectural Takeaways

| Topic | What to check | What to do |
| --- | --- | --- |
| Pagination | A page can have no matching items and still return a key | Pass the key to the next request until it is empty or absent |
| Number format | The Boto3 resource returns `Decimal` | Choose an output format that matches the consumer's precision needs |
| Filtered reads | The filter runs after DynamoDB reads the page | Check `ConsumedCapacity` and use `Query` when the access pattern fits |
| Large exports | Export to S3 requires PITR | Choose DynamoDB JSON or Amazon Ion, then convert if needed |

I would check the pagination loop first, then the number format and read capacity. These three checks tell me whether the export is complete and how much work it creates for the table.

## Published post

[View Blog 3 on Facebook](https://www.facebook.com/photo/?fbid=1389152239965840)
