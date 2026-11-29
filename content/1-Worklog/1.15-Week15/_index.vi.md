---
title: "Worklog Tuần 15"
date: 2026-11-09
weight: 15
chapter: false
pre: " <b> 1.15. </b> "
---

### Mục tiêu tuần 15:

* Tìm hiểu AWS Step Functions để tổ chức và điều phối các bước trong hệ thống serverless; phân biệt `Pass`, `Task`, `Choice`, `Succeed` và `Fail` state.
* Tìm hiểu `Retry`, `Catch`, cách truyền dữ liệu giữa các state và cách đọc lịch sử thực thi để xử lý lỗi trong workflow.
* Tìm hiểu User Pool, App Client và luồng đăng ký, xác nhận tài khoản, đăng nhập trong Amazon Cognito.
* Làm quen với AWS AppSync và GraphQL, hiểu quan hệ giữa schema, resolver và Amazon DynamoDB.
* Tham khảo ba workshop FCJ khác nhau, tách nội dung học tập khỏi các tài nguyên đang vận hành của dự án RakiBookery và lưu ý chi phí khi thực hành.

### Các công việc đã làm trong tuần này:

| Thứ | Công việc | Ngày bắt đầu | Ngày hoàn thành | Nguồn tài liệu |
|:---:|---|:---:|:---:|---|
| 2 |  | 09/11/2026 | 09/11/2026 |  |
| 3 | - Tìm hiểu nền tảng AWS Step Functions, Amazon States Language và cách xây dựng workflow gồm các state cơ bản, phân nhánh xử lý. | 10/11/2026 | 10/11/2026 | [FCJ 000047 – AWS Step Functions](https://000047.awsfcaj.com/vi/) |
| 4 | - Nghiên cứu các phần Task State, State Input/Output và xử lý lỗi `Retry`/`Catch`.<br>&emsp; - Xem cách kiểm tra Execution History trong Step Functions. | 11/11/2026 | 11/11/2026 | [FCJ – Service Orchestration](https://000047.awsfcaj.com/vi/3-orchestration/), [FCJ – Error Handling](https://000047.awsfcaj.com/vi/5-error-handling/) |
| 5 | - Tìm hiểu Amazon Cognito User Pool, App Client và quy trình đăng ký, xác nhận, đăng nhập.<br>&emsp; - Phân biệt User Pool và Identity Pool. | 12/11/2026 | 12/11/2026 | [FCJ 000081 – Amazon Cognito](https://000081.awsfcaj.com/vi/), [Tạo User Pool](https://000081.awsfcaj.com/vi/2-create-user-pool/) |
| 6 | - Tìm hiểu AWS AppSync, GraphQL Schema, Query, Mutation và DynamoDB Resolver.<br>&emsp; - Phân tích cách đọc/ghi dữ liệu qua GraphQL API. | 13/11/2026 | 13/11/2026 | [FCJ 000086 – AWS AppSync](https://000086.awsfcaj.com/), [DynamoDB Resolvers](https://000086.awsfcaj.com/2-tutorial-dynamodb-resolvers/) |

### Kết quả đạt được tuần 15:

&emsp;◉ Thứ 3:
<br>&emsp;&emsp;○ Tìm hiểu khái niệm *service orchestration* và vai trò của State Machine khi một yêu cầu cần được xử lý qua nhiều bước.
<br>&emsp;&emsp;○ Nghiên cứu cấu trúc cơ bản của Amazon States Language (ASL), các state `Pass`, `Choice`, `Task`, `Succeed`, `Fail` và điều kiện chuyển trạng thái.
<br>&emsp;&emsp;○ Liên hệ với dự án RakiBookery để hình dung một workflow kiểm tra dữ liệu đầu vào trước khi chuyển yêu cầu đến một Lambda thử nghiệm riêng; chưa thay đổi Lambda đang vận hành của dự án.

&emsp;◉ Thứ 4:
<br>&emsp;&emsp;○ Tìm hiểu cách Step Functions điều phối Lambda qua `Task` state và truyền dữ liệu bằng `InputPath`, `Parameters` và `ResultPath`.
<br>&emsp;&emsp;○ Phân tích cơ chế `Retry` cho lỗi tạm thời và `Catch` để đưa workflow sang nhánh xử lý lỗi có kiểm soát.
<br>&emsp;&emsp;○ Xem quy trình kiểm tra Execution History, phân biệt lỗi của từng state với lỗi làm thất bại toàn bộ workflow; rút ra yêu cầu tách biệt logic xử lý và điều phối.

&emsp;◉ Thứ 5:
<br>&emsp;&emsp;○ Tìm hiểu dịch vụ Amazon Cognito dành cho ứng dụng web/mobile, đặc biệt là chức năng xác thực và quản lý tài khoản thông qua User Pool.
<br>&emsp;&emsp;○ Nghiên cứu vai trò của App Client, luồng đăng ký – xác minh – đăng nhập và các token được phát hành sau xác thực.
<br>&emsp;&emsp;○ Phân biệt User Pool (xác thực người dùng ứng dụng) với Identity Pool (cấp AWS credentials tạm thời khi phù hợp); chú ý không đưa password, client secret và JWT lên repository hoặc ảnh báo cáo.

&emsp;◉ Thứ 6:
<br>&emsp;&emsp;○ Làm quen với GraphQL và sự khác biệt so với REST: client có thể xác định trường dữ liệu cần lấy thông qua `Query`.
<br>&emsp;&emsp;○ Tìm hiểu `Mutation`, GraphQL Schema và cơ chế resolver kết nối AppSync tới bảng DynamoDB.
<br>&emsp;&emsp;○ Phân tích ví dụ tạo, đọc và cập nhật dữ liệu từ workshop FCJ; xác định các thành phần cần có của một GraphQL API, bao gồm schema, data source, resolver, phương thức authorization và bước kiểm thử truy vấn.
