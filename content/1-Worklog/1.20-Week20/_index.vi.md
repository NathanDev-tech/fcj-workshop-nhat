---
title: "Worklog Tuần 20"
date: 2026-12-14
weight: 20
chapter: false
pre: " <b> 1.20. </b> "
---

### Mục tiêu tuần 20:
- Tìm hiểu AWS KMS, customer managed key, key policy và cách sử dụng SSE-KMS để bảo vệ dữ liệu lưu trên S3.
- Hiểu Amazon Macie, cách nhận diện dữ liệu nhạy cảm và phạm vi của một job quét dữ liệu.
- Tìm hiểu Amazon GuardDuty, cách đọc sample findings và phân biệt dữ liệu mô phỏng với cảnh báo thực tế.
- Liên hệ kiến thức với việc bảo vệ dữ liệu, quản lý quyền và theo dõi hoạt động của dự án RakiBookery.
### Các công việc đã làm trong tuần này:

| Thứ | Công việc | Ngày bắt đầu | Ngày hoàn thành | Nguồn tài liệu |
|:---:|---|:---:|:---:|---|
| 2 |  | 14/12/2026 | 14/12/2026 |  |
| 3 |  | 15/12/2026 | 15/12/2026 |  |
| 4 | Đọc workshop AWS KMS 000033; tìm hiểu customer managed key, alias, key policy và SSE-KMS. Phân tích ví dụ hai role có cùng quyền đọc S3 nhưng khác quyền sử dụng khóa. | 16/12/2026 | 16/12/2026 | [FCAJ 000033 – AWS KMS](https://000033.awsfcaj.com/), [Quyền SSE-KMS](https://docs.aws.amazon.com/AmazonS3/latest/userguide/UsingKMSEncryption.html) |
| 5 | Đọc workshop Amazon Macie 000090; so sánh managed và custom data identifier. Tìm hiểu ví dụ mã nhân viên giả trong CSV, One-time job và cách đọc findings. | 17/12/2026 | 17/12/2026 | [FCAJ 000090 – Amazon Macie](https://000090.awsfcaj.com/) |
| 6 | Đọc workshop Amazon GuardDuty 000098 và hướng dẫn sample findings. Tìm hiểu các trường của finding IAM/S3, cách nhận biết mẫu và sự khác nhau giữa GuardDuty với Security Hub. | 18/12/2026 | 18/12/2026 | [FCAJ 000098 – Amazon GuardDuty](https://000098.awsfcaj.com/), [Hướng dẫn sample findings](https://docs.aws.amazon.com/guardduty/latest/ug/sample_findings.html) |

### Kết quả đạt được tuần 20:
&emsp;◉ Thứ Tư:
<br>&emsp;&emsp;○ Tôi tìm hiểu customer managed key, alias và key policy; phân biệt người quản trị khóa với người sử dụng khóa. Tôi hiểu thêm vai trò của KMS khi S3 lưu object bằng SSE-KMS.
<br>&emsp;&emsp;○ Tôi phân tích ví dụ hai role có cùng quyền đọc S3: role A có `kms:Decrypt`, role B không có quyền này. Theo điều kiện ví dụ, kết quả mong đợi là A đọc được object còn B bị từ chối.
<br>&emsp;&emsp;○ Tôi đọc yêu cầu `kms:GenerateDataKey` khi tải file lên bằng SSE-KMS và `kms:Decrypt` khi đọc file. Tôi hiểu cần kiểm tra key ARN, Region và danh tính đang dùng khi xem xét quyền truy cập dữ liệu dự án.

&emsp;◉ Thứ Năm:
<br>&emsp;&emsp;○ Tôi tìm hiểu managed data identifier và custom data identifier. Với ví dụ `EmpID`, regex `[a-z]{2}-[0-9]{4}` dùng để nhận diện mã giả như `ab-1234` trong file CSV.
<br>&emsp;&emsp;○ Tôi đọc quy trình chọn bucket riêng tư, giới hạn đuôi file `csv`, chọn identifier và tạo One-time job. Tôi hiểu vì sao cần xác định đúng phạm vi quét và theo dõi trạng thái job trước khi xem kết quả.
<br>&emsp;&emsp;○ Tôi tìm hiểu cách đối chiếu finding với bucket, object và dữ liệu đầu vào. Tôi hiểu finding không tự chứng minh đã có rò rỉ; kiến thức này có thể hỗ trợ kiểm tra file dữ liệu của RakiBookery trước khi chia sẻ.

&emsp;◉ Thứ Sáu:
<br>&emsp;&emsp;○ Tôi đọc hướng dẫn tạo sample findings và nhận biết tiền tố `[SAMPLE]` cùng `sample: true` trong JSON. Tôi hiểu các mẫu này dùng dữ liệu mô phỏng để học cách đọc cảnh báo.
<br>&emsp;&emsp;○ Tôi tìm hiểu các trường cần xem trong ví dụ finding IAM/S3: loại, severity, tài nguyên, thời gian và hành động liên quan. Tôi phân biệt việc phát hiện dấu hiệu bất thường với các bước kiểm tra, xử lý sau đó.
<br>&emsp;&emsp;○ Tôi so sánh GuardDuty với Security Hub đã học: GuardDuty phát hiện mối đe dọa; Security Hub tập hợp findings và đánh giá kiểm soát bảo mật. Tôi liên hệ nội dung với việc theo dõi tài khoản, credentials và workload của RakiBookery.