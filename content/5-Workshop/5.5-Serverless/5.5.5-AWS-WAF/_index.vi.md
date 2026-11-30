---
title: "Thiết lập AWS WAF"
date: 2024-01-01
weight: 5
chapter: false
pre: " <b> 5.5.5. </b> "
---

## Mục tiêu

Nhóm kiểm tra cách gắn AWS WAF vào CloudFront của RakiBookery. Việc đầu tiên là xác định distribution đang phục vụ website. Nhóm dùng tên miền đang mở trên trình duyệt và trường `WebACLId` để đối chiếu.

## AWS WAF nằm ở đâu trong luồng yêu cầu?

Trình duyệt gửi yêu cầu đến CloudFront. Khi Web ACL được liên kết, AWS WAF kiểm tra yêu cầu ở bước này. CloudFront chuyển yêu cầu hợp lệ đến ALB cho trang PHP hoặc đến Amazon S3 cho tệp tĩnh theo cấu hình ở [mục 5.4.4]({{< relref "/5-Workshop/5.4-Deployment/5.4.4-Cloudfont-and-R53/" >}}).

Web ACL cho CloudFront dùng phạm vi `CLOUDFRONT` và được quản lý tại N. Virginia (`us-east-1`). Nếu gắn WAF trực tiếp với ALB ở Singapore, cần dùng Web ACL `REGIONAL` tại `ap-southeast-1`. Web ACL gắn với CloudFront chỉ kiểm tra lưu lượng đi qua distribution đã liên kết. [Tài liệu AWS về vị trí và phạm vi Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-associating-aws-resource.html).

## 1. Đối chiếu distribution và Web ACL

Ngày 24/11/2026, nhóm dùng CloudShell để kiểm tra hai distribution. Kết quả cho thấy `RakiBookery-Prod-WAF` là Web ACL phạm vi toàn cầu. Web ACL này liên kết với distribution đã tắt. Với distribution đang bật để phục vụ website, trường `WebACLId` trả về chuỗi rỗng trong lần kiểm tra đó.

| Distribution trong lần kiểm tra | Trạng thái bật | Web ACL |
| --- | --- | --- |
| Distribution CDN đã tắt | `false` | `RakiBookery-Prod-WAF` |
| Distribution phục vụ website | `true` | Trống |

Để kiểm tra lại, vào **CloudFront → Distributions**, đối chiếu tên miền website và sao chép ID của distribution tương ứng. Thay `DISTRIBUTION_ID` dưới đây bằng ID đó rồi chạy trong CloudShell. Lệnh chỉ đọc cấu hình. [Tài liệu AWS CLI về get-distribution](https://docs.aws.amazon.com/cli/latest/reference/cloudfront/get-distribution.html).

~~~bash
aws cloudfront get-distribution \
  --id "DISTRIBUTION_ID" \
  --query 'Distribution.{Domain:DomainName,Status:Status,Enabled:DistributionConfig.Enabled,WebACLId:DistributionConfig.WebACLId}' \
  --output json --no-cli-pager
~~~

## 2. Gắn Web ACL với distribution phục vụ website

1. Trong AWS WAF, mở **Resources & protection packs (web ACLs)** và kiểm tra `RakiBookery-Prod-WAF` trong phạm vi **Global (CloudFront)**. Xem danh sách rule, action và các distribution đang liên kết.
2. Nếu distribution của website chưa có Web ACL, mở **CloudFront → Distributions → chọn distribution → Security**. Tại **Web Application Firewall (WAF)**, chọn **Edit → Enable security protections → Use existing WAF configuration**.
3. Chọn `RakiBookery-Prod-WAF` và lưu cấu hình. Đợi CloudFront triển khai rồi chạy lại lệnh ở bước 1. Trường `WebACLId` cần trả về ARN của Web ACL đã chọn. [Tài liệu AWS về dùng Web ACL có sẵn với CloudFront](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/WAF-one-click.html).

Nếu cần tạo Web ACL khi dựng lại workshop, chọn **Add protection pack (web ACL)** trong AWS WAF và chọn **Amazon CloudFront distribution** làm loại tài nguyên. Kiểm tra tên, rule và default action trước khi lưu. [Tài liệu AWS về tạo Web ACL](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-creating.html).

## 3. Kiểm tra sau khi gắn

- Mở trang chủ, trang danh mục sách và một tệp tĩnh qua đúng tên miền CloudFront của website. Đối chiếu mã HTTP với kết quả trước khi thay đổi.
- Nếu đã bật lấy mẫu yêu cầu, mở **AWS WAF → Web ACL → Sampled requests**. Đối chiếu thời điểm và đường dẫn để xem WAF ghi nhận yêu cầu như thế nào.
- Khi thêm rule mới, thử bằng `Count` trước. Sau khi xem các yêu cầu khớp rule, nhóm mới quyết định có chuyển sang `Block` hay không. [Tài liệu AWS về kiểm thử rule và xem yêu cầu mẫu](https://docs.aws.amazon.com/waf/latest/developerguide/web-acl-testing.html).

## Kết luận

Lần kiểm tra ngày 24/11 xác nhận Web ACL đã có và cho biết nó đang gắn với distribution nào. Kết quả khi đó chưa xác nhận WAF đã được gắn với distribution phục vụ website. Nhóm có thể xác nhận liên kết bằng `WebACLId` và kiểm tra yêu cầu qua đúng domain CloudFront.
