---
title: "Blog 3"
date: 2026-10-30
weight: 3
chapter: false
pre: " <b> 3.3. </b> "
---

# Boto3 và DynamoDB: Khi câu lệnh Scan "tưởng chừng đơn giản" trở thành cái bẫy kiến trúc

## Mở đầu: Câu chuyện từ một tác vụ "chỉ mất 10 phút"

Khi làm việc với các dịch vụ dữ liệu trên AWS bằng Python, **Boto3** và **Amazon DynamoDB** gần như là cặp bài trùng quen thuộc nhất đối với mọi kỹ sư đám mây. Kịch bản khởi đầu thường rất nhẹ nhàng:

> *"Tôi có một bảng DynamoDB lưu trữ danh mục sản phẩm. Yêu cầu đặt ra rất đơn giản: viết một script Python ngắn để trích xuất dữ liệu, lọc các sản phẩm theo điều kiện và xuất ra báo cáo định dạng JSON hoặc CSV."*

Bước đầu mình sẽ gọi `scan()` với bộ lọc, rồi ghi kết quả ra tệp bằng `json.dump()`. Có hai chỗ dễ lỗi. Một trang quét có thể rỗng dù các trang sau vẫn còn dữ liệu. Khi ghi JSON, `json.dump()` có thể báo `TypeError: Object of type Decimal is not JSON serializable`. Bài viết giải thích hai trường hợp này và cách kiểm tra dung lượng đọc của script.

---

## Bối cảnh và cách DynamoDB xử lý yêu cầu

Sơ đồ mô tả đường đi từ ứng dụng Python đến DynamoDB và từ kết quả trả về đến tệp xuất. Với mỗi yêu cầu `Scan`, DynamoDB đọc một trang dữ liệu trước, sau đó áp dụng `FilterExpression` rồi mới trả các item khớp điều kiện. [Tài liệu AWS về DynamoDB Scan](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Scan.html)

![Sơ đồ trích xuất dữ liệu từ DynamoDB](/fcj-workshop-nhat/images/aws_blog3.png)

---

## Bóc tách 1: Giới hạn 1 MB và trang kết quả rỗng

### Một trang quét có thể trả về rỗng

