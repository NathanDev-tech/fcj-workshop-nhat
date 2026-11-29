---
title : "CloudWatch Logs & Log Insights"
date : 2024-01-01
weight : 5
chapter : false
pre : " <b> 5.6.5 </b> "
---

Sau khi hoàn thành phần này, hệ thống sẽ đáp ứng các yêu cầu sau:

- Thiết lập thời gian lưu trữ Log là **30 ngày**
- Tạo Log Group cho **Application Logs**
- Khởi tạo Log Group phục vụ lưu trữ và quản lý nhật ký hệ thống
- Thực hiện truy vấn Log bằng **CloudWatch Logs Insights**
- Kích hoạt **VPC Flow Logs** để giám sát lưu lượng mạng trong VPC
- Kiểm tra khả năng thu thập và phân tích Log

### 5.5.5.1. Các bước thực hiện

#### Bước 1. Thiết lập thời gian lưu trữ Log (Retention Policy)

CloudWatch mặc định lưu trữ Log vô thời hạn. Để tối ưu chi phí lưu trữ, cấu hình thời gian lưu Log là **30 ngày**.

1. Đăng nhập **AWS Management Console**.
2. Truy cập dịch vụ **CloudWatch**.
3. Chọn **Log groups**.

![Hình 78.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image078.png)

4. Chọn Log Group cần cấu hình.
5. Chọn **Actions → Edit retention setting**.

![Hình 79.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image079.png)

6. Trong mục **Retention setting**, chọn **30 Days**.
7. Nhấn **Save** để lưu cấu hình.

![Hình 80.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image080.png)

> **Lưu ý:** Thực hiện tương tự cho tất cả Log Group của hệ thống để đảm bảo chính sách lưu trữ được áp dụng thống nhất.

---

#### Bước 2. Tạo Log Group

Log Group được sử dụng để lưu trữ và quản lý Log của các dịch vụ AWS như ECS, Lambda hoặc VPC Flow Logs.

1. Trong **CloudWatch**, chọn **Log groups**.
2. Nhấn **Create log group**.


3. Nhập tên Log Group, ví dụ:

```
/ecs/rakibookery-prod
```
<!-- 
hoặc

```
/ecs/raki-task-fe
``` -->

4. Giữ nguyên các thiết lập mặc định.

![Hình 81.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image081.png)


5. Nhấn **Create** để hoàn tất.

6. Sau khi tạo thành công, Log Group sẽ xuất hiện trong danh sách.

![Hình 78.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image078.png)

---

#### Bước 3. Cấu hình ECS ghi Log vào CloudWatch

Để các container của ECS ghi Log trực tiếp lên CloudWatch, cần cấu hình tính năng **Log collection** trong Task Definition (`rakibookery-prod-app`).

1. Truy cập **Amazon ECS**.
2. Chọn **Task definitions** và mở Task Definition `rakibookery-prod-app`.
3. Chọn **Create new revision** (không chọn *with JSON*).
4. Trong cấu hình container, cuộn xuống mục **Logging - optional**, tích chọn **Use log collection** và thiết lập các thông số:
   - **Destination:** `Amazon CloudWatch`
   - **awslogs-group:** `/ecs/rakibookery-prod`
   - **awslogs-region:** `ap-southeast-1`
   - **awslogs-stream-prefix:** `app`

![Hình 82.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image082.png)


5. Lưu Task Definition mới.
6. Cập nhật ECS Service sử dụng Revision vừa tạo.
7. Sau khi Deployment hoàn tất, Log sẽ tự động được ghi vào CloudWatch.

---

#### Bước 4. Truy vấn Log bằng CloudWatch Log Analytics

AWS CloudWatch hiện đã cập nhật giao diện mới — **Log Analytics** — thay thế cho **Logs Insights** trước đây. Log Analytics gộp ba tính năng vào một nơi: truy vấn log (Logs Insights), xem log theo thời gian thực (Live Tail), và phân tích top contributor (Contributor Insights).

1. Truy cập **CloudWatch Console**.
2. Trong thanh điều hướng bên trái, chọn **Logs → Log Analytics**.
3. Ở mục **Log groups**, chọn Log Group cần phân tích (ví dụ: `/ecs/rakibookery-prod`).
4. Trong tab **Query**, nhập câu truy vấn hoặc chọn truy vấn đã lưu từ **Saved queries**.
5. Chọn khoảng thời gian cần phân tích ở góc trên bên phải.
6. Nhấn **Run query** để thực thi.

Một số truy vấn thường dùng:
- Tìm các bản ghi chứa Exception.
- Thống kê số lượng Error theo thời gian.
- Tìm HTTP Status Code 500.
- Phân tích Request có thời gian xử lý lớn.
- Tìm các IP truy cập nhiều nhất.

7. Nếu cần sử dụng lại, nhấn **Save query**, đặt tên và lưu lại.

> **Lưu ý:** Nếu không thấy **Log Analytics** trong menu, kiểm tra xem tài khoản đã opt-in chưa. Có thể vào **Logs Insights** như cũ và chuyển sang Log Analytics bất kỳ lúc nào.

![Hình 86.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image086.png)

![Hình 85.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image085.png)
---

#### Bước 5. Cấu hình VPC Flow Logs

VPC Flow Logs giúp ghi nhận toàn bộ lưu lượng mạng đi vào và đi ra khỏi VPC, hỗ trợ phân tích sự cố kết nối và kiểm tra lưu lượng truy cập.

1. Truy cập dịch vụ **Amazon VPC**.
2. Chọn **Your VPCs**.
3. Chọn VPC của hệ thống.

![Hình 83.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image083.png)


4. Chọn tab **Flow logs**.
5. Nhấn **Create flow log**.
6. Thiết lập các thông số:

- **Filter:** All
- **Destination:** Send to CloudWatch Logs
- **Destination log group:** Chọn Log Group đã tạo
- **IAM Role:** Chọn Role có quyền ghi Log vào CloudWatch


7. Nhấn **Create flow log** để hoàn tất.

![Hình 84.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image084.png)

![Hình 87.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image087.png)

---

#### Bước 6. Kiểm tra Log và thực hiện truy vấn bằng Log Analytics

Sau khi hoàn tất cấu hình, kiểm tra khả năng thu thập và phân tích Log qua giao diện **Log Analytics**.

1. Truy cập **CloudWatch Console** → chọn **Logs → Log Analytics** trong thanh điều hướng bên trái.
2. Chọn Log Group của ứng dụng (ví dụ: `/ecs/rakibookery-prod`).
3. Trong tab **Query**, nhập truy vấn sau để xem 20 log gần nhất:

```
fields @timestamp, @message
| sort @timestamp desc
| limit 20
```

> **Lưu ý:** Không thêm dòng `SOURCE` khi chạy trên console — log group và time range đã được chọn trực tiếp trên UI. `SOURCE` chỉ dùng khi chạy qua AWS CLI hoặc SDK.

4. Chọn khoảng thời gian cần kiểm tra ở góc trên bên phải, sau đó nhấn **Run query**.
5. Kiểm tra kết quả:

   - Log được ghi nhận đầy đủ.
   - Có thể lọc theo khoảng thời gian.
   - Truy vấn trả về đúng dữ liệu.
   - Có thể tìm kiếm theo từ khóa hoặc mức độ Log.

![Hình 88.](/fcj-workshop-nhat/images/5-Workshop/5.6-Operations/5.6.5-CloudWatch-Logs-Log-Insights/image088.png)

6. Xác nhận Log mới tiếp tục được cập nhật khi ứng dụng hoạt động.
7. Hoàn tất cấu hình CloudWatch Logs và Log Analytics.

