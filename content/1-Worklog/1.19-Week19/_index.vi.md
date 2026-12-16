---
title: "Worklog Tuần 19"
date: 2026-12-07
weight: 19
chapter: false
pre: " <b> 1.19. </b> "
---

### Mục tiêu tuần 19:
* Tìm hiểu cách chuyển đổi cấu trúc cơ sở dữ liệu và di chuyển dữ liệu bằng AWS Schema Conversion Tool (SCT) và AWS Database Migration Service (DMS).
* Nắm được các thành phần chính của Amazon ECS và quy trình triển khai ứng dụng container.
* Tìm hiểu cách xây dựng và triển khai ứng dụng ECS bằng GitLab CI, GitHub Actions và AWS CodeBuild.
* Tìm hiểu cách giám sát ứng dụng container và thu thập log.
* Ôn lại các vấn đề về quyền IAM, cấu hình mạng và dọn dẹp tài nguyên để kiểm soát chi phí AWS.
### Các công việc đã làm trong tuần này:

| Thứ | Công việc | Ngày bắt đầu | Ngày hoàn thành | Nguồn tài liệu |
|:---:|---|:---:|:---:|---|
| 2 |  | 07/12/2026 | 07/12/2026 |  |
| 3 |  | 08/12/2026 | 08/12/2026 |  |
| 4 | - Tìm hiểu Database Schema Conversion & Migration – Workshop 000043.<br>&emsp; - Phân biệt vai trò của AWS SCT và AWS DMS trong quá trình di chuyển cơ sở dữ liệu.<br>&emsp; - Tìm hiểu cấu hình database nguồn, database đích, replication instance, endpoint và migration task.<br>&emsp; - Tìm hiểu Full Load và Change Data Capture (CDC).<br>&emsp; - Xem cách giám sát migration task thông qua CloudWatch Metrics, Task Logs và Table Statistics. | 09/12/2026 | 09/12/2026 | [FCJ Workshop 000043 – Database Schema Conversion & Migration](https://000043.awsfcaj.com/) |
| 5 | - Tìm hiểu Deploy Applications on Amazon Elastic Container Service – Workshop 000016.<br>&emsp; - Nắm được vai trò của ECS Cluster, Task Definition, Task và Service.<br>&emsp; - Tìm hiểu cách lưu trữ container image trên Amazon ECR hoặc Docker Hub.<br>&emsp; - Tìm hiểu AWS Cloud Map và chức năng service discovery.<br>&emsp; - Tìm hiểu ECS Service, Target Group, Application Load Balancer và khả năng mở rộng dịch vụ. | 10/12/2026 | 10/12/2026 | [FCJ Workshop 000016 – Deploy Applications on Amazon ECS](https://000016.awsfcaj.com/) |
| 6 | - Tìm hiểu Deploying CI/CD with ECS Container – Workshop 000017.<br>&emsp; - Tìm hiểu quy trình CI/CD cơ bản với GitLab CI, GitHub Actions và AWS CodeBuild.<br>&emsp; - Xem cách sử dụng GitLab Runner, pipeline variables và quyền IAM.<br>&emsp; - Tìm hiểu cách build các thành phần frontend và backend của ứng dụng.<br>&emsp; - Tìm hiểu CloudWatch Container Insights và FireLens trong giám sát, thu thập log.<br>&emsp; - Rà soát các bước dọn dẹp tài nguyên sau workshop. | 11/12/2026 | 11/12/2026 | [FCJ Workshop 000017 – Deploying CI/CD with ECS Container](https://000017.awsfcaj.com/) |

### Kết quả đạt được tuần 19:
&emsp;◉ Thứ Tư:
<br>&emsp;&emsp;○ Hiểu được sự khác nhau giữa vai trò của AWS SCT và AWS DMS trong quy trình di chuyển cơ sở dữ liệu.
<br>&emsp;&emsp;○ Nắm được các bước chính gồm chuẩn bị database nguồn/đích, replication instance, endpoint và migration task.
<br>&emsp;&emsp;○ Hiểu cách Full Load và CDC hỗ trợ di chuyển dữ liệu và cập nhật các thay đổi phát sinh.
<br>&emsp;&emsp;○ Tổng hợp được các thông tin cần theo dõi như CloudWatch Metrics, Task Logs và Table Statistics.

&emsp;◉ Thứ Năm:
<br>&emsp;&emsp;○ Hiểu được các thành phần chính của Amazon ECS gồm Cluster, Task Definition, Task và Service.
<br>&emsp;&emsp;○ Tìm hiểu cách lưu trữ container image trên ECR hoặc Docker Hub để ECS sử dụng.
<br>&emsp;&emsp;○ Nắm được vai trò của Cloud Map, Target Group và Application Load Balancer trong quá trình triển khai ứng dụng.
<br>&emsp;&emsp;○ Củng cố kiến thức về triển khai ECS Service và mở rộng dịch vụ.

&emsp;◉ Thứ Sáu:
<br>&emsp;&emsp;○ So sánh được các bước cơ bản trong quy trình CI/CD bằng GitLab CI, GitHub Actions và AWS CodeBuild.
<br>&emsp;&emsp;○ Hiểu cách cấu hình pipeline và sử dụng quyền IAM trong quá trình triển khai.
<br>&emsp;&emsp;○ Biết thêm vai trò của CloudWatch Container Insights và FireLens trong giám sát, thu thập log.
<br>&emsp;&emsp;○ Nắm được các bước cleanup để tránh duy trì những tài nguyên AWS không còn sử dụng.