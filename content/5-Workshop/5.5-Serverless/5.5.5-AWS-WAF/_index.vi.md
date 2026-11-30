---
title: "Thiết lập AWS WAF"
date: 2024-01-01
weight: 5
chapter: false
pre: " <b> 5.5.5. </b> "
---

## Mục tiêu

Nhóm cấu hình AWS WAF cho website RakiBookery trên Amazon CloudFront. AWS WAF kiểm tra yêu cầu web tại CloudFront. CloudFront chuyển yêu cầu được phép đến Application Load Balancer (ALB) để phục vụ trang PHP hoặc đến Amazon S3 để lấy tệp tĩnh. Hai origin này đã được cấu hình ở [mục 5.4.4]({{< relref "/5-Workshop/5.4-Deployment/5.4.4-Cloudfont-and-R53/" >}}).

## Chuẩn bị

Vào **CloudFront → Distributions** và tìm `rakibookery-prod-php-edge-cdn`. Đối chiếu ID `EL1LL96GOXSJG` và tên miền `d3nvhtmwuhmywh.cloudfront.net`. Web ACL dành cho CloudFront dùng phạm vi **CloudFront (Global)** tại N. Virginia (`us-east-1`). [Tài liệu AWS về phạm vi của Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html)

## Bước 1. Thiết lập Web ACL

1. Mở **AWS WAF & Shield → Protection packs (web ACLs) → Create protection pack (web ACL)**.
2. Ở **App category**, chọn **E-commerce & transaction platforms**. Tại **App focus**, chọn **Both API and web** theo cấu hình của nhóm.
3. Trong **Select resources to protect**, chọn **Add resources** rồi chọn CloudFront distribution `EL1LL96GOXSJG`.
4. Mở **Choose initial protections** và kiểm tra các rule trước khi tiếp tục. Trong **Name and describe**, nhập tên `RakiBookery-Prod-WAF`. [Tài liệu AWS về thiết lập Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-creating.html)

![Màn hình thiết lập Web ACL và chọn CloudFront distribution của RakiBookery](../../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/01-create-web-acl.png)

## Bước 2. Đặt action mặc định và kiểm tra rule

Trong phần thiết lập, đặt **Default action** là **Allow**. AWS WAF dùng action này khi chưa có rule nào quyết định cho phép hoặc chặn yêu cầu. Kiểm tra lại các thiết lập rồi tạo protection pack.

Mở `RakiBookery-Prod-WAF` trong danh sách để kiểm tra **Scope**, **Capacity** và **Default action**. Cấu hình của nhóm hiển thị lần lượt **CloudFront**, **100 WCU** và **Allow**. Cột **Rules** hiển thị một mục. Mở mục đó để xem tên rule và action trước khi dùng lại cấu hình. Khi thêm rule mới, thử với **Count** trước rồi xem các yêu cầu khớp rule trước khi dùng **Block**. [Tài liệu AWS về kiểm thử rule WAF](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-testing.html)

![Chi tiết Web ACL có phạm vi CloudFront, dung lượng 100 WCU và action mặc định Allow](../../../../images/5-Workshop/5.5-Serverless/5.5.5-AWS-WAF/02-web-acl-details.png)

## Bước 3. Kiểm tra tài nguyên đã liên kết

Tại dòng `RakiBookery-Prod-WAF`, chọn **Manage** trong cột **Resources**. Khung **Manage resources** cần hiển thị distribution `EL1LL96GOXSJG`. Nếu dùng Web ACL đã có và distribution chưa được gắn Web ACL nào, chọn **Add global resources**, chọn distribution rồi bấm **Add**. [Tài liệu AWS về liên kết Web ACL với tài nguyên](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating.html)

Nhóm giữ giới hạn kiểm tra nội dung thân yêu cầu của CloudFront ở mức mặc định **16 KB**. Thiết lập này xác định lượng dữ liệu trong thân yêu cầu mà các rule có thể kiểm tra.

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
