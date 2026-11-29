---
title: "Thiết lập API Gateway"
date: 2024-01-01
weight: 4
chapter: false
pre: " <b> 5.5.4. </b> "
aliases:
  - "/5-workshop/5.5-operations/5.5.4-api-gateway/"
---

## Mục tiêu

Sau khi kiểm thử cục bộ handler Lambda ở mục 5.5.3, nhóm em cần một địa chỉ HTTPS để website RakiBookery gửi câu hỏi của user đến trợ lý sách cũng như thông báo trạng thái đơn hàng cho admin. API Gateway nhận yêu cầu từ website, chuyển phần thân JSON sang Lambda và trả kết quả về giao diện. Nhờ vậy, nhóm có thể kiểm tra đường gọi API riêng trước khi thử trên trình duyệt.

Hệ thống sử dụng hai **HTTP API** trên API Gateway:
- **API Gateway Chatbot:** nhận câu hỏi từ giao diện, chuyển sang Lambda chatbot AI (tích hợp Bedrock).
- **API Gateway SNS:** nhận yêu cầu gửi thông báo, chuyển sang Lambda xử lý SNS.
Việc tách thành hai API giúp kiểm soát độc lập CORS, giới hạn tần suất, logging và quyền truy cập cho từng chức năng.

## Luồng xử lý

### Luồng Chatbot AI

```text
Website RakiBookery → HTTP API (Chatbot) → Lambda Chatbot AI → Bedrock + Knowledge Base
Website RakiBookery ← Phản hồi HTTP từ API Gateway ← Kết quả từ Lambda
```

### Luồng thông báo SNS

```text
Website RakiBookery → HTTP API (SNS) → Lambda gửi SNS → Amazon SNS
Website RakiBookery ← Phản hồi HTTP từ API Gateway ← Kết quả từ Lambda
```

## Đầu vào kiểm thử và quyền truy cập

Chuẩn bị:
- Hàm Lambda chatbot AI đã tích hợp Bedrock.
- Hàm Lambda gửi thông báo SNS.
- Origin của website RakiBookery (thường là domain CloudFront).
- Câu hỏi mẫu và payload gửi thông báo mẫu.

CORS được cấu hình riêng cho từng API để chỉ cho phép origin của website. Với các route cần bảo vệ, có thể gắn authorizer. Ở giai đoạn kiểm thử, các route được mở nhưng vẫn đặt giới hạn tần suất (throttling) phù hợp.

## Bước 1. Tạo HTTP API và gắn Lambda

Trong Region Singapore (`ap-southeast-1`), mở **API Gateway → Create API → HTTP API**. 

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-014636.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-014734.png)

Chọn tích hợp **Lambda** và chọn đúng hàm phù phù hợp (ví dụ: Hàm trợ lý đã cấu hình ở [mục 5.5.3]({{< relref "/5-Workshop/5.5-Serverless/5.5.3-Bedrock-Demo/" >}})). Với tích hợp Lambda proxy, chọn định dạng payload **2.0**. Hàm xử lý lấy phương thức HTTP từ `requestContext.http.method` và phân tích JSON trong trường `body`. Kiểm tra chính sách gắn với tài nguyên (resource-based policy) của hàm có cấp cho API Gateway quyền `lambda:InvokeFunction` để gọi đúng hàm Lambda. [AWS về Lambda proxy integration](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-develop-integrations-lambda.html).

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015125.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015134.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015203.png)

## Bước 2. Khai báo route và stage
 
Dùng `POST /chat` làm route minh họa và gắn route với Lambda integration đã tạo. Trong **Stages**, kiểm tra stage đang nhận yêu cầu và trạng thái **Auto-deploy**. Nếu dùng stage `$default`, ghép `/chat` trực tiếp vào invoke URL. Nếu dùng stage có tên, lấy URL hiển thị trong Console rồi thêm đường dẫn route. Đối chiếu URL cuối với cấu hình gọi API của website. [AWS về stage của HTTP API](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-stages.html).


![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015233.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015638.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015644.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015922.png)

## Bước 3. Cấu hình CORS cho cả 2 API