Mỗi yêu cầu `Scan` đọc tối đa 1 MB hoặc tới số item đặt trong `Limit`, tùy ngưỡng nào đến trước. Sau khi đọc xong, DynamoDB mới áp dụng bộ lọc. `ScannedCount` là số item đã đọc trên trang đó. `Count` là số item còn lại sau khi lọc. [Tài liệu AWS về Scan API](https://docs.aws.amazon.com/amazondynamodb/latest/APIReference/API_Scan.html)

Giả sử bảng có khoảng 20.000 sản phẩm trong 10 MB. Điều kiện lọc tìm laptop giá trên 3.000 USD. Nếu trang đầu không có sản phẩm khớp, phản hồi có thể chứa `Items: []`, `Count: 0` và một `LastEvaluatedKey`. Các trang sau vẫn có thể chứa sản phẩm phù hợp.

### Dùng khóa để đọc trang tiếp theo

Lấy `LastEvaluatedKey` trong phản hồi và truyền vào `ExclusiveStartKey` của yêu cầu kế tiếp. Tiếp tục khi khóa còn giá trị. Khóa này cho biết vị trí cần đọc tiếp. Trang kế tiếp vẫn có thể không có item khớp bộ lọc.

Ví dụ dưới đây nhận đối tượng `Table` của Boto3 DynamoDB. Nếu cần, truyền bộ lọc trong `scan_options`. Hàm trả về từng item và vẫn đọc trang tiếp theo khi một trang không có kết quả.

```python
def scan_items(table, **scan_options):
    while True:
        page = table.scan(**scan_options)
        yield from page.get("Items", [])

        last_key = page.get("LastEvaluatedKey")
        if not last_key:
            return

        scan_options["ExclusiveStartKey"] = last_key
```

---

## Bóc tách 2: Decimal và cách ghi JSON

Kiểu `Number` trong DynamoDB hỗ trợ tối đa 38 chữ số có nghĩa. Khi dùng resource của Boto3 DynamoDB, số được trả về dưới dạng `decimal.Decimal` của Python. Low-level client trả thuộc tính có kiểu, chẳng hạn `{"N": "3000.50"}`. Bộ mã hóa `json` mặc định của Python báo `TypeError` khi gặp `Decimal` nếu chương trình chưa cung cấp hàm xử lý. [Cách Boto3 đọc dữ liệu số](https://boto3.amazonaws.com/v1/documentation/api/latest/_modules/boto3/dynamodb/types.html) · [Tài liệu Python về JSON](https://docs.python.org/3/library/json.html)

### Chọn định dạng theo cách bên nhận đọc tệp

- Nếu bên nhận cần giữ chính xác giá trị thập phân, xuất dưới dạng chuỗi và ghi rõ kiểu dữ liệu của trường. Cách này phù hợp với trường như giá sản phẩm.
- Nếu bên nhận yêu cầu số JSON, dùng thư viện ghi JSON hỗ trợ `Decimal` và kiểm tra cách bên nhận đọc giá trị. Nếu bên nhận đọc vào `float`, giá trị vẫn có thể bị làm tròn.
- Chỉ chuyển sang `float` khi nghiệp vụ chấp nhận giá trị xấp xỉ. Với trường được định nghĩa là số nguyên, có thể chuyển giá trị `Decimal` nguyên sang `int`.

```python
import json
from decimal import Decimal


def encode_decimal(value):
    if isinstance(value, Decimal):
        return str(value)
    raise TypeError(f"Cannot encode {type(value).__name__} as JSON")


sample = {"price": Decimal("3000.50")}
print(json.dumps(sample, default=encode_decimal))
# {"price": "3000.50"}
```

---

## Bóc tách 3: Chi phí của Scan và FilterExpression

### Dung lượng đọc tính theo dữ liệu DynamoDB đã đọc

Nếu toàn bộ lượt quét đọc 10 GB và bộ lọc chỉ giữ lại 50 MB kết quả, dung lượng đọc được tính theo các item DynamoDB đã đọc ở tất cả các trang. `FilterExpression` không làm giảm dung lượng đọc của lượt quét này. Kiểu nhất quán cũng ảnh hưởng đến mức tiêu thụ. Với cùng lượng dữ liệu, lượt đọc eventually consistent tiêu tốn một nửa dung lượng so với strongly consistent. [Tài liệu AWS về thao tác đọc](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/read-write-operations.html) · [Tài liệu AWS về DynamoDB Scan](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Scan.html)

Để biết script dùng bao nhiêu, truyền `ReturnConsumedCapacity="TOTAL"` rồi ghi nhận `ConsumedCapacity` sau mỗi phản hồi. Bảng Provisioned dùng read capacity units (RCU). Bảng On-Demand tính tiền theo read request units (RRU). Quét toàn bảng lặp lại có thể tăng chi phí và cạnh tranh thông lượng với luồng đọc chính. Giảm kích thước trang và giới hạn tốc độ để tránh tải tăng đột ngột. Khi quét toàn bảng, script vẫn cần đọc hết dữ liệu. [Khuyến nghị của AWS khi dùng Scan](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/bp-query-scan.html)

### Khi nào dùng Query hoặc Export to S3?

- Dùng `Query` khi biết partition key. Điều kiện trên sort key có thể thu hẹp tập item cần đọc. [Tài liệu AWS về điều kiện khóa của Query](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Query.KeyConditionExpressions.html)
- Nếu ứng dụng thường tra sản phẩm theo danh mục hoặc thuộc tính khác ngoài khóa chính, cân nhắc global secondary index (GSI) phù hợp với cách truy cập đó. Tính thêm phần lưu trữ và chi phí ghi cho index khi so sánh.
- Khi cần xuất dữ liệu lớn, DynamoDB Export to S3 yêu cầu bật point-in-time recovery (PITR). Tác vụ chạy bất đồng bộ và không tiêu thụ dung lượng đọc của bảng. Định dạng đầu ra là **DynamoDB JSON** hoặc **Amazon Ion**. Nếu cần Parquet, chuyển đổi ở bước sau. Tác vụ export và lưu trữ S3 vẫn tính phí. [Tài liệu AWS về DynamoDB Export to S3](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/S3DataExport.HowItWorks.html)

---

## Đúc kết và bài học

| Nội dung | Điều cần kiểm tra | Cách xử lý |
| --- | --- | --- |
| Phân trang | Một trang có thể không có item khớp nhưng vẫn trả về khóa | Truyền khóa vào yêu cầu tiếp theo đến khi khóa rỗng hoặc vắng mặt |
| Kiểu dữ liệu số | Boto3 resource trả về `Decimal` | Chọn định dạng xuất theo độ chính xác bên nhận cần |
| Đọc có bộ lọc | DynamoDB đọc trang trước khi áp dụng bộ lọc | Xem `ConsumedCapacity` và dùng `Query` khi cách truy cập phù hợp |
| Xuất dữ liệu lớn | Export to S3 yêu cầu bật PITR | Chọn DynamoDB JSON hoặc Amazon Ion rồi chuyển đổi nếu cần |

Mình sẽ kiểm tra vòng lặp phân trang trước, rồi đối chiếu định dạng số và dung lượng đọc. Ba bước này giúp mình biết dữ liệu xuất đã đủ chưa và tác vụ tạo tải bao nhiêu cho bảng.

## Minh chứng

[Xem bài đăng Blog 3 trên Facebook](https://www.facebook.com/photo/?fbid=1389152239965840)
