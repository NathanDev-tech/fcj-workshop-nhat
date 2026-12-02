---
title : "Dọn dẹp tài nguyên"
date : 2024-01-01
weight : 7
chapter : false
pre : " <b> 5.6. </b> "
---

## Mục tiêu

Sau khi hoàn thành dự án RakiBookery, nhóm chúng em tiến hành kiểm tra lại các tài nguyên AWS đã sử dụng cho ứng dụng. Mục đích của công việc này là xác định những tài nguyên không còn cần thiết để có thể dọn dẹp, hạn chế phát sinh chi phí và giữ lại các dữ liệu quan trọng. Trong quá trình thực hiện, nhóm chúng em cũng cần đảm bảo không ảnh hưởng đến những tài nguyên đang được dùng chung với dự án khác.

&emsp;&#8211; **Tài khoản AWS:** `987989461846`
<br>&emsp;&#8211; **Region chính:** `ap-southeast-1` (Singapore).
<br>&emsp;&#8211; **Region khác:** CloudFront và CloudWatch Dashboard được đặt tại `us-east-1`.
<br>&emsp;&#8211; **Script sử dụng:** `rakibookery-cleanup.sh`. Script sử dụng AWS CLI và CloudFormation. Mặc định, script chạy ở chế độ dry-run nên chỉ hiển thị các thao tác dự kiến, không thực hiện thay đổi cho đến khi có tham số `--confirm`.

**Download:** {{< download "scripts/rakibookery-cleanup.sh" "rakibookery-cleanup.sh" >}}

---

## 1. Kiểm kê tài nguyên AWS

Nhóm chúng em thực hiện kiểm tra tài khoản AWS vào ngày 30/11/2026 và ghi lại những tài nguyên có khả năng thuộc dự án RakiBookery. Các tài nguyên được nhóm theo dịch vụ để thuận tiện cho việc xem xét và xác định hướng xử lý.

&emsp;&#8211; **CloudFormation:** Tìm thấy 4 stack gồm `rakibookery-prod-edge`, `rakibookery-compute`, `rakibookery-data-prep` và `rakibookery-cdn-monitoring`.
<br>&emsp;&#8211; **Compute:** Bao gồm ECS cluster/service có tên `rakibookery-prod-*`, Application Load Balancer `rakibookery-prod-edge-alb`, Target Group và ECR repository `rakibookery/php-app`.
<br>&emsp;&#8211; **Network:** Dự án sử dụng VPC `vpc-08044b94fc7838a77` (`RakiBookery-vpc-01`), cùng với subnet, route table, Internet Gateway, security group, 3 VPC endpoint, NAT Gateway `nat-0124e1eac14458ad6` và 3 Elastic IP. Đây là nhóm cần chú ý vì NAT Gateway và Elastic IP có thể tiếp tục phát sinh chi phí khi vẫn còn tồn tại.
<br>&emsp;&#8211; **Database:** Tìm thấy RDS MySQL instance `rakibookery-db-instance` (`db.t4g.micro`), 11 automated snapshot và secret `rakibookery/prod/rds/credentials` trong AWS Secrets Manager.
<br>&emsp;&#8211; **Amazon S3:** Các bucket được tìm thấy gồm `rakibookery-prod-static-…`, `rakibookery-prod-media-…` (đã bật versioning), `rakibookery-prod-logs-…` và `rakibookery-bedrock-…`.
<br>&emsp;&#8211; **Content Delivery:** Có 2 CloudFront distribution với ID `E37AXMCR8I32ZB` và `EL1LL96GOXSJG`. Ngoài ra còn có Origin Access Identity (OAI) và CloudWatch Dashboard liên quan.
<br>&emsp;&#8211; **Serverless:** Các Lambda function gồm `rakibookery-assistant`, `rakibookery-prod-image-process`, `rakibookery-prod-notify`, `rakibookery-prod-admin-notify` và `raki-update-db`. Nhóm chúng em cũng tìm thấy API Gateway `raki-chatbot-api` và SNS topic `rakibookery-prod-notifications`.
<br>&emsp;&#8211; **Log và Alarm:** Bao gồm các log group của Lambda, log group `/ecs/rakibookery-prod` và 4 Auto Scaling alarm.
<br>&emsp;&#8211; **IAM:** Một số role có tên liên quan đến dự án như `rakibookery-*`, `RakiBookery-AI-Handler-*`, `raki-update-db-role-*` và `github-rakibookery-deploy`.
<br>&emsp;&#8211; **Tài nguyên chưa xác định rõ:** Bao gồm secret `raki-bookery/bedrock-api-key`, role và log group của Bedrock Knowledge Base, `ecsTaskExecutionRole`, `rds-monitoring-role`, `VPC-FlowLogs-CloudWatch-Role`, các bucket có tên theo mẫu `cf-templates-*` và `elasticbeanstalk-*`, cùng một IAM user. Nhóm chúng em đưa các tài nguyên này vào nhóm cần kiểm tra thêm, chưa xem chúng là tài nguyên chỉ thuộc RakiBookery.

