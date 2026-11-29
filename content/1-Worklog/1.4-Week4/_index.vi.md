---
title: "Worklog Tuần 4"
date: 2026-08-26
weight: 4
chapter: false
pre: " <b> 1.4. </b> "
---

### Mục tiêu tuần 4:

* Tìm hiểu cách xây dựng Data Lake trên AWS, từ thu thập và lưu trữ đến lập danh mục, xử lý và phân tích dữ liệu.

### Các công việc đã làm trong tuần này:

| Thứ | Công việc | Ngày bắt đầu | Ngày hoàn thành | Nguồn tài liệu |
|:---:|---|:---:|:---:|---|
| 4 | - Tìm hiểu kiến trúc Data Lake trên AWS, các loại dữ liệu có thể lưu và cách tổ chức các bước Ingest, Store, Catalog, Transform và Analyze.<br>&emsp; + Xem cách Amazon S3 lưu dữ liệu thô và dữ liệu đã xử lý, AWS Glue Crawler nhận diện schema và AWS Glue Data Catalog quản lý metadata.<br>&emsp; + Tìm hiểu cách Amazon Athena dùng SQL để truy vấn dữ liệu trên Amazon S3.<br>&emsp; + Vẽ sơ đồ bằng biểu tượng dịch vụ AWS và tìm hiểu chi phí của Amazon S3, AWS Glue và Amazon Athena. | 26/08/2026 | 26/08/2026 | [AWS Cloud Journey](https://cloudjourney.awsfcaj.com/)<br>[Amazon S3 User Guide](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html)<br>[AWS Glue Crawler với Amazon Athena](https://docs.aws.amazon.com/athena/latest/ug/schema-crawlers.html) |
| 5 | - Thực hành workshop Data Lake on AWS. Tạo và quản lý vùng lưu trữ trên Amazon S3, rồi cấu hình Amazon Kinesis Data Firehose để đưa dữ liệu streaming vào S3.<br>&emsp; + Tìm hiểu cách AWS Glue Crawler phát hiện schema và AWS Glue Data Catalog lưu tên bảng, schema và vị trí dữ liệu.<br>&emsp; + Dùng Amazon Athena để kiểm tra và truy vấn dữ liệu trên S3 bằng SQL.<br>&emsp; + Rà lại các tài nguyên đã tạo trong lab và ghi nhận bước dọn tài nguyên để tránh phát sinh chi phí.<br>&emsp; + Xem video AWS Certified Cloud Practitioner CLF-C02 của ExamPro. Ôn AWS Global Infrastructure, gồm Region, Availability Zone, Edge Location và cách hạ tầng hỗ trợ tính sẵn sàng, khả năng mở rộng và độ trễ thấp. | 27/08/2026 | 27/08/2026 | [AWS Cloud Journey](https://cloudjourney.awsfcaj.com/)<br>[Data Lake on AWS Workshop](https://000035.awsfcaj.com/)<br>[AWS Certified Cloud Practitioner CLF-C02 - ExamPro Full Course](https://www.youtube.com/watch?v=7HKot-brXFE) |
| 6 | - Phân tích dữ liệu Data Lake từ workshop First Cloud Journey bằng SQL trên Amazon Athena. Kiểm tra danh sách tài nguyên và xác nhận luồng dữ liệu từ Thứ 5 đã sẵn sàng cho phân tích.<br>&emsp; + Dùng `SHOW TABLES` và `DESCRIBE` để xem bảng và schema trong Glue Data Catalog trước khi truy vấn dữ liệu trên S3.<br>&emsp; + Kiểm tra giá trị NULL, UUID trùng và activity không hợp lệ. Đếm tổng số event, số thiết bị khác nhau, xem phân bố activity và tìm các track có nhiều lượt phát nhất.<br>&emsp; + Tìm hiểu cách giới hạn lượng dữ liệu Athena quét để giảm chi phí và cách dùng `CREATE TABLE AS SELECT` (CTAS) để lưu dữ liệu đã xử lý ở định dạng Parquet.<br>&emsp; + Dùng AWS CloudTrail để xem hoạt động API và thay đổi tài nguyên. Kiểm tra chi phí trong Billing/Cost Management.<br>&emsp; + Dọn tài nguyên lab sau khi phân tích, gồm Firehose, Glue, CloudFormation, IAM và dữ liệu trên S3. Ghi lại kết quả thực hành trong phần tổng kết tuần. | 28/08/2026 | 28/08/2026 | Athena SQL, Audit, Cleanup và Tổng kết<br>[AWS CloudTrail Documentation](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/view-cloudtrail-events.html)<br>[Amazon Athena Documentation](https://docs.aws.amazon.com/athena/latest/ug/getting-started.html) |

### Kết quả đạt được tuần 4:

&emsp;◉ Thứ 4:
<br>&emsp;&emsp;○ Phân biệt dữ liệu có cấu trúc, bán cấu trúc và phi cấu trúc trong Data Lake, cũng như dữ liệu thô và dữ liệu đã xử lý.
<br>&emsp;&emsp;○ Giải thích được luồng trên sơ đồ. S3 lưu dữ liệu và kết quả truy vấn, Glue Crawler quét tệp và nhận diện schema, Glue Data Catalog quản lý metadata, còn Athena truy vấn S3 bằng SQL mà không cần máy chủ cơ sở dữ liệu.
<br>&emsp;&emsp;○ Nêu được các metadata trong Data Catalog, gồm tên bảng, cột, kiểu dữ liệu, định dạng tệp và vị trí dữ liệu.
<br>&emsp;&emsp;○ Biết cách giảm lượng dữ liệu Athena quét và chỉ chạy Glue Crawler khi cần cập nhật schema để kiểm soát chi phí.
<br>&emsp;&emsp;○ Hoàn thành sơ đồ dùng biểu tượng dịch vụ AWS, đường nối và nhãn tiếng Anh.

{{< figure src="images/Week8_Wednesday_S3_DataLake.png" title="Hình 1: Kiến trúc Data Lake trên AWS với Amazon S3, AWS Glue và Amazon Athena" width="850" >}}

&emsp;◉ Thứ 5:
<br>&emsp;&emsp;○ Hoàn thành phần cấu hình của workshop và kiểm tra được luồng dữ liệu từ Firehose đến S3, Glue và Athena.
<br>&emsp;&emsp;○ Biết cách xem schema qua Glue Data Catalog và truy vấn dữ liệu S3 trên Athena.
<br>&emsp;&emsp;○ Nắm được cách phân biệt Region, Availability Zone và Edge Location. Hiểu cách AWS Global Infrastructure hỗ trợ tính sẵn sàng cao, khả năng chịu lỗi và độ trễ thấp.

&emsp;◉ Thứ 6:
<br>&emsp;&emsp;○ Hoàn thành phân tích bằng SQL trên Amazon Athena và đối chiếu schema trước khi chạy truy vấn.
<br>&emsp;&emsp;○ Kiểm tra được dữ liệu NULL, UUID trùng và activity không hợp lệ. Tổng hợp event, số thiết bị, phân bố activity và các track có nhiều lượt phát nhất.
<br>&emsp;&emsp;○ Hiểu cách CTAS tạo bảng từ kết quả truy vấn và lưu dữ liệu đã xử lý ở định dạng Parquet.
<br>&emsp;&emsp;○ Kiểm tra hoạt động API, thay đổi tài nguyên và chi phí sau lab. Hoàn thành bước dọn tài nguyên.
