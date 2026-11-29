---
title: "Worklog Tuần 17"
date: 2026-11-23
weight: 17
chapter: false
pre: " <b> 1.17. </b> "
---

### Mục tiêu tuần 17:

### Các công việc đã làm trong tuần này:

| Thứ | Công việc | Ngày bắt đầu | Ngày hoàn thành | Nguồn tài liệu |
|:---:|---|:---:|:---:|---|
| 2 | - Rà lại kiến trúc hệ thống RakiBookery.<br>&emsp; - Kiểm tra cách ECS, Application Load Balancer, CloudFront, S3 và RDS phối hợp.<br>&emsp; - Đối chiếu sơ đồ với hạ tầng thực tế để xác định tài nguyên đang dùng và phần cần điều chỉnh. | 23/11/2026 | 23/11/2026 | [AWS – ECS Troubleshooting](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/troubleshooting.html) |
| 3 | - Học FCJ Lab – Amazon CloudWatch Observability.<br>&emsp; - Dùng CloudWatch Logs Insights để tìm lỗi trong ECS và Lambda, kiểm tra metrics và tìm hiểu CloudWatch Alarms.<br>&emsp; - Dùng các log group sẵn có và chưa bật thêm tính năng giám sát trả phí. | 24/11/2026 | 24/11/2026 | [FCJ Workshop 000008 – CloudWatch](https://000008.awsfcaj.com/vi/) |
| 4 | - Kiểm thử Session và Payment.<br>&emsp; - Kiểm tra đăng nhập Admin, chuyển trang quản trị, cookie/session PHP và cấu hình CloudFront cho nội dung động.<br>&emsp; - Phân tích callback, webhook, trạng thái đơn hàng và khả năng xử lý sự kiện thanh toán lặp lại.<br>&emsp; - Kiểm thử thanh toán trong môi trường sandbox. | 25/11/2026 | 25/11/2026 | [AWS – CloudFront Cookies](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Cookies.html) |
| 5 | - Thực hiện Amazon Bedrock Agent & Knowledge Base Testing.<br>&emsp; - Kiểm tra liên kết Knowledge Base, quyền truy cập mô hình, khả năng truy xuất thông tin nhà sách và phản hồi của Agent với câu hỏi ngoài phạm vi dữ liệu.<br>&emsp; - Dùng cửa sổ Test và Trace để phân tích lỗi. | 26/11/2026 | 26/11/2026 | [AWS – Test Bedrock Agents](https://docs.aws.amazon.com/bedrock/latest/userguide/agents-test.html) |
| 6 | - Kiểm thử và viết tài liệu ở mục End-to-End Testing & Technical Documentation.<br>&emsp; - Kiểm thử các luồng từ Frontend qua CloudFront/ALB đến ECS, RDS và các tính năng chatbot.<br>&emsp; - Chụp ảnh và ghi Pass/Fail cho các ca kiểm thử. Liệt kê vấn đề còn lại và hoàn thiện phần kiểm thử trong báo cáo dự án. | 27/11/2026 | 27/11/2026 | [FCJ – CI/CD với ECS (tham khảo quy trình kiểm tra triển khai)](https://000017.awsfcaj.com/vi/) |

### Kết quả đạt được tuần 17:

&emsp;◉ Thứ 2:
<br>&emsp;&emsp;○ Cập nhật sơ đồ kiến trúc.
<br>&emsp;&emsp;○ Lập bảng cấu hình và danh sách vấn đề cần xử lý.

&emsp;◉ Thứ 3:
<br>&emsp;&emsp;○ Lưu các câu truy vấn Logs Insights.
<br>&emsp;&emsp;○ Lập bảng thống kê lỗi và chụp ảnh kết quả.

&emsp;◉ Thứ 4:
<br>&emsp;&emsp;○ Lập test case đăng nhập và thanh toán.
<br>&emsp;&emsp;○ Lưu minh chứng lỗi và ghi phương án khắc phục.

&emsp;◉ Thứ 5:
<br>&emsp;&emsp;○ Lưu bộ câu hỏi kiểm thử chatbot, kết quả đánh giá và minh chứng Trace.

&emsp;◉ Thứ 6:
<br>&emsp;&emsp;○ Hoàn thành bảng kiểm thử E2E và thư mục screenshots.
<br>&emsp;&emsp;○ Hoàn thành báo cáo kết quả và tổng kết Tuần 17.