Nếu website và API dùng hai origin khác nhau, đặt **Allow origins** là origin của website đang dùng, chẳng hạn địa chỉ HTTPS người dùng mở qua CloudFront. Cho phép phương thức `POST` và header `Content-Type` để trình duyệt gửi JSON. Nếu ứng dụng gửi token, cho phép thêm header `Authorization` và kiểm tra authorizer theo cơ chế đăng nhập của dự án. Khi bật CORS ở HTTP API, API Gateway xử lý preflight `OPTIONS` và trả header CORS theo cấu hình của API. [AWS về CORS cho HTTP API](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-cors.html).


Ở lượt thử đầu, dùng invoke URL trong **Stages** và đường dẫn route thực tế. Nếu bật access log cho stage, cấu hình log có request ID của API Gateway, route và mã trạng thái. Trường `request_id` trong body phản hồi lấy từ Lambda và dùng để tìm log của hàm. [AWS về access log của HTTP API](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-logging.html).

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-015203.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-025813.png)

## Bước 4. Cấu hình Throttling

Vì RakiBookery là đồ án demo với quy mô nhỏ (ECS Fargate 1 task, Lambda 128–256 MB), cần đặt giới hạn tần suất để tránh chi phí phát sinh bất ngờ và bảo vệ Lambda khỏi bị gọi quá mức trong quá trình kiểm thử.

API Gateway HTTP API hỗ trợ throttling ở hai cấp:
- **Stage-level:** giới hạn toàn bộ traffic vào stage.
- **Route-level:** giới hạn riêng cho từng route (ưu tiên hơn stage-level khi cùng tồn tại).

### 4.1. Cấu hình Throttling cho Stage

Mở **API Gateway → chọn API → Stages → $default → Edit**.

Thiết lập các giá trị sau:

| Thông số | Giá trị đề xuất | Giải thích |
| :--- | :--- | :--- |
| **Rate (req/s)** | `10` | Tối đa 10 request mỗi giây cho toàn bộ stage |
| **Burst** | `20` | Cho phép tối đa 20 request đồng thời tức thời |

Với quy mô demo, 10 req/s là đủ cho việc kiểm thử thủ công và demo. Burst 20 đủ hấp thụ spike nhỏ khi load trang hoặc test Postman liên tiếp.

![Throttling Stage](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-034931.png)

Nhấn **Save** để áp dụng. Khi vượt ngưỡng, API Gateway tự động trả `429 Too Many Requests` mà không gọi Lambda.

### 4.2. Kiểm tra Throttling hoạt động

Dùng Postman Runner hoặc vòng lặp curl để gửi nhiều request liên tiếp:

```bash
for i in $(seq 1 25); do
  curl -s -o /dev/null -w "%{http_code}\n" \
    -X POST <invoke-url>/chat \
    -H "Content-Type: application/json" \
    -d '{"prompt": "test"}' &
done
wait
```

Khi vượt burst limit, một phần request sẽ trả về `429`. Đây là hành vi đúng, xác nhận throttling đang hoạt động.

---

## Bước 5. Tích hợp API vào website

Website RakiBookery là ứng dụng PHP và đọc địa chỉ hai API từ biến môi trường `AI_API_URL` (chatbot) và `NOTIFY_API_URL` (thông báo SNS). Hai API được tích hợp theo hai cách khác nhau:

| API | Ai gọi | File liên quan | Cần CORS? |
| :--- | :--- | :--- | :--- |
| Chatbot AI | Trình duyệt gọi trực tiếp API Gateway (môi trường production) | `app/views/client/head.php`, `public/assets/client/js/chat-bubble.js` | Có (đã cấu hình ở Bước 3) |
| Thông báo SNS | Máy chủ PHP gọi API Gateway | `app/services/SnsService.php` | Không |

### 5.1. Khai báo biến môi trường

Sao chép Invoke URL của từng API (**API Gateway → chọn API → Stages**), ghép thêm đường dẫn route, rồi điền vào file `.env` ở thư mục gốc dự án:

```dotenv
# API Chatbot (API Gateway → Lambda → Bedrock)
AI_API_URL=https://<chatbot-api-id>.execute-api.ap-southeast-1.amazonaws.com/chat

# API thông báo (API Gateway → Lambda → SNS)
NOTIFY_API_URL=https://<sns-api-id>.execute-api.ap-southeast-1.amazonaws.com/notify
```

