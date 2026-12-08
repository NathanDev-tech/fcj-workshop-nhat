---
title: "Bản đề xuất"
date: 2026-09-09
weight: 2
chapter: false
pre: "<b>2. </b>"
---

# RakiBookery
## Tự động hóa quy trình CI/CD trên nền tảng AWS
### 1. Tổng quan dự án

RakiBookery là nền tảng thương mại điện tử chuyên cung cấp dịch vụ quản lý và bán sách trực tuyến. Hệ thống tích hợp các chức năng cốt lõi bao gồm: danh mục sản phẩm, giỏ hàng, quản lý đơn hàng (Order), chương trình khuyến mãi (Promo), xử lý tài nguyên ảnh tải lên, gợi ý sản phẩm thông minh và gửi thông báo đơn hàng. Với đặc điểm xử lý giao dịch mua bán theo thời gian thực và lưu trữ tài nguyên đa phương tiện, hệ thống cần được triển khai trên một hạ tầng có khả năng mở rộng linh hoạt, bảo mật cao và dễ dàng vận hành.

Đề xuất này trình bày giải pháp triển khai hệ thống RakiBookery trên nền tảng Amazon Web Services (AWS) tại Region Singapore (`ap-southeast-1`) theo kiến trúc Cloud-Native, đáp ứng các yêu cầu về tính sẵn sàng cao, bảo mật nhiều lớp và tự động hóa vận hành. Mục tiêu của giải pháp là xây dựng một hạ tầng có khả năng tái sử dụng, chuẩn hóa quy trình theo định hướng DevOps trong môi trường Production.

- **Thời gian thực hiện dự án:** 4 Sprints / 4 tuần
- **Quy mô nhân sự:** 4 thành viên

---

### 2. Phát biểu vấn đề

#### Hiện trạng
Trước khi triển khai đề xuất, dự án RakiBookery mới chỉ tồn tại ở dạng mã nguồn ứng dụng (PHP Web Application & MySQL Database) hoạt động cục bộ, gặp phải một số hạn chế:

- **Bảo mật chưa được thắt chặt:** Chưa áp dụng quy định bắt buộc xác thực đa yếu tố (Force MFA Policy) cho toàn bộ IAM users, chưa áp dụng nguyên tắc phân quyền tối thiểu (Least Privilege) và thông tin kết nối Database còn lưu trữ dưới dạng plain-text.
- **Hạ tầng đơn lẻ, thiếu phân tách mạng:** Ứng dụng và Database chạy chung hoặc chưa được phân tách rõ ràng vào các Private Subnets trong VPC.
- **Quy trình xử lý thủ công:** Việc tải và xử lý ảnh sản phẩm chưa được tự động hóa; hệ thống thiếu các cơ chế thông báo tự động và AI hỗ trợ gợi ý sản phẩm cho người dùng.

#### Mục tiêu
- Chuẩn hóa việc đóng gói ứng dụng PHP bằng **Docker Image** và quản lý tập trung trên **Amazon ECR**.
- Triển khai ứng dụng dạng Serverless Container với **Amazon ECS Fargate** kết hợp **Application Load Balancer (ALB)**.
- Xây dựng hạ tầng mạng riêng **Amazon VPC** phân tách Public/Private Subnets tại region Singapore (`ap-southeast-1`).
- Bắt buộc kích hoạt **Force MFA Policy**, quản lý IAM Least Privilege và lưu trữ thông tin nhạy cảm bí mật trên **AWS Secrets Manager**.
- Tự động hóa xử lý sự kiện tải ảnh bằng **AWS Lambda**, gửi cảnh báo/thông báo đơn hàng qua **Amazon SNS** và tích hợp AI gợi ý sách bằng **Amazon Bedrock**.
- Tăng cường bảo mật ứng dụng Web PHP bằng **AWS WAF** tại tầng CloudFront.