Qua lần kiểm tra này, nhóm chúng em không tìm thấy tài nguyên DynamoDB, Kinesis, AWS Glue hoặc Amazon Redshift trong region `ap-southeast-1`. Ngoài ra, cũng không tìm thấy tài nguyên có tag RakiBookery tại các region `us-west-2`, `ap-southeast-2`, `ap-northeast-1` và `eu-west-1`.

> **Lưu ý sau lần kiểm tra thứ hai:** Vài phút sau lần audit đầu tiên, nhóm chúng em kiểm tra lại và nhận thấy 4 CloudFormation stack, RDS instance, toàn bộ automated RDS snapshot, ECS cluster và NAT Gateway đã không còn tồn tại. Những thay đổi này không phải do script cleanup thực hiện. Vì vậy, cần xác định người hoặc quy trình đã xóa các tài nguyên trên, đồng thời kiểm tra xem còn manual RDS snapshot hoặc bản export dữ liệu database nào không. Cần audit lại tài khoản trước khi chạy script.
>
> Tại thời điểm kiểm tra lần thứ hai, các tài nguyên vẫn còn gồm 2 CloudFront distribution, 4 S3 bucket, các Lambda function, API Gateway, IAM role và VPC.

## 2. Phân loại tài nguyên

Để dễ theo dõi và hạn chế xóa nhầm, nhóm chúng em chia các tài nguyên thành 3 nhóm:

&emsp;&#8211; **Nhóm A. Có thể xem xét xóa:** Các tài nguyên được xác định chỉ phục vụ RakiBookery, chẳng hạn như CloudFormation stack, ECS, ALB, CloudFront, Lambda và các log liên quan.
<br>&emsp;&#8211; **Nhóm B. Cần sao lưu trước khi xóa:** Những tài nguyên có thể chứa dữ liệu quan trọng như RDS, S3 bucket và snapshot. Cần kiểm tra nội dung và xác nhận bản sao lưu trước khi thực hiện.
<br>&emsp;&#8211; **Nhóm C. Cần xác nhận thêm:** Các tài nguyên có khả năng được dùng chung hoặc chưa xác định rõ chủ sở hữu, chẳng hạn như IAM và một số thành phần mạng. Script không xóa IAM role, tài nguyên Bedrock, manual snapshot hoặc bucket dùng chung.

Việc phân loại này giúp nhóm chúng em kiểm tra mục đích sử dụng của từng tài nguyên trước khi quyết định xóa.

## 3. Thứ tự dọn dẹp trong script

Script được thiết kế theo một thứ tự nhất định vì một số tài nguyên AWS có liên kết và phụ thuộc lẫn nhau.

1. **Sao lưu dữ liệu:** Nếu RDS instance vẫn còn, script sẽ tạo final snapshot. Đối với S3, script sao chép dữ liệu từ từng bucket của dự án sang backup bucket và so sánh kết quả. Nếu dữ liệu sao lưu không khớp, quá trình sẽ dừng lại.

2. **Xóa CloudFormation stack:** Script lần lượt xóa `rakibookery-cdn-monitoring`, `rakibookery-prod-edge` và `rakibookery-compute`.

3. **Xóa RDS:** Script xóa database instance sau khi tạo final snapshot. Automated backup được giữ lại theo mặc định. Script không tự động tắt deletion protection.