Nếu dùng stage có tên (ví dụ `dev`), URL sẽ có thêm tên stage, chẳng hạn `.../dev/chat`. Với stage `$default` thì không có.

`public/index.php` nạp file `.env` bằng `loadEnv()`. Hàm này chỉ gán biến chưa tồn tại, nên **biến môi trường hệ thống được ưu tiên hơn `.env`**. Vì vậy, khi chạy trên ECS Fargate, bạn khai báo `AI_API_URL` và `NOTIFY_API_URL` trong mục **Environment** của container trong Task Definition và không cần đóng gói file `.env` vào image.

> Không commit `.env` lên GitHub. Chỉ commit `.env.example`.

### 5.2. Tích hợp API Chatbot

**a) Trang web nhận địa chỉ API.** Trong `head.php`, PHP truyền địa chỉ sang JavaScript qua biến `window.RAKI_CHAT_API`:

```php
window.RAKI_CHAT_API = <?php echo json_encode(
    env('APP_ENV', 'production') === 'local'
        ? '/api/chat'
        : env('AI_API_URL', '')
); ?>;
```

Nhờ đoạn này, website có hai chế độ:
- **Production** (`APP_ENV` khác `local`): trình duyệt gọi thẳng `AI_API_URL`, nên CORS ở Bước 3 phải cho phép đúng origin của website (domain CloudFront).
- **Local** (`APP_ENV=local`): trình duyệt gọi `/api/chat` trên chính máy chủ PHP. Route proxy trong `routes/routes.php` nhận yêu cầu, rồi dùng cURL chuyển tiếp đến `AI_API_URL`. Cách này tránh lỗi CORS khi phát triển ở `localhost`.

**b) Widget chat gửi câu hỏi.** `chat-bubble.js` đọc `window.RAKI_CHAT_API` và gửi `POST` với body JSON:

```js
const payload = {
    prompt: message,
    history: conversationHistory.slice(-10) // tối đa 10 lượt gần nhất
};

const response = await fetch(API_ENDPOINT, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload)
});
```

Widget lấy nội dung trả lời từ trường `answer` của phản hồi (cũng chấp nhận `reply`, `message`, `text`), nên khớp với định dạng `{ "answer": "...", "request_id": "..." }` của Lambda chatbot ở Bước 5.1 cũ.

Một số lưu ý:
- Ngoài `prompt`, website còn gửi `history` để chatbot nhớ ngữ cảnh. Kiểm tra handler Lambda chatbot đọc hoặc bỏ qua được trường này mà không báo lỗi.
- Trong `chat-bubble.js`, hằng `API_ENDPOINT` có một URL dự phòng viết cứng (`.../dev/chat`). Khi `AI_API_URL` để trống, widget sẽ lặng lẽ gọi API cũ đó. Nên xóa URL dự phòng này để lỗi cấu hình hiện ra rõ ràng.
- Để chạy local, thêm `APP_ENV=local` vào `.env`. Biến này chưa có trong `.env.example`.

### 5.3. Tích hợp API thông báo SNS

Lớp `SnsService` (`app/services/SnsService.php`) đọc `NOTIFY_API_URL` và gửi `POST` JSON `{ "subject": "...", "message": "..." }` bằng cURL (timeout 5 giây). Đây đúng là payload mà Lambda gửi SNS xử lý ở mục 5.5.3. Nếu `NOTIFY_API_URL` trống, lớp này bỏ qua việc gửi để không làm lỗi ứng dụng. Nếu gọi lỗi, nó chỉ ghi `error_log`.

Website gọi `SnsService` ở ba chỗ:

| Sự kiện | File | Lời gọi |
| :--- | :--- | :--- |
| Thanh toán PayPal thành công | `PayPalController.php` | `notifyNewOrder($orderId, $total, 'PayPal')` |
| Đặt hàng COD | `OrderController.php` | `notifyNewOrder($orderId, $total, 'COD')` |
| Admin đổi trạng thái đơn | `OrderController.php` | `notifyStatusChanged($orderId, $status)` |

Ví dụ trong `OrderController`:

```php
// Gửi thông báo SNS cho admin
$this->snsService->notifyNewOrder($orderId, $totalAmount, 'COD');
```