#### Giải pháp
- Thiết kế và khởi tạo hạ tầng VPC Multi-Subnet và RDS MySQL trong Private Subnet.
- Đóng gói ứng dụng PHP với Dockerfile và đẩy lên Amazon ECR.
- Định tuyến lưu lượng người dùng qua CloudFront CDN và Application Load Balancer tới ECS Fargate.
- Quản lý secrets tập trung bằng AWS Secrets Manager và bảo vệ thông tin xác thực.
- Thiết lập quy trình Serverless Event-driven với S3 Event Trigger, Lambda và SNS.
- Giám sát toàn bộ hệ thống bằng CloudWatch Dashboards, Alarms và Log Groups.

#### Lợi tức đầu tư
- **Tối ưu hóa chi phí (Cost Efficiency):** Sử dụng mô hình Serverless (ECS Fargate, Lambda) giúp chỉ trả chi phí theo tài nguyên thực tế tiêu thụ.
- **Tăng cường bảo mật (Security First):** Đảm bảo an toàn dữ liệu với Force MFA, Secrets Manager, Private Subnet cách ly Database và AWS WAF chống tấn công Web PHP.
- **Tự động hóa vận hành (Operational Excellence):** Giảm thiểu thao tác thủ công trong quản lý hạ tầng và xử lý dữ liệu truyền thông (media).

---

### 3. Sơ đồ kiến trúc

#### Kiến trúc tổng thể

![AWS Diagram](/images/5-Workshop/5.1-Workshop-overview/aws_diagram.jpg)

Kiến trúc triển khai được xây dựng trên hai Availability Zone để cải thiện tính sẵn sàng:

* **Tên miền & Bảo vệ đầu vào (Edge & Security)**
    * Người dùng truy cập thông qua **Amazon Route 53** để phân giải tên miền.
    * **AWS WAF** được đặt trước lớp phân phối để lọc và bảo vệ hệ thống khỏi các lỗ hổng web và tấn công mạng.

* **Phân phối Frontend & Tệp tĩnh**
    * Nội dung tĩnh được lưu trữ trên **Amazon S3 (Static Web)** và phân phối toàn cầu thông qua **Amazon CloudFront** giúp giảm độ trễ truy cập cho người dùng.

* **Xử lý API & Tính toán (Compute Layer)**
    * Lưu lượng API từ **Amazon CloudFront** được chuyển tới **Application Load Balancer (ALB)** đặt tại Public Subnet.
    * ALB điều hướng các API Call (**2.4 Route API Call**) tới lớp ứng dụng nằm trong **Auto Scaling group** trải dài trên hai Private Subnet của 2 AZ.
    * Lớp xử lý backend kết nối trực tiếp ra bên ngoài với **Amazon S3 (Media)** qua **VPC Endpoints** để thực hiện các thao tác upload/fetch tệp.

* **Tích hợp Trí tuệ nhân tạo (AI & RAG Architecture)**
    * Hệ thống tích hợp khả năng AI thông qua **Amazon Bedrock**.
    * Các truy vấn dữ liệu tri thức được thực hiện qua luồng RAG Embeddings Query (**2.8**) kết nối với **S3 Vector** và **KB Bucket (Knowledge Base)** để trích xuất dữ liệu vector tri thức (**2.9 Fetch Vector Knowledge**).

* **Cơ sở dữ liệu (Database Layer)**
    * **Amazon RDS MySQL** được triển khai theo mô hình Multi-AZ trên các Private Subnet độc lập.
    * Dữ liệu được đồng bộ liên tục giữa Primary Database và Standby Database (**2.6 Sync Replication**) nhằm đảm bảo khả năng chịu lỗi và duy trì tính sẵn sàng của dữ liệu.

