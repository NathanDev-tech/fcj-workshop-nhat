---
title : "Cost Monitoring & Alerts"
date : 2024-01-01
weight : 4
chapter : false
pre : " <b> 5.6.4 </b> "
---

### 5.5.4.1. Thiết lập AWS Budget và Ngân sách hàng tháng

Mở **AWS Billing and Cost Management Console** → chọn **Budgets** và chọn **Create budget**, sau đó chọn loại **Cost budget** và thiết lập các thông số sau:

**Budget name:** Nhập tên `My-200$-budget`.

**Period:** Chọn **Monthly** để theo dõi ngân sách theo chu kỳ từng tháng.

**Budget renewal type:** Chọn **Recurring budget** (ngân sách tự động làm mới vào ngày đầu tiên của mỗi tháng).

**Start month:** Chọn tháng bắt đầu áp dụng (ví dụ: `Jul 2026`).

**Budgeting method:** Chọn **Fixed** để theo dõi dựa trên một số tiền cố định hàng tháng.

**Enter your budgeted amount ($):** Nhập `200.00` (đặt hạn mức ngân sách $200.00/tháng).

![image045.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image045.jpg)

![Chọn loại Cost budget](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image046.png)

![Đặt ngân sách định kỳ hằng tháng](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image047.png)

![image048.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image048.jpg)

### 5.5.4.2. Cấu hình Phạm vi Ngân sách (Budget Scope) và Thẻ Tag

**Budget scope:** Chọn **All AWS services (Recommended)** để lọc chi phí theo dõi toàn bộ tài khoản AWS.

<!-- **Filters:** Chọn lọc theo **Tag: Project included (1)** với giá trị `RakiBookery`.

**Advanced options:** Giữ **Aggregate costs by** là **Unblended costs**. -->

<!-- **Tags (optional):** Khai báo các thẻ quản lý tài nguyên cho Budget:

- **Key:** `Project` | **Value - optional:** `RakiBookery`
- **Key:** `ManagedBy` | **Value - optional:** `CloudFormation` -->

![image049.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image049.jpg)

### 5.5.4.3. Thiết lập Cảnh báo (Alerts) và Kiểm tra Trang Chi tiết Ngân sách

Mở **Budgets** → chọn `raki-monthly-budget` để xem thông tin chi tiết và kiểm tra trạng thái **Budget health** cũng như cấu hình các ngưỡng cảnh báo (**Alerts**):

**Budget health:** Trạng thái hiển thị **Healthy** khi chi phí hiện tại (**Current vs. budgeted**) chưa vượt quá hạn mức $40.00.

**Cấu hình 3 ngưỡng cảnh báo (Alerts):**

- **Actual cost > 12.5%:** Kích hoạt cảnh báo khi chi phí thực tế vượt quá **12.5%** ($25.00) so với ngân sách $200.00.

![image050.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image050.jpg)

- **Actual cost > 25%:** Kích hoạt cảnh báo khi chi phí thực tế vượt quá **25%** ($50.00) so với ngân sách $200.00.

![image051.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image051.jpg)

- **Actual cost > 50%:** Kích hoạt cảnh báo khi chi phí thực tế vượt quá **50%** ($100.00) so với ngân sách $200.00.

![image052.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image052.jpg)

- **Actual cost > 75%:** Kích hoạt cảnh báo khi chi phí thực tế vượt quá **75%** ($150.00) so với ngân sách $200.00.

![image053.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image053.jpg)

![image054.jpg](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.4-Cost-Monitoring-Alerts/image054.jpg)
