---
title: "Worklog Tuần 18"
date: 2026-11-30
weight: 18
chapter: false
pre: " <b> 1.18. </b> "
---

### Mục tiêu tuần 18:

- Ôn tập quy trình bảo vệ và khôi phục dữ liệu bằng AWS Backup, bao gồm Backup Plan, Backup Vault, thông báo và kiểm tra Restore.
- Tìm hiểu AWS Security Hub và cách tập trung các phát hiện bảo mật, đánh giá hệ thống theo các tiêu chuẩn bảo mật.
- Tìm hiểu quy trình đóng gói và triển khai ứng dụng bằng Docker, từ môi trường local đến máy chủ EC2.
- Phân biệt cách triển khai ứng dụng bằng Docker Image trực tiếp và bằng Docker Compose.
- Tìm hiểu cách lưu trữ và phân phối Docker Image bằng Amazon ECR hoặc Docker Hub.

### Các công việc đã làm trong tuần này:

| Thứ | Công việc | Ngày bắt đầu | Ngày hoàn thành | Nguồn tài liệu |
|:---:|---|:---:|:---:|---|
| 2 |  | 30/11/2026 | 30/11/2026 |  |
| 3 |  | 01/12/2026 | 01/12/2026 |  |
| 4 | - Học AWS Backup – Workshop 000013.<br>&emsp; - Tìm hiểu Backup Plan, Backup Vault, gán tài nguyên, thông báo SNS và kiểm tra Restore.<br>&emsp; - Hiểu vai trò của RPO (Recovery Point Objective) và RTO (Recovery Time Objective).<br>&emsp; - Thực hành quy trình kiểm tra khả năng khôi phục dữ liệu từ bản backup. | 02/12/2026 | 02/12/2026 | [FCJ Workshop 000013 – AWS Backup](https://000013.awsfcaj.com/) |
| 5 | - Học AWS Security Hub – Workshop 000018.<br>&emsp; - Bật Security Hub CSPM trong môi trường lab.<br>&emsp; - Tìm hiểu ba tiêu chuẩn: AWS Foundational Security Best Practices, CIS AWS Foundations Benchmark và PCI DSS.<br>&emsp; - Xem Security Score và kết quả đánh giá từng control.<br>&emsp; - Phân biệt Security Score với Security Finding. | 03/12/2026 | 03/12/2026 | [FCJ Workshop 000018 – Security Hub](https://000018.awsfcaj.com/) |
| 6 | - Học Containerization with Docker – Workshop 000015.<br>&emsp; - Triển khai ứng dụng local và chuẩn bị VPC/Security Group/IAM.<br>&emsp; - Tìm hiểu cấu hình EC2 và RDS cho ứng dụng.<br>&emsp; - So sánh triển khai bằng Docker Image và Docker Compose.<br>&emsp; - Đẩy Docker Image lên Amazon ECR hoặc Docker Hub.<br>&emsp; - Thực hiện cleanup tài nguyên lab. | 04/12/2026 | 04/12/2026 | [FCJ Workshop 000015 – Deploy on Docker](https://000015.awsfcaj.com/) |

### Kết quả đạt được tuần 18:

&emsp;◉ Thứ 4:
<br>&emsp;&emsp;○ Hoàn thành `aws-backup-notes.md` với các khái niệm Backup Plan, Backup Vault, Recovery Point.
<br>&emsp;&emsp;○ Vẽ sơ đồ quy trình Backup Plan → Backup Vault → Recovery Point → Restore.
<br>&emsp;&emsp;○ Lập checklist kiểm tra Restore và tích hợp thông báo SNS.

&emsp;◉ Thứ 5:
<br>&emsp;&emsp;○ Hoàn thành `security-hub-notes.md` với các tiêu chuẩn bảo mật.
<br>&emsp;&emsp;○ Lập bảng so sánh AWS Foundational Security Best Practices, CIS AWS Foundations Benchmark và PCI DSS.
<br>&emsp;&emsp;○ Lưu checklist rà soát Security Score và Findings.

&emsp;◉ Thứ 6:
<br>&emsp;&emsp;○ Hoàn thành `docker-deployment-notes.md` với quy trình triển khai Docker.
<br>&emsp;&emsp;○ Vẽ sơ đồ triển khai từ local → EC2 → RDS với Docker Image và Docker Compose.
<br>&emsp;&emsp;○ Lưu ghi chú lệnh ECR/Docker Hub và cấu hình kết nối cơ sở dữ liệu.