* **Quy trình CI/CD & Triển khai tự động**
    * Lập trình viên push mã nguồn lên **GitHub**.
    * **GitHub Actions** tự động xác thực an toàn với **AWS STS** qua giao thức OIDC (**1.2 OIDC Auth**), tiến hành build container image và push lên **Amazon ECR** (**1.3 Push Image**).
    * Quá trình pull image và tự động triển khai phiên bản mới được quản lý và phối hợp thông qua **Amazon API Gateway** (**1.4 Pull & Deploy**).

* **Bảo mật, Quản trị & Hạ tầng dạng Mã (Security & Infrastructure)**
    * **AWS IAM** phân quyền truy cập chi tiết cho từng tài nguyên.
    * **AWS Secrets Manager** lưu trữ và quản lý các thông tin nhạy cảm (API keys, DB credentials).
    * **AWS CloudFormation** được sử dụng để tự động hóa, chuẩn hóa việc khởi tạo và quản lý toàn bộ hạ tầng phần cứng/dịch vụ dạng mã (IaC).

* **Giám sát & Cảnh báo (Observability)**
    * **Amazon CloudWatch** thu thập metric và VPC Flow Logs (**3.1**).
    * Log được chuyển về lưu trữ lâu dài trên **Amazon S3 (Logs)** (**3.2 Archive Logs**).
    * Khi phát hiện sự cố hoặc cảnh báo, **Amazon SNS** tự động gửi thông báo email đến đội ngũ DevOps / EndUser (**3.3 Send Alert**).

#### Kiến trúc kết nối dịch vụ

![AWS Diagram](/images/5-Workshop/5.1-Workshop-overview/aws_diagram2.jpg)

- Người dùng truy cập ứng dụng qua Internet Gateway và Application Load Balancer (ALB).
- Frontend và backend được đóng gói thành container, vận hành bằng Amazon ECS Fargate trong ECS Cluster.
- AWS Cloud Map được sử dụng để quản lý Service Discovery giữa các Container trong ECS Cluster, giúp các dịch vụ giao tiếp nội bộ mà không cần phải cập nhật lại IP khi cập nhật Task Revision mới.

#### Các thành phần kiến trúc

| Trụ cột Well-Architected | Dịch vụ AWS | Vai trò & Chức năng trong Hệ thống |
| --- | --- | --- |
| **Operational Excellence** | **Amazon ECR, Docker** | Viết Dockerfile đóng gói ứng dụng PHP, lưu trữ và quản lý phiên bản Container Images trên ECR. |
| **Security** | **AWS IAM, AWS Secrets Manager, AWS WAF** | Bắt buộc thiết lập Force MFA Policy, phân quyền IAM Least Privilege, bảo mật DB credentials bằng Secrets Manager, gắn AWS WAF ngăn chặn tấn công Web PHP. |
| **Reliability** | **Amazon VPC, Amazon RDS MySQL** | Thiết lập VPC tại Singapore (`ap-southeast-1`) với Public/Private Subnets, Internet Gateway; RDS MySQL chạy trong Private Subnet bật tính năng tự động Backup & Encryption. |
| **Performance Efficiency** | **Amazon ECS Fargate, ALB, CloudFront** | Vận hành ứng dụng dạng Serverless Container trên ECS Fargate trong Private Subnet, điều phối lưu lượng qua ALB và tăng tốc phân phối dữ liệu tĩnh/media qua CloudFront CDN. |
| **Cost Optimization** | **Amazon S3, AWS Fargate** | Phân loại lưu trữ dung lượng qua 3 S3 Buckets chuyên biệt (Static Web, Media bật Encryption & Versioning, Logs); Fargate tính phí theo tài nguyên thực dùng. |
| **Sustainability & Integration** | **AWS Lambda, Amazon SNS, Amazon Bedrock** | Lambda tự động xử lý ảnh upload lên S3 & gửi tin nhắn; Amazon SNS gửi thông báo đơn hàng/lỗi; Amazon Bedrock thử nghiệm gợi ý sách thông minh. |

---

### 4. Timeline & Milestones

