---
title: "Blog 1"
date: 2026-09-17
weight: 1
chapter: false
pre: " <b> 3.1. </b> "
---

# Tôi thử “phá” một kiến trúc AWS bằng cách bỏ từng service ra

## Mở đầu

Khi mới học AWS, mình thường nhớ từng service theo kiểu:

- EC2 để chạy ứng dụng
- RDS để quản lý cơ sở dữ liệu
- ALB để cân bằng tải
- CloudWatch để giám sát

Nhưng càng học nhiều, mình càng thấy chỉ nhớ định nghĩa service là chưa đủ.

Câu hỏi mình bắt đầu đặt ra là:

> **Nếu tất cả các service này cùng nằm trong một hệ thống, tại sao từng service lại cần xuất hiện?**

Và mình thử một cách học khác:

> **Nếu bỏ từng service ra khỏi architecture thì chuyện gì xảy ra?**

## Kiến trúc và bối cảnh

Route 53 phân giải tên miền về CloudFront, nơi Web ACL của AWS WAF kiểm tra yêu cầu. CloudFront dùng ALB công khai làm origin. ALB chuyển yêu cầu đến các EC2 instance trong Auto Scaling group. Ứng dụng trên EC2 kết nối với RDS Multi-AZ.

Bên cạnh đó là **IAM, CloudWatch, Internet Gateway và NAT Gateway** để xử lý access, monitoring và network

![Sơ đồ kiến trúc AWS](/fcj-workshop-nhat/images/archnew.png)

Mình dùng sơ đồ này để học cách các dịch vụ phối hợp trong một hệ thống web. Mỗi tình huống giả định mình bỏ một thành phần và giữ nguyên cấu hình còn lại, trừ khi có nêu phương án thay thế.

Bây giờ, hãy bắt đầu tháo dỡ từng lớp.

## Thử nghiệm 1: Nếu bỏ Internet Gateway?

Trước khi nói về CloudFront hay ALB, cần hiểu Internet Gateway (IGW) — vì đây là thứ nhiều người hay bỏ qua nhất trong kiến trúc.

### IGW làm gì?

Internet Gateway kết nối VPC với internet. Subnet là public khi route table có route đến IGW. Tài nguyên muốn kết nối internet trực tiếp qua IPv4 còn cần địa chỉ IPv4 công khai và các rule mạng cho phép lưu lượng. Trong sơ đồ, CloudFront dùng ALB công khai làm origin. [Tài liệu AWS về Internet Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html)

```text
Người dùng → CloudFront (gắn Web ACL) → ALB công khai → EC2 trong private subnet
```

### Nếu bỏ IGW thì sao?

Nếu public subnet mất route tới IGW, các yêu cầu cần đi từ CloudFront tới ALB công khai có thể thất bại. Public NAT Gateway trong sơ đồ cũng mất đường ra internet. Các kết nối nội bộ VPC vẫn có thể hoạt động.

### Kết luận

IGW cần cho đường internet công khai trong sơ đồ này. Khi kiểm tra sự cố, mình sẽ xem cả route table lẫn rule mạng.

---

## Thử nghiệm 2: Nếu bỏ NAT Gateway?

### NAT Gateway làm gì và tại sao nằm trong Public Subnet?

EC2 instances trong Private Subnet không có public IP. Đây là thiết kế đúng về bảo mật — EC2 không cần expose ra internet trực tiếp. Nhưng EC2 vẫn cần **đi ra** internet để:

- Cập nhật OS packages (yum update, apt-get)
- Gọi external APIs (payment gateway, third-party services)
- Pull Docker images từ Docker Hub
- Kết nối AWS services qua public endpoint

Sơ đồ dùng public NAT Gateway theo AZ, đặt trong public subnet và có Elastic IP. Route table của private subnet chuyển lưu lượng IPv4 ra internet đến NAT Gateway. NAT Gateway gửi lưu lượng qua IGW, nơi Elastic IP được dùng cho kết nối ra internet. [Tài liệu AWS về NAT Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-scenarios.html)

**Tại sao public NAT Gateway trong sơ đồ nằm ở public subnet?** Subnet này có route IPv4 mặc định đến IGW. Private subnet có route mặc định trỏ về NAT Gateway.

### Nếu bỏ NAT Gateway thì sao?

EC2 trong private subnet mất đường ra internet qua NAT Gateway. Nếu không có đường thay thế, các tác vụ sau có thể bị gián đoạn:

- Không update được OS → security vulnerabilities tích lũy theo thời gian
- Không gọi được external API → nhiều tính năng app bị broken
- Không pull được Docker image mới → deployment bị chặn
- Không kết nối được một số AWS services (những service không có VPC Endpoint)

Hệ thống vẫn phục vụ được user request vào — ALB nhận traffic, forward cho EC2, EC2 xử lý và trả về. Các tính năng gọi dịch vụ bên ngoài có thể báo lỗi hoặc chờ đến khi hết thời gian kết nối.

### "Thì để EC2 trong Public Subnet cho xong"

Nếu cấp public IP cho EC2 và mở cổng ứng dụng ra internet, máy có thể nhận yêu cầu trực tiếp. Giữ EC2 trong private subnet và chỉ cho phép cổng ứng dụng từ security group của ALB giúp giới hạn đường truy cập.

### Đường đi của lưu lượng

Yêu cầu từ người dùng đi qua ALB. EC2 dùng NAT Gateway cho lưu lượng do nó khởi tạo ra internet. Để tăng khả năng chịu lỗi khi dùng NAT Gateway theo AZ, có thể đặt một NAT Gateway trong từng AZ và định tuyến private subnet qua NAT Gateway cùng AZ.

### Kết luận

Mình sẽ kiểm tra riêng đường vào qua ALB và đường gọi dịch vụ bên ngoài trước khi kết luận ứng dụng còn hoạt động đến đâu.

---

## Thử nghiệm 3: Nếu bỏ CloudFront?

### CloudFront làm gì trong kiến trúc này?

CloudFront nhận HTTPS tại edge và lưu cache tệp tĩnh theo cache policy. Khi đã có bản phù hợp trong cache, CloudFront có thể trả ảnh, CSS hoặc JavaScript mà không gọi ALB. Web ACL gắn vào distribution kiểm tra yêu cầu đi qua điểm này.

Để hạn chế truy cập thẳng vào ALB công khai, AWS hướng dẫn dùng managed prefix list cho lưu lượng từ CloudFront kết hợp với custom origin header được kiểm tra ở ALB listener. Prefix list dùng chung cho lưu lượng đến origin từ các distribution CloudFront. [Tài liệu AWS về giới hạn truy cập ALB origin](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/restrict-access-to-load-balancer.html)

### Nếu bỏ CloudFront thì sao?

Để website tiếp tục phục vụ, nhóm cần điểm vào thay thế, chẳng hạn ALB có listener và chứng chỉ phù hợp cùng bản ghi DNS trỏ đến ALB. Tệp tĩnh mất cache tại edge của CloudFront. Nếu vẫn dùng AWS WAF ở điểm vào, nhóm có thể gắn Web ACL phạm vi Regional vào ALB. [Tài liệu AWS về phạm vi Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html)

### Kết luận

Khi chuyển sang ALB trực tiếp, mình cần kiểm tra lại DNS, TLS, nơi áp dụng rule WAF và cách phục vụ tệp tĩnh.

---

## Thử nghiệm 4: Nếu bỏ AWS WAF?

### WAF làm gì và tại sao gắn vào CloudFront?

Trong sơ đồ, Web ACL được gắn vào CloudFront distribution. Tùy các rule đã bật, AWS WAF có thể kiểm tra mẫu SQL injection, XSS, địa chỉ IP trong danh sách và lưu lượng vượt ngưỡng của rate-based rule. [Tài liệu AWS về liên kết Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html)

### Nếu bỏ WAF thì sao?

Website vẫn có thể chạy, nhưng các yêu cầu không còn qua bộ rule WAF tại CloudFront. Ứng dụng vẫn cần xác thực, phân quyền và kiểm tra dữ liệu đầu vào.

### Kết luận

Khi vẽ sơ đồ, mình đặt Web ACL cạnh CloudFront và dùng đường liên kết để chỉ rõ tài nguyên được bảo vệ.

---

## Thử nghiệm 5: Nếu bỏ ALB?

### ALB làm gì trong kiến trúc này?

ALB nhận yêu cầu từ CloudFront và phân phối cho các EC2 instance đã đăng ký với target group. EC2 trong private subnet có thể dùng security group chỉ cho phép cổng ứng dụng từ security group của ALB.

- Khi target group còn target healthy, ALB thường định tuyến đến các target đó. Nếu tất cả target đã đăng ký trong các AZ đang bật đều unhealthy, ALB có thể fail open và tiếp tục định tuyến đến chúng. [Tài liệu AWS về ALB health check](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/target-group-health-checks.html)
- ALB có thể kết thúc kết nối TLS, sau đó chuyển tiếp bằng HTTP hoặc HTTPS tùy cấu hình.
- Khi bỏ target khỏi target group, deregistration delay cho phép các yêu cầu đang xử lý có thời gian hoàn tất.

### Nếu bỏ ALB thì sao?

CloudFront cần origin khác. Ví dụ, dùng một EC2 làm origin sẽ mất khả năng phân phối yêu cầu qua nhiều EC2 của ALB. Nếu đưa nhiều EC2 ra làm điểm vào, nhóm phải thiết kế lại DNS, health check và quy tắc truy cập.

### Kết luận

Bỏ ALB chuyển trách nhiệm phân phối lưu lượng và kiểm tra target sang thiết kế thay thế.

---

## Thử nghiệm 6: Nếu bỏ Auto Scaling?

### Auto Scaling Group làm gì?

Auto Scaling Group (ASG) duy trì số EC2 theo cấu hình. ASG có thể tăng hoặc giảm số instance theo policy, phân bổ instance qua các AZ và thay instance không đạt health check. Để ASG thay EC2 theo trạng thái target của ALB, cần bật Elastic Load Balancing health checks cho group. [Tài liệu AWS về health check của Auto Scaling](https://docs.aws.amazon.com/autoscaling/ec2/userguide/health-checks-overview.html)

### Nếu bỏ Auto Scaling thì sao?

Ứng dụng vẫn có thể chạy trên một số EC2 cố định. Nếu tải tăng đột ngột, nhóm phải dựa vào dung lượng đã chuẩn bị hoặc bổ sung EC2 thủ công. Khi một instance hỏng, ALB có thể chuyển lưu lượng nếu còn target healthy, còn nhóm phải thay instance.

### Kịch bản Black Friday

Ví dụ, cửa hàng bình thường chạy hai EC2 và có lượng truy cập tăng trong giờ khuyến mãi. ASG có thể bổ sung instance theo policy, trong giới hạn đã cấu hình. Thời gian ứng dụng sẵn sàng còn phụ thuộc vào lúc khởi động và health check.

### Kết luận

Khi bỏ ASG, nhóm cần có cách thay instance lỗi và tăng dung lượng ứng dụng theo nhu cầu.

---

## Thử nghiệm 7: Nếu bỏ RDS và cài database trực tiếp trên EC2?

### RDS Multi-AZ trong sơ đồ

Với cấu hình Multi-AZ DB instance, Amazon RDS duy trì một primary và một standby ở hai AZ. Standby phục vụ failover. Thời gian khôi phục phụ thuộc vào workload và quá trình phục hồi, nên ứng dụng cần xử lý việc kết nối lại. [Tài liệu AWS về failover RDS Multi-AZ](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Concepts.MultiAZ.Failover.html)

### Nếu dùng cơ sở dữ liệu tự quản trên EC2

Nhóm sẽ phải tự thiết lập backup, thử khôi phục, cập nhật hệ điều hành và engine, rồi vận hành replication và failover nếu cần tính sẵn sàng cao. Nếu ứng dụng và database chạy chung một EC2, hai bên có thể tranh tài nguyên CPU, bộ nhớ hoặc lưu trữ.

### Kịch bản lỗi

Nếu EC2 chạy cả ứng dụng lẫn database bị hỏng, cả hai có thể gián đoạn. Với RDS, sự cố instance hoặc AZ có thể được xử lý bằng Multi-AZ failover. Nếu xóa nhầm dữ liệu, khả năng khôi phục phụ thuộc vào backup hoặc snapshot còn dùng được. [Tài liệu AWS về backup tự động của RDS](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_WorkingWithAutomatedBackups.html)

### Kết luận

Điểm đánh đổi khi tự quản là khối lượng vận hành database, gồm sao lưu, phục hồi và bảo trì.

---

## Thử nghiệm 8: Nếu bỏ CloudWatch?

### CloudWatch trong sơ đồ

CloudWatch thu thập metric, log và gửi cảnh báo. Nhóm có thể xem CPU của EC2, tỷ lệ lỗi của ALB và metric kết nối của RDS. Một số policy của EC2 Auto Scaling cũng dựa trên metric và alarm của CloudWatch.

### Nếu bỏ CloudWatch thì sao?

Website vẫn có thể chạy. Nhóm mất các cảnh báo đã cấu hình và có ít dữ liệu hơn để xác định lỗi bắt đầu từ đâu. Policy scaling theo metric bị mất tín hiệu khi metric tương ứng không còn. Nếu muốn xác định ai đã gọi AWS API hay thay đổi cấu hình, dùng AWS CloudTrail để kiểm tra sự kiện quản trị. [Tài liệu AWS về CloudTrail](https://docs.aws.amazon.com/awscloudtrail/latest/userguide/cloudtrail-user-guide.html)

### Về chi phí

Chi phí CloudWatch phụ thuộc vào loại và lượng metric, log, alarm và dashboard. [Bảng giá CloudWatch](https://aws.amazon.com/cloudwatch/pricing/)

### Kết luận

Mình sẽ giữ metric và cảnh báo phục vụ xử lý sự cố, rồi theo dõi dung lượng log và chi phí theo nhu cầu thực tế.

---

## Tổng kết nhanh - Architecture Thinking Framework

### Pattern chung

Sau khi đi qua từng service, mình nhận ra một pattern lặp lại: khi bỏ một service đi, vấn đề mà service đó giải quyết không biến mất — nó chỉ chuyển sang tay người khác, thường là Ops team, và thường là lúc 2 giờ sáng.

### Framework 3 câu hỏi

Khi đánh giá bất kỳ service nào trong kiến trúc:

**1. "Nếu service này fail, điều gì xảy ra?"** — Failure domain. 1 user? 50% users? Toàn bộ hệ thống? Bao lâu?

**2. "Nếu bỏ service này, ai phải làm việc đó thay?"** — Ownership. Ops team? Manual process? Không ai — và vấn đề trở nên vô hình?

**3. Điểm đánh đổi có chấp nhận được không?** So sánh tiền dịch vụ với công sức vận hành, thời gian khôi phục và ảnh hưởng đến người dùng.

### Bảng tổng kết

| Dịch vụ bỏ khỏi sơ đồ | Hệ thống còn chạy? | Tác động trực tiếp | Việc cần xử lý |
| --- | --- | --- | --- |
| Internet Gateway | Các yêu cầu cần origin công khai có thể lỗi | Mất đường tới ALB công khai và đường ra qua public NAT | Khôi phục route hoặc thiết kế lại kết nối origin |
| NAT Gateway | Có, với yêu cầu vào qua ALB | EC2 mất đường ra internet qua NAT | Kiểm tra kết nối API và VPC endpoint |
| CloudFront | Có, nếu cấu hình điểm vào thay thế | Mất cache tại edge và Web ACL ở distribution | Kiểm tra DNS, TLS, tệp tĩnh và nơi gắn WAF |
| AWS WAF | Có | Yêu cầu không còn qua Web ACL tại CloudFront | Kiểm tra các lớp bảo vệ ứng dụng |
| ALB | Cần cấu hình origin thay thế | Mất cân bằng tải và định tuyến theo health check | Thiết kế lại điểm vào và cách theo dõi target |
| Auto Scaling | Có, với dung lượng sẵn có | Mất cơ chế tăng giảm dung lượng và thay instance của ASG | Thay instance lỗi và điều chỉnh dung lượng |
| RDS thay bằng database trên EC2 | Có, sau khi chuyển dữ liệu | Nhóm tự quản backup, failover và cập nhật engine | Phân công người vận hành và kiểm thử khôi phục |
| CloudWatch | Có | Mất cảnh báo và dữ liệu chẩn đoán | Bổ sung cách theo dõi và giữ log |

### Lời kết

Kiến trúc không phải là việc dùng càng nhiều service càng tốt. Cũng không phải là cắt bỏ mọi thứ để tiết kiệm tiền.

Kiến trúc là việc **hiểu chính xác mỗi service đang bảo vệ bạn khỏi điều gì** — và đưa ra quyết định có ý thức về việc bạn có cần sự bảo vệ đó không, ở giai đoạn hiện tại của sản phẩm.

Một kỹ sư junior nhìn vào sơ đồ và hỏi: **"Service này làm gì?"**

Một kỹ sư senior nhìn vào sơ đồ và hỏi: **"Nếu thứ này biến mất lúc 2 giờ sáng, điều gì xảy ra — và ai bị đánh thức?"**

Câu trả lời cho câu hỏi thứ hai mới là thứ quyết định kiến trúc của bạn.

## Minh chứng

[Xem bài đăng Blog 1 trên Facebook](https://www.facebook.com/photo/?fbid=1349842040563527)
