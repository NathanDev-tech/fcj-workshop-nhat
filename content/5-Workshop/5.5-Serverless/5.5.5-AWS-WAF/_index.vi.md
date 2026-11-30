---
title: "Thiết lập AWS WAF"
date: 2024-01-01
weight: 5
chapter: false
pre: " <b> 5.5.5. </b> "
---

## Mục tiêu

Nhóm cấu hình AWS WAF cho website RakiBookery trên Amazon CloudFront. AWS WAF kiểm tra yêu cầu web tại CloudFront. Với yêu cầu được phép, CloudFront có thể trả tệp từ cache. Khi cần gọi origin, CloudFront gửi yêu cầu đến Application Load Balancer (ALB) cho trang PHP hoặc đến Amazon S3 cho tệp tĩnh. Xem cách thiết lập hai origin ở [mục 5.4.4]({{< relref "/5-Workshop/5.4-Deployment/5.4.4-Cloudfont-and-R53/" >}}).

## Chuẩn bị

Vào **CloudFront → Distributions** và tìm `rakibookery-prod-php-edge-cdn`. Đối chiếu ID `EL1LL96GOXSJG` và tên miền `d3nvhtmwuhmywh.cloudfront.net`. Web ACL dành cho CloudFront dùng phạm vi **CloudFront (Global)** tại N. Virginia (`us-east-1`). [Tài liệu AWS về phạm vi của Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html)

## Bước 1. Thiết lập Web ACL

1. Mở **AWS WAF & Shield → Protection packs (web ACLs) → Create protection pack (web ACL)**.
2. Ở **App category**, chọn **E-commerce & transaction platforms**. Tại **App focus**, chọn **Both API and web** theo cấu hình của nhóm. Lựa chọn này giúp AWS đề xuất rule. Web ACL này kiểm tra yêu cầu đi qua CloudFront distribution đã chọn.
3. Trong **Select resources to protect**, chọn **Add resources** rồi chọn CloudFront distribution `EL1LL96GOXSJG`.

![Màn hình thiết lập Web ACL và chọn CloudFront distribution của RakiBookery](../../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/01-create-web-acl.png)

## Bước 2. Thêm nhóm rule PHP

Trong **Choose initial protections**, chọn **You build it** để thêm nhóm rule dùng trong cấu hình của nhóm. Tại **Add rules**, chọn **AWS-managed rule group** rồi chọn `AWSManagedRulesPHPRuleSet` trong danh sách AWS Managed Rules. Console hiển thị tên `AWS-AWSManagedRulesPHPRuleSet` và mức **100 WCU**. Nhóm rule này kiểm tra các mẫu yêu cầu liên quan đến lỗ hổng PHP. Nếu Web ACL đã có, mở cột **Rules** của Web ACL đó để kiểm tra nhóm rule. [Tài liệu AWS về thêm rule khi tạo Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-creating.html) · [Tài liệu AWS về nhóm rule PHP](https://docs.aws.amazon.com/waf/latest/developerguide/aws-managed-rule-groups-use-case.html#aws-managed-rule-groups-use-case-php-app)

![Nhóm rule PHP do AWS quản lý trong RakiBookery-Prod-WAF](../../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/02a-php-managed-rule-group.png)

Trong cấu hình nhóm rule, chọn **All requests** tại **Inspection** và để trống ô **Override rule group**. Đối chiếu action của từng rule với cấu hình trên Console.

- **Count** cho `PHPUploadProgressSerializedObject_BODY` và `PHPFPMSmuggling_BODY`. AWS WAF đếm lượt khớp rồi tiếp tục kiểm tra yêu cầu.
- **Block** cho `PHP2Shell_BODY`, `PHP2Shell_BODY_Extended` và bốn rule `PHPHighRiskMethodsVariables` kiểm tra header, query string, body và URI path. AWS WAF chặn yêu cầu khi một trong các rule này khớp. [Tài liệu AWS về action của rule](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-rule-actions.html)

![Phạm vi kiểm tra và action của từng rule PHP trong AWS WAF](../../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/02b-php-rule-actions.png)

Trong **Name and describe**, nhập `RakiBookery-Prod-WAF`. Đặt **Default action** là **Allow**. AWS WAF dùng action mặc định nếu đã duyệt hết danh sách rule mà chưa gặp action dừng kiểm tra. Xem lại cấu hình rồi tạo Web ACL. Sau đó mở phần chi tiết và kiểm tra scope **CloudFront**, mức **100 WCU** và action mặc định **Allow**. [Tài liệu AWS về action mặc định của Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-default-action.html)

![Chi tiết Web ACL có phạm vi CloudFront, dung lượng 100 WCU và action mặc định Allow](../../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/02-web-acl-details.png)

## Bước 3. Kiểm tra tài nguyên đã liên kết

Tại dòng `RakiBookery-Prod-WAF`, chọn **Manage** trong cột **Resources**. Khung **Manage resources** cần hiển thị distribution `EL1LL96GOXSJG`. Nếu dùng Web ACL đã có và distribution chưa được gắn Web ACL nào, chọn **Add global resources**, chọn distribution rồi bấm **Add**. [Tài liệu AWS về liên kết Web ACL với tài nguyên](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating.html)

Nhóm giữ giới hạn kiểm tra nội dung thân yêu cầu của CloudFront ở mức mặc định **16 KB**. Với rule kiểm tra thân yêu cầu, CloudFront gửi tối đa **16 KB** đầu tiên của phần thân cho AWS WAF. [Tài liệu AWS về giới hạn kiểm tra thân yêu cầu](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-setting-body-inspection-limit.html)

![Distribution RakiBookery trong danh sách tài nguyên được bảo vệ với giới hạn mặc định 16 KB](../../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/03-linked-cloudfront-resource.png)

## Bước 4. Xác nhận cấu hình trên CloudFront

Mở distribution `EL1LL96GOXSJG` và chọn tab **Security**. Tại **Web Application Firewall (WAF)**, kiểm tra trạng thái **Enabled** và tên `RakiBookery-Prod-WAF (WAFv2)`. [Tài liệu AWS về sử dụng Web ACL với CloudFront](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/WAF-one-click.html)

![Tab Security trên CloudFront hiển thị RakiBookery-Prod-WAF đã bật](../../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/04-cloudfront-waf-enabled.png)

Có thể kiểm tra liên kết bằng CloudShell. Sau khi CloudFront triển khai xong, **Status** cần trả về `Deployed` và **WebACLId** cần chứa ARN của `RakiBookery-Prod-WAF`. [Tài liệu AWS CLI về get-distribution](https://docs.aws.amazon.com/cli/latest/reference/cloudfront/get-distribution.html)

~~~bash
aws cloudfront get-distribution \
  --id EL1LL96GOXSJG \
  --query 'Distribution.{Status:Status,WebACLId:DistributionConfig.WebACLId}' \
  --output json --no-cli-pager
~~~

Để kiểm tra yêu cầu thông thường, mở trang chủ, tìm một cuốn sách và thử đăng nhập. Nếu đã bật lấy mẫu, vào **Sampled requests** trong AWS WAF để xem action của các yêu cầu xuất hiện ở đó.

## Kết luận

Tab **Security** trên CloudFront hiển thị `RakiBookery-Prod-WAF` đã bật cho distribution phục vụ website. Kết quả này xác nhận Web ACL đã được liên kết. Có thể kiểm thử riêng để xác định yêu cầu nào được rule đếm hoặc chặn.