| Sprint / Giai đoạn | Hạng mục công việc chính | 
| :--- | :--- | 
| **SPRINT 1: Foundation & Infrastructure** | - **Setup VPC (`AWS-001`):** Tạo VPC, Internet Gateway, Public/Private Subnets, Route Tables, Security Groups.<br>- **RDS MySQL Provisioning (`AWS-002`):** Khởi tạo RDS MySQL trong Private Subnet, bật Backup/Encryption, import `bookstoredb.sql`.<br>- **S3 Buckets (`AWS-003`):** Tạo 3 S3 Buckets (Static Web, Media, Logs), cấu hình Block Public Access & Encryption.<br>- **IAM & Secrets Manager (`IAM-001`):** Tạo IAM Users/Groups, cấu hình Force MFA, lưu DB credentials vào Secrets Manager.<br>- **ECR + Dockerfile (`AWS-004`):** Viết Dockerfile ứng dụng PHP, tạo ECR Repository, build & push image.<br>- **Order + Promo Fullstack (`BE-001`):** Cập nhật CSDL Order và hoàn thiện tính năng Khuyến mãi. |
| **SPRINT 2: Compute & Core Services** | - **Fargate & Task Definition (`AWS-005`):** Khởi tạo ECS Cluster (Fargate), tạo Task Definition kết nối env/secrets từ Secrets Manager.<br>- **ALB + Target Group (`AWS-006`):** Tạo Application Load Balancer, Target Group và Health Check.<br>- **CloudFront & CDN (`AWS-007`):** Phân phối static/media content từ S3 & ALB qua CloudFront Distribution.<br>- **Kết nối PHP app với RDS (`APP-001`):** Cấu hình connection string bí mật và kiểm thử các chức năng CRUD cơ bản. |
| **SPRINT 3: Serverless, Monitoring & Hoàn thiện** | - **SNS Notification (`AWS-008`):** Tạo SNS Topic gửi thông báo đơn hàng/lỗi qua Email.<br>- **Lambda Functions (`AWS-009`):** Viết Lambda xử lý ảnh upload lên S3 & gửi thông báo tự động.<br>- **CloudWatch Monitoring (`OPS-001`):** Tạo CloudWatch Dashboard, cấu hình Alarms (CPU, 5xx, RDS) và Log Groups.<br>- **Amazon Bedrock & AWS WAF (`BEDROCK-001`):**
| **SPRINT 4: Testing & Documents** | - **E2E Testing & Runbook (`QA-001` / `DOCS-001`):** Kiểm thử toàn bộ flow mua hàng, upload ảnh và đóng gói tài liệu vận hành. |

---

### 5. Ngân sách dự kiến

Hệ thống áp dụng mô hình **AWS Pay-As-You-Go** tại Region Singapore (`ap-southeast-1`). Bảng dưới đây là ước tính sơ bộ cho một tháng vận hành liên tục theo kiến trúc hai AZ, lưu lượng thấp; số tiền thực tế phụ thuộc cấu hình và mức sử dụng.

| Dịch vụ AWS | Giả định dùng để ước tính | Chi phí dự kiến (USD/tháng) |
| --- | --- | ---: |
| **Amazon ECS Fargate** | 2 task chạy liên tục, mỗi task 0,5 vCPU và 1 GiB RAM. | $35–45 |
| **Amazon RDS MySQL** | Instance nhỏ triển khai Multi-AZ, khoảng 20 GB lưu trữ. | $70–110 |
| **Application Load Balancer** | 1 ALB hoạt động liên tục, mức sử dụng LCU thấp. | $20–35 |
| **NAT Gateway** | 2 NAT Gateway cho hai AZ, lưu lượng xử lý thấp; S3 truy cập qua VPC Endpoint. | $85–120 |
| **Amazon S3 & CloudFront** | 3 bucket, dung lượng và lưu lượng phân phối thấp. | $5–30 |
| **AWS WAF** | 1 Web ACL và lưu lượng yêu cầu thấp. | $10–25 |
| **Secrets Manager, ECR, CloudWatch, Route 53, Lambda & SNS** | Ít secret, image, log và lượt gọi; chưa gồm lưu lượng tăng đột biến. | $15–40 |
| **Amazon Bedrock** | Thử nghiệm giới hạn; dự trù tối đa $50/tháng, tính theo mức sử dụng. | $0–50 |
| **Tổng dự kiến** | Ước tính cho cấu hình và giả định nêu trên. | **$240–455** |

Ước tính dùng tháng 730 giờ, không tính thuế, ưu đãi/free tier, phí hỗ trợ hoặc chi phí do lưu lượng vượt giả định. Đây là ngân sách tham khảo, không phải báo giá; cần nhập cấu hình triển khai và mức sử dụng thực tế vào [AWS Pricing Calculator](https://calculator.aws/) để có dự toán cập nhật. Nên thiết lập AWS Budgets và cảnh báo chi phí trước khi triển khai.

---

### 6. Đánh giá rủi ro

#### Ma trận rủi ro & Kế hoạch ứng phó

| Rủi ro nhận diện | Khả năng | Ảnh hưởng | Biện pháp giảm thiểu & Kế hoạch ứng phó |
| --- | --- | --- | --- |
| **Lộ thông tin nhạy cảm / DB Credentials** | Thấp | Rất cao | Lưu trữ toàn bộ credentials trên Secrets Manager; bắt buộc áp dụng **Force MFA Policy** cho toàn bộ IAM Accounts. |
| **Sự cố kết nối Database từ Fargate** | Trung bình | Cao | Đặt RDS MySQL trong Private Subnet; cấu hình Security Group chỉ cho phép truy cập nội bộ từ ECS Fargate Tasks. |
| **Tấn công lỗ hổng bảo mật Web PHP** | Trung bình | Cao | Tích hợp **AWS WAF** tại tầng CloudFront để ngăn chặn các kiểu tấn công phổ biến vào ứng dụng PHP. |
| **Lỗi phát sinh khi xử lý upload ảnh** | Trung bình | Trung bình | Tách rời logic xử lý ảnh sang các hàm **AWS Lambda** chạy độc lập theo S3 Event Trigger. |

---

### 7. Kết quả mong đợi

Sau khi hoàn thành triển khai dự án RakiBookery, hệ thống dự kiến đạt được các kết quả sau:

- **Hạ tầng chuẩn hóa Cloud-Native:** Toàn bộ hệ thống Web E-commerce RakiBookery vận hành ổn định, bảo mật trên AWS ECS Fargate và RDS MySQL tại region Singapore.
- **Tự động hóa & Tích hợp AI:** Tự động hóa quy trình xử lý tài nguyên media bằng Serverless Lambda, phát cảnh báo đơn hàng qua SNS và thử nghiệm tính năng AI gợi ý sản phẩm dựa trên Amazon Bedrock.
- **Bảo mật và Vận hành chuẩn mực:** Tuân thủ quy định Force MFA, kiểm soát IAM Least Privilege, mã hóa tài nguyên S3/Secrets và đóng gói bộ tài liệu hướng dẫn vận hành (Runbook) đầy đủ cho nhóm.

---

### 8. Tài liệu tham khảo

[1]: [AWS Well-Architected Framework](https://aws.amazon.com/vi/architecture/well-architected/)

[2]: [Amazon ECS Documentation](https://docs.aws.amazon.com/ecs/)

[3]: [AWS Secrets Manager Developer Guide](https://docs.aws.amazon.com/secretsmanager/)

[4]: [AWS Pricing Calculator](https://calculator.aws/)

[5]: [Amazon ECS Pricing](https://aws.amazon.com/ecs/pricing/)

[6]: [Amazon RDS for MySQL Pricing](https://aws.amazon.com/rds/mysql/pricing/)

[7]: [Amazon VPC Pricing](https://aws.amazon.com/vpc/pricing/)