4. **Dọn dẹp S3 và data-prep stack:** Script làm rỗng các bucket được chỉ định, bao gồm cả object version và delete marker. Sau đó, script xóa stack `rakibookery-data-prep`. Stack này được xử lý cuối vì những stack khác có sử dụng các export của nó.

5. **Xóa tài nguyên bổ sung (tùy chọn):** Khi sử dụng `--include-extras`, script có thể xóa các Lambda function, API Gateway và log group không được quản lý bởi CloudFormation stack.

6. **Dọn dẹp mạng (tùy chọn):** Khi sử dụng `--include-network`, script có thể xóa NAT Gateway, giải phóng Elastic IP và chỉ xóa VPC khi không còn network interface.

7. **Kiểm tra sau khi dọn dẹp:** Script thực hiện các lệnh chỉ đọc để kiểm tra CloudFormation stack, RDS instance, NAT Gateway, Elastic IP chưa gắn, EBS volume đang ở trạng thái available, CloudFront distribution và S3 bucket còn tồn tại.

## 4. Các bước thực hiện cleanup

### Bước 1. Kiểm tra lại trạng thái tài nguyên

Trước khi chạy script, nhóm chúng em cần kiểm kê lại tài khoản AWS vì một số tài nguyên đã biến mất sau lần audit đầu tiên. Nhóm chúng em cũng cần kiểm tra xem còn manual RDS snapshot hoặc bản export database nào không, đồng thời xác định có cần khôi phục hoặc giữ lại dữ liệu database hay không.

### Bước 2. Xem xét các tài nguyên thuộc nhóm C

Nhóm chúng em cần xác nhận thêm chủ sở hữu và mục đích sử dụng của những tài nguyên chưa rõ ràng.

&emsp;&#8211; Các tài nguyên Bedrock có chỉ phục vụ RakiBookery không?
<br>&emsp;&#8211; Những IAM role nào được tạo riêng cho dự án và có thể xóa?
<br>&emsp;&#8211; Có cần giữ lại automated backup của RDS không?

Chỉ nên xử lý các tài nguyên này sau khi đã xác nhận đầy đủ thông tin.

### Bước 3. Nhập file script vào AWS CloudShell

Tải `rakibookery-cleanup.sh` bằng nút **Download** ở phần mục tiêu phía trên, sau đó nhập file vào AWS CloudShell.

1. Mở **AWS CloudShell** từ thanh công cụ AWS Management Console (biểu tượng terminal góc trên bên phải).

2. Trên thanh công cụ của CloudShell, chọn **Actions → Upload file**, chọn file `rakibookery-cleanup.sh` vừa tải về và nhấn **Upload**.

3. Xác nhận file đã có mặt và cấp quyền thực thi:

```bash
ls -l rakibookery-cleanup.sh
chmod +x rakibookery-cleanup.sh
```

### Bước 4. Chạy thử ở chế độ dry-run

Chạy script mà không có tham số `--confirm`:

```bash
./rakibookery-cleanup.sh \
  --backup-bucket rakibookery-archive-987989461846 \
  --include-extras \
  --include-network
```

Ở chế độ này, script chỉ hiển thị các thao tác dự kiến thực hiện và không chạy lệnh xóa. Nhóm chúng em cần đọc kỹ từng dòng `DRY-RUN:` và so sánh với danh sách tài nguyên mới nhất ở mục 1.

### Bước 5. Thực hiện xóa tài nguyên

Sau khi kiểm tra kết quả dry-run, xác nhận backup bucket và xem lại danh sách tài nguyên, nhóm chúng em mới chạy script với tham số `--confirm`:

```bash
./rakibookery-cleanup.sh \
  --backup-bucket rakibookery-archive-987989461846 \
  --include-extras \
  --include-network \
  --confirm
```

Trước khi tiếp tục, script yêu cầu nhập `DELETE-RAKIBOOKERY` để xác nhận thao tác.

Tham số `--delete-automated-backups` chỉ nên được thêm vào khi đã chắc chắn không còn cần các bản sao lưu tự động của RDS.