Lưu ý: `SnsService` coi mọi mã khác `200` là thất bại và ghi log. Vì vậy Lambda gửi SNS cần trả về HTTP `200` khi gửi thành công, đúng như đã kiểm thử bằng Postman ở Bước 6.2.

### 5.4. Triển khai lại và rà soát cấu hình

Build lại image và triển khai bản mới (với ECS: cập nhật Task Definition rồi chọn **Force new deployment**) để ứng dụng nhận biến môi trường mới.

Trước khi sang bước kiểm tra, rà lại các điểm sau:
- **Allow origins** (Bước 3) khớp chính xác với địa chỉ website, gồm giao thức, domain và không có dấu `/` ở cuối.
- `AI_API_URL` và `NOTIFY_API_URL` đúng route (`/chat`, `/notify`) và đúng tên stage.
- Xem **View Source** của trang để kiểm tra `window.RAKI_CHAT_API` in ra đúng địa chỉ API.

---

## Bước 6. Kiểm tra từ API đến trình duyệt

### 6.1. Kiểm tra API Chatbot

Gửi POST đến route `/chat` với body:

```json
{
  "prompt": "Thông tin nhà sách."
}
```

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-020024.png)

- **Câu hỏi hợp lệ.** Kiểm tra mã HTTP và nội dung JSON. Khi tra được thông tin và sinh phản hồi thành công, handler dự kiến trả `200`, có trường `answer` và `request_id`. Với câu hỏi này, nhóm đối chiếu câu trả lời với tài liệu trong Knowledge Base.

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-020034.png)

- **Kiểm tra bằng Postman.** Mở Postman, tạo request `POST` đến Invoke URL của API Gateway (kèm đường dẫn route, ví dụ `/chat`). Thiết lập header `Content-Type: application/json` và body JSON chứa câu hỏi mẫu. Gửi request, đối chiếu mã HTTP, nội dung phản hồi JSON và trường `request_id`. Dùng `request_id` để tra cứu log của hàm Lambda theo [mục 6.6.5]({{< relref "/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/" >}}).

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-postman-023430.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-postman-023441.png)

- **Kiểm tra trên website.** Mở công cụ **Network** của trình duyệt và gửi câu hỏi từ giao diện. Đối chiếu URL, phương thức, mã HTTP và nội dung hiển thị. Dùng `request_id` trong phản hồi để đối chiếu với log Lambda theo [mục 5.6.5]({{< relref "/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/" >}}).

Sau khi kiểm tra bằng công cụ gọi API, gửi cùng câu hỏi từ trình duyệt. Đối chiếu nội dung JSON với câu trả lời hiển thị trên giao diện để kiểm tra luồng từ website đến Lambda.

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/chatbot-api-web-030419.png)

### 6.2. Kiểm tra API SNS
1. Mở **Postman,** tạo request mới với phương thức POST.
2. Dán **Invoke URL** của API Gateway dành cho SNS + đường dẫn route (ví dụ: `https://612gc3jaoe.execute-api.ap-southeast-1.amazonaws.com/notify`).
3. Trong tab **Headers**, thêm:
Key: Content-Type
Value: application/json

Trong tab Body → chọn raw → JSON, nhập payload mẫu (tùy theo handler của nhóm), ví dụ:
```js
{
  "message": "Đơn hàng mới vừa được tạo",
  "subject": "Thông báo RakiBookery"
}
```

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/sns-api-postman-032438.png)

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/sns-api-postman-032442.png)

Kết quả:

![Chatbot API](../../../../images/5-Workshop/5.5-Serverless/5.5.4-API-Gateway/sns-api-postman-032514.png)

## Kết luận

Hệ thống sử dụng hai HTTP API riêng biệt trên API Gateway:
- Một API phục vụ chatbot AI (tích hợp Bedrock).
- Một API phục vụ chức năng gửi thông báo qua SNS.

Mỗi API được cấu hình độc lập về route, CORS, stage, throttling và logging, giúp website RakiBookery gọi được cả hai dịch vụ serverless một cách rõ ràng, dễ bảo trì và dễ kiểm thử. Việc tách API cũng thuận tiện hơn khi cần mở rộng hoặc áp dụng chính sách bảo mật khác nhau cho từng chức năng.