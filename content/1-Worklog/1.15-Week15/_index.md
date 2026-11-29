---
title: "Week 15 Worklog"
date: 2026-11-09
weight: 15
chapter: false
pre: " <b> 1.15. </b> "
---

### Week 15 Objectives:

* Learn how AWS Step Functions runs a serverless workflow with `Pass`, `Task`, `Choice`, `Succeed` and `Fail` states.
* Understand `Retry`, `Catch`, state input/output, and execution history for controlled failure handling.
* Study Amazon Cognito authentication, focusing on User Pools, App Clients, sign-up, user confirmation, and sign-in.
* Learn the basics of AWS AppSync and GraphQL, including schemas, queries, mutations, resolvers and DynamoDB data sources.
* Study three separate official FCJ workshops while keeping practice resources isolated from the running RakiBookery application.

### Tasks completed this week:

| Day | Task | Start Date | Completion Date | Reference Material |
|:---:|---|:---:|:---:|---|
| 2 |  | 09/11/2026 | 09/11/2026 |  |
| 3 | - Reviewed AWS Step Functions, Amazon States Language, basic state types and how to branch a workflow. | 10/11/2026 | 10/11/2026 | [FCJ 000047 – AWS Step Functions](https://000047.awsfcaj.com/vi/) |
| 4 | - Studied Task states, state input/output, `Retry`/`Catch`, and how to inspect workflow execution history. | 11/11/2026 | 11/11/2026 | [FCJ – Service Orchestration](https://000047.awsfcaj.com/vi/3-orchestration/), [FCJ – Error Handling](https://000047.awsfcaj.com/vi/5-error-handling/) |
| 5 | - Reviewed Cognito User Pools and App Clients, the sign-up/confirmation/sign-in flow, and the distinction between User Pools and Identity Pools. | 12/11/2026 | 12/11/2026 | [FCJ 000081 – Amazon Cognito](https://000081.awsfcaj.com/vi/), [Create User Pool](https://000081.awsfcaj.com/vi/2-create-user-pool/) |
| 6 | - Studied how AWS AppSync uses GraphQL schemas, queries, mutations and DynamoDB resolvers to read and write data. | 13/11/2026 | 13/11/2026 | [FCJ 000086 – AWS AppSync](https://000086.awsfcaj.com/), [DynamoDB Resolvers](https://000086.awsfcaj.com/2-tutorial-dynamodb-resolvers/) |

### Week 15 Achievements:

&emsp;◉ Tuesday:
<br>&emsp;&emsp;○ Reviewed service orchestration and the role of state machines when a single request passes through several operations.
<br>&emsp;&emsp;○ Studied the basic Amazon States Language structure, `Pass`, `Choice`, `Task`, `Succeed`, and `Fail` states, and transition rules.
<br>&emsp;&emsp;○ Mapped the concepts to a hypothetical book-request validation workflow for RakiBookery, while keeping this learning exercise separate from its production Lambda functions.

&emsp;◉ Wednesday:
<br>&emsp;&emsp;○ Examined how Task states coordinate Lambda functions and how `InputPath`, `Parameters`, and `ResultPath` affect the data passed between states.
<br>&emsp;&emsp;○ Studied retry policies for transient failures and catch handlers for controlled error paths.
<br>&emsp;&emsp;○ Reviewed execution history as a way to investigate state-level failures and understand why orchestration should be separate from business logic.

&emsp;◉ Thursday:
<br>&emsp;&emsp;○ Learned how Amazon Cognito handles sign-in and user accounts for web and mobile apps.
<br>&emsp;&emsp;○ Reviewed the purpose of User Pools and App Clients, including account registration, verification, sign-in, and issued authentication tokens.
<br>&emsp;&emsp;○ Compared User Pools and Identity Pools. Noted that passwords, client secrets and JWTs should stay out of repositories and screenshots.

&emsp;◉ Friday:
<br>&emsp;&emsp;○ Compared GraphQL with REST, particularly the ability to request specific fields through a GraphQL `Query`.
<br>&emsp;&emsp;○ Studied GraphQL `Mutation`, schema definitions, and AppSync resolvers connecting API operations to DynamoDB.
<br>&emsp;&emsp;○ Reviewed the FCJ examples for creating, reading, and updating data, and identified the components required for a working GraphQL API: schema, data source, resolver, authorization, and test queries.
