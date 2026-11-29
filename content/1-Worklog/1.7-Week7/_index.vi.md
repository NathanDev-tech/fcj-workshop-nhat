---

title: "Worklog Tuần 7"

date: 2026-08-17

weight: 7

chapter: false

pre: " <b> 1.7. </b> "

---

### Mục tiêu tuần 7:

* Hiểu AWS Lambda và mô hình Serverless.
* Ôn tập các nội dung AWS Cloud Practitioner CLF-C02 bằng ExamPro.
* Hiểu Amazon SQS và các khái niệm về message queue.
* Bắt đầu làm quen với Grafana và hiểu các chức năng cơ bản về giám sát và trực quan hóa dữ liệu.
* Tìm hiểu cách sử dụng IAM User, IAM Group và IAM Policy để quản lý quyền truy cập vào các AWS resources.
* Tìm hiểu AWS Secrets Manager và cách sử dụng dịch vụ để lưu trữ an toàn các thông tin xác thực và cấu hình nhạy cảm của dự án.
* Thực hành các dịch vụ AWS thông qua các workshop và liên hệ kiến thức với môi trường AWS thực tế.
* Áp dụng kiến thức AWS vào dự án đầu tiên mang tên RakiBookery.

### Các công việc đã làm trong tuần này:

| Thứ | Công việc | Ngày bắt đầu | Ngày hoàn thành | Nguồn tài liệu |
|:---:|---|:---:|:---:|---|
| 2 | - Tìm hiểu AWS Lambda và mô hình Serverless.<br>&emsp; - Cấu hình IAM Role, tạo Lambda Function và thử tự động Start/Stop EC2 để kiểm soát chi phí. | 14/09/2026 | 14/09/2026 | [Optimize EC2 cost with Lambda](https://000022.awsfcaj.com/) |
| 3 | - Ôn tập AWS Certified Cloud Practitioner CLF-C02 bằng ExamPro.<br>&emsp; - Tìm hiểu Amazon SQS, Queue, Message, Producer và Consumer, rồi thực hành gửi và nhận message. | 15/09/2026 | 15/09/2026 | [ExamPro CLF-C02](https://www.exampro.co/clf-c02) |
| 4 | - Tìm hiểu Getting Started with Grafana Basic.<br>&emsp; - Thực hành triển khai và truy cập Grafana trên EC2, tạo IAM User và Group, gắn IAM Policy phù hợp và cấu hình quyền truy cập AWS Secrets Manager cho dự án RakiBookery. | 16/09/2026 | 16/09/2026 | [Getting started with Grafana basic](https://000029.awsfcaj.com/) |
| 5 |  | 17/09/2026 | 17/09/2026 |  |
| 6 |  | 18/09/2026 | 18/09/2026 |  |

### Kết quả đạt được tuần 7:

&emsp;◉ Thứ 2:
<br>&emsp;&emsp;○ Tìm hiểu AWS Lambda và mô hình Serverless.
<br>&emsp;&emsp;○ Tìm hiểu cách AWS Lambda thực thi code mà không yêu cầu tự quản lý trực tiếp máy chủ.
<br>&emsp;&emsp;○ Ôn lại mô hình thực thi theo event của Lambda Function.
<br>&emsp;&emsp;○ Tạo IAM Role cho Lambda và kiểm tra cách cấp các quyền cần thiết cho hàm.
<br>&emsp;&emsp;○ Tạo Lambda Function và cấu hình để thực hiện các tác vụ vận hành trên EC2 instance.
<br>&emsp;&emsp;○ Thực hành sử dụng Lambda để tự động hóa việc Start và Stop EC2.
<br>&emsp;&emsp;○ Kiểm tra kết quả thực thi của Lambda Function và xem cách function tương tác với EC2.
<br>&emsp;&emsp;○ Tìm hiểu cách Lambda có thể giảm nhu cầu duy trì hạ tầng hoạt động liên tục và hỗ trợ tối ưu chi phí EC2.

&emsp;◉ Thứ 3:
<br>&emsp;&emsp;○ Ôn tập các nội dung AWS Certified Cloud Practitioner CLF-C02 bằng ExamPro.
<br>&emsp;&emsp;○ Ôn tập Application Integration, Messaging, Serverless, Security, Shared Responsibility Model và các trường hợp sử dụng của AWS services.
<br>&emsp;&emsp;○ Tìm hiểu Amazon SQS và vai trò của SQS như một dịch vụ message queue.
<br>&emsp;&emsp;○ Tìm hiểu các khái niệm Queue, Message, Producer và Consumer.
<br>&emsp;&emsp;○ Tìm hiểu cách Producer gửi message vào Queue và Consumer lấy message để xử lý.
<br>&emsp;&emsp;○ Tìm hiểu cách Amazon SQS giúp tách các thành phần của ứng dụng và hỗ trợ xử lý message bất đồng bộ.
<br>&emsp;&emsp;○ Thực hành tạo và sử dụng SQS Queue.
<br>&emsp;&emsp;○ Thực hành gửi message vào Queue và nhận message để xử lý.
<br>&emsp;&emsp;○ Ôn lại vai trò của Standard Queue trong xử lý message có khả năng mở rộng và hiểu rằng thứ tự message không được đảm bảo tuyệt đối.

&emsp;◉ Thứ 4:
<br>&emsp;&emsp;○ Tìm hiểu workshop Getting Started with Grafana Basic và làm quen với Grafana cùng giao diện cơ bản.
<br>&emsp;&emsp;○ Tìm hiểu cách dùng Grafana để giám sát và trực quan hóa dữ liệu.
<br>&emsp;&emsp;○ Thực hành chuẩn bị môi trường EC2 để triển khai Grafana và tìm hiểu các bước cơ bản cần thiết để truy cập Grafana.
<br>&emsp;&emsp;○ Thực hành kết nối đến EC2 và kiểm tra các cấu hình cần thiết cho môi trường Grafana.
<br>&emsp;&emsp;○ Làm việc với IAM User và IAM Group để tổ chức quyền truy cập cho các thành viên trong dự án RakiBookery.
<br>&emsp;&emsp;○ Tạo IAM User cho các thành viên tham gia dự án và tổ chức các user vào IAM Group phù hợp.
<br>&emsp;&emsp;○ Gắn các IAM Policy phù hợp vào IAM Group để cấp các quyền cần thiết theo vai trò của từng thành viên.
<br>&emsp;&emsp;○ Tìm hiểu cách IAM User, IAM Group và IAM Policy phối hợp để quản lý quyền truy cập tài nguyên AWS.
<br>&emsp;&emsp;○ Cấu hình AWS Secrets Manager cho dự án RakiBookery để lưu trữ an toàn các thông tin xác thực và thông tin cấu hình nhạy cảm.
<br>&emsp;&emsp;○ Cấu hình quyền IAM phù hợp để các user được ủy quyền có thể truy cập các secret cần thiết mà không phải đưa trực tiếp thông tin nhạy cảm vào source code.
<br>&emsp;&emsp;○ Nắm được cách giữ thông tin xác thực ngoài mã nguồn và quản lý secret tập trung.
<br>&emsp;&emsp;○ Thực hành truy cập môi trường Grafana và tìm hiểu vai trò của port 3000 khi kết nối đến giao diện web Grafana.
<br>&emsp;&emsp;○ Nắm được cách theo dõi và trực quan hóa dữ liệu, phân quyền qua IAM và quản lý cấu hình nhạy cảm trên AWS.
