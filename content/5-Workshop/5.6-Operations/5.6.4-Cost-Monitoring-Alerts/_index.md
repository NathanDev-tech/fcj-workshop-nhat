---
title : "Cost Monitoring & Alerts"
date : 2024-01-01
weight : 4
chapter : false
pre : " <b> 5.6.4 </b> "
---

### 5.5.4.1. Set Up an AWS Budget and Monthly Spending Limit

Open the **AWS Billing and Cost Management Console** → select **Budgets** and click **Create budget**, then choose the **Cost budget** type and configure the following settings:

**Budget name:** Enter `My-200$-budget`.

**Period:** Select **Monthly** to track the budget on a monthly cycle.

**Budget renewal type:** Select **Recurring budget** (the budget is automatically renewed on the first day of each month).

**Start month:** Select the month the budget should begin (for example: `Jul 2026`).

**Budgeting method:** Select **Fixed** to track based on a fixed monthly amount.

**Enter your budgeted amount ($):** Enter `200.00` (set a monthly budget limit of $200.00).

![image045.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image045.jpg)

![Choose the Cost budget type](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image046.png)

![Set a recurring monthly budget](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image047.png)

![image048.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image048.jpg)

### 5.5.4.2. Configure the Budget Scope and Tags

**Budget scope:** Select **All AWS services (Recommended)** to filter costs and monitor the entire AWS account.

<!-- **Filters:** Filter by **Tag: Project included (1)** with the value `RakiBookery`.

**Advanced options:** Keep **Aggregate costs by** set to **Unblended costs**. -->

<!-- **Tags (optional):** Add resource-management tags to the Budget:

- **Key:** `Project` | **Value - optional:** `RakiBookery`
- **Key:** `ManagedBy` | **Value - optional:** `CloudFormation` -->

![image049.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image049.jpg)

### 5.5.4.3. Configure Alerts and Review Budget Details

Open **Budgets** → select `raki-monthly-budget` to view the details and check **Budget health** as well as configure the alert thresholds (**Alerts**):

**Budget health:** The status displays as **Healthy** when the current cost (**Current vs. budgeted**) has not exceeded the $40.00 limit.

**Configure 3 alert thresholds (Alerts):**

- **Actual cost > 12.5%:** Triggers an alert when actual spending exceeds **12.5%** ($25.00) of the $200.00 budget.

![image050.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image050.jpg)

- **Actual cost > 25%:** Triggers an alert when actual spending exceeds **25%** ($50.00) of the $200.00 budget.

![image051.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image051.jpg)

- **Actual cost > 50%:** Triggers an alert when actual spending exceeds **50%** ($100.00) of the $200.00 budget.

![image052.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image052.jpg)

- **Actual cost > 75%:** Triggers an alert when actual spending exceeds **75%** ($150.00) of the $200.00 budget.

![image053.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image053.jpg)

![image054.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image054.jpg)