### Bước 6. Xử lý các tài nguyên còn lại thủ công

Một số tài nguyên được thiết kế để script không tự động xóa. Sau khi xác nhận chúng chỉ thuộc RakiBookery và không còn cần thiết, nhóm chúng em có thể kiểm tra và xử lý thủ công các IAM role liên quan cùng Bedrock secret. Backup bucket cũng chỉ nên xóa khi dữ liệu bên trong không còn cần sử dụng.

### Bước 7. Kiểm tra kết quả

Sau khi script chạy xong, nhóm chúng em cần xem phần `Verification` trong output và kiểm tra lại tài khoản AWS. Vài ngày sau, nhóm chúng em có thể vào **Billing → Cost Explorer** để theo dõi các khoản phí liên quan đến NAT Gateway, Elastic IP, EBS, CloudFront và S3.

---

## 5. Chi phí và rủi ro cần lưu ý

Trong quá trình kiểm tra, nhóm chúng em xác định một số tài nguyên có thể tiếp tục phát sinh chi phí nếu vẫn còn hoạt động:

&emsp;&#8211; NAT Gateway, Elastic IP, ALB, ECS và RDS là những tài nguyên cần được ưu tiên kiểm tra về chi phí.
<br>&emsp;&#8211; Backup bucket được tạo trong quá trình cleanup cũng có thể phát sinh phí lưu trữ S3 khi vẫn còn dữ liệu.
<br>&emsp;&#8211; S3 media bucket đã bật versioning. Khi dọn dẹp bucket này, cần kiểm tra và xử lý cả các object version và delete marker. Chỉ nên xóa dữ liệu vĩnh viễn sau khi đã xác minh bản sao lưu.

Vì vậy, nhóm chúng em cần kiểm tra kỹ danh sách tài nguyên và kết quả sao lưu trước khi xác nhận thực hiện các thao tác xóa.

## 6. Tổng kết

Thông qua quá trình thực hiện dự án RakiBookery, nhóm chúng em đã có cơ hội tìm hiểu và áp dụng nhiều dịch vụ AWS vào việc xây dựng, triển khai và vận hành ứng dụng. Trong quá trình này, nhóm đã làm việc với các dịch vụ như Amazon EC2, Amazon RDS, Amazon S3, Amazon CloudFront, Amazon ECS, AWS Lambda, Amazon API Gateway, Amazon CloudWatch và một số dịch vụ khác để xây dựng hệ thống.

Sau khi hoàn thành các công việc triển khai, nhóm chúng em tiến hành kiểm tra lại toàn bộ tài nguyên AWS được sử dụng cho dự án. Nhóm đã phân loại tài nguyên theo mức độ cần thiết, xác định những tài nguyên có thể xóa, những tài nguyên cần sao lưu trước và những tài nguyên cần kiểm tra thêm để tránh ảnh hưởng đến các dịch vụ dùng chung.

Bên cạnh đó, nhóm đã xây dựng script `rakibookery-cleanup.sh` sử dụng AWS CLI và CloudFormation nhằm hỗ trợ quá trình dọn dẹp tài nguyên. Script được thiết kế với chế độ dry-run mặc định, giúp kiểm tra các thao tác dự kiến trước khi thực hiện xóa. Nhóm cũng chú trọng đến việc sao lưu dữ liệu RDS, S3 và kiểm tra các tài nguyên còn tồn tại sau quá trình cleanup.

Qua dự án này, nhóm chúng em đã hiểu rõ hơn về cách triển khai và quản lý hạ tầng trên AWS, cách các dịch vụ liên kết với nhau, cũng như tầm quan trọng của việc quản lý chi phí, bảo vệ dữ liệu và kiểm soát tài nguyên sau khi dự án kết thúc. Đây cũng là cơ hội để nhóm vận dụng kiến thức đã học vào một dự án thực tế và tích lũy thêm kinh nghiệm làm việc với môi trường Cloud Computing.

Nhìn chung, dự án RakiBookery đã giúp nhóm chúng em củng cố kiến thức về AWS và cải thiện kỹ năng triển khai, quản lý cũng như xử lý các vấn đề liên quan đến hạ tầng Cloud.