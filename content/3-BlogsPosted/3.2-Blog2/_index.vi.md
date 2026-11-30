---
title: "Blog 2"
date: 2026-10-15
weight: 2
chapter: false
pre: " <b> 3.2. </b> "
---

# Aurora PostgreSQL + DuckDB nhúng: Truy vấn Data Lake không cần ETL — nhưng phải đánh đổi điều gì?

## Giới thiệu

Trong các hệ thống giao dịch hiện đại, một bài toán kiến trúc liên tục được đặt ra:

> **Làm thế nào để kết hợp dữ liệu vận hành theo thời gian thực với dữ liệu phân tích lịch sử trong nhiều năm mà không biến cơ sở dữ liệu chính thành một kho lưu trữ cồng kềnh và tốn kém?**

Câu trả lời theo cách tiếp cận truyền thống luôn là:

1. Giữ dữ liệu giao dịch đang hoạt động trong **Aurora PostgreSQL**.
2. Chuyển dữ liệu lịch sử ít được truy cập sang **Amazon S3 Data Lake** (ở định dạng Parquet hoặc Apache Iceberg).
3. Xây dựng và duy trì một **quy trình ETL** (Glue, Flink, Spark hoặc dbt) để đồng bộ dữ liệu lịch sử đã tổng hợp trở lại PostgreSQL mỗi khi ứng dụng cần kết hợp các đơn hàng đang hoạt động với chỉ số tích lũy trong toàn bộ vòng đời khách hàng.

Mọi kỹ sư dữ liệu đều hiểu những chi phí vận hành đi kèm mô hình này: các tác vụ pipeline dễ hỏng, dữ liệu sai lệch theo thời gian, độ trễ đồng bộ, chi phí lưu trữ trùng lặp và những vấn đề phát sinh khi phải đồng bộ schema.

Ngày 30/09/2026, AWS bổ sung khả năng truy vấn trực tiếp dữ liệu Apache Iceberg và Parquet trên Amazon S3. Aurora PostgreSQL dùng DuckDB nhúng để đọc dữ liệu này qua foreign table. [Thông báo của AWS](https://aws.amazon.com/blogs/aws/amazon-aurora-postgresql-now-supports-direct-querying-of-apache-iceberg-and-parquet-data-in-your-data-lake/)

Ứng dụng của bạn vẫn sử dụng cùng connection string, cùng Postgres driver và các câu truy vấn SQL quen thuộc. Không cần query engine liên kết bên ngoài, cũng không cần API tùy chỉnh.

Điều này nghe giống như giấc mơ của một kỹ sư dữ liệu. Nhưng trong kiến trúc đám mây, không có gì là miễn phí.

Câu hỏi tôi đặt ra là:

> **Điều gì diễn ra bên dưới khi chúng ta thay thế các pipeline ETL bằng DuckDB nhúng trong Aurora, và điều gì có thể gặp sự cố khi khối lượng công việc mở rộng?**

Sáu tình huống dưới đây dùng ví dụ bán lẻ để phân tích những điểm đánh đổi của kiến trúc.

---

## Kiến trúc / Bối cảnh

Hãy so sánh hai mô hình kiến trúc:

![Sơ đồ kiến trúc](/fcj-workshop-nhat/images/AuroraPostgreeSQLwithDuckDB.png)

### Mô hình A: ETL truyền thống và sao chép dữ liệu

```text
Application
    ↓
Aurora PostgreSQL (Stores both hot orders & replicated historical tables)
    ↑
[ETL Pipeline (AWS Glue / EMR / Lambda / EventBridge)]
    ↑
Amazon S3 Data Lake (Parquet / Iceberg)
```

### Mô hình B: Lakehouse Zero-ETL trong tiến trình thông qua DuckDB nhúng

```text
Application
    ↓ (Standard PostgreSQL SQL JOIN)
Aurora PostgreSQL Cluster
  ├── Native Table (e.g., `orders` in OLTP shared_buffers)
  └── Foreign Table (`aurora_analytics_server`)
        ↓
    Embedded DuckDB Engine (Vectorized execution & Column pruning)
        ↓
    Amazon S3 / S3 Tables / AWS Glue Data Catalog (Parquet & Iceberg)
```

Foreign table mô tả dữ liệu lịch sử trên S3. Aurora PostgreSQL quyết định phần nào của truy vấn có thể chuyển cho DuckDB xử lý. Tùy câu SQL, DuckDB có thể chạy toàn bộ truy vấn hoặc chỉ quét foreign table để PostgreSQL xử lý phần còn lại. Dùng `EXPLAIN VERBOSE` để xem kế hoạch thực thi của truy vấn. [Tài liệu AWS về kế hoạch thực thi](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-analytics-execution-plan.html)

Hãy lần lượt xem xét các thử nghiệm và tìm hiểu điều gì xảy ra khi kiến trúc này đối mặt với áp lực trong môi trường thực tế.

---

## Thử nghiệm 1: Điều gì xảy ra nếu chúng ta loại bỏ pipeline ETL?

### Lời hứa về lợi ích

Trong một hệ thống bán lẻ, bạn cần hiển thị các đơn hàng đang được xử lý cùng với tổng khối lượng mua hàng tích lũy trong toàn bộ vòng đời của một khách hàng.

Để thử ví dụ SQL, cần phiên bản Aurora PostgreSQL được hỗ trợ, bật và cài extension `aurora_analytics`, rồi cấp quyền IAM cho DB cluster đọc nguồn dữ liệu. Ví dụ giả định đã có schema `analytics` và bảng `orders` trong Aurora. Thay URI S3 bằng đường dẫn dữ liệu của mình. Tệp Parquet cần khớp với định nghĩa cột và có một dòng tổng hợp trên mỗi khách hàng để dùng với phép nối này. [Điều kiện triển khai theo AWS](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-analytics-prerequisites.html)

Tạo foreign table trỏ đến tiền tố S3 chứa lịch sử mua hàng.

```sql
CREATE FOREIGN TABLE analytics.ft_purchase_history (
    customer_id BIGINT,
    last_purchase_at TIMESTAMP,
    lifetime_order_count BIGINT
)
SERVER aurora_analytics_server
OPTIONS (
    location 's3://analytics-lakehouse/purchase-history/',
    format 'parquet',
    region 'ap-southeast-1'
);
```

Câu truy vấn sau kết hợp foreign table với bảng `orders` trong Aurora.

```sql
SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    h.last_purchase_at,
    h.lifetime_order_count
FROM orders AS o
LEFT JOIN analytics.ft_purchase_history AS h
    ON h.customer_id = o.customer_id
WHERE o.order_status = 'PROCESSING';
```

### Những lợi ích đạt được

1. **Không cần bản sao trong Aurora.** Truy vấn đọc lịch sử trực tiếp từ S3 nên có thể bỏ bước ETL sao chép dữ liệu vào Aurora. Nguồn vẫn cần tạo và cập nhật dữ liệu lịch sử.
2. **Tính cập nhật.** Truy vấn tiếp theo có thể thấy tệp Parquet mới trong tiền tố S3. Nếu tệp Parquet hiện có bị ghi đè, kết nối đang mở có thể vẫn đọc dữ liệu cũ trong thời gian ngắn. Với Iceberg, truy vấn đọc snapshot được chọn. [Tài liệu AWS về cache và độ mới của dữ liệu](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-analytics-resource-management.html)
3. **Đơn giản hóa vận hành:** Nhà phát triển tương tác với một Postgres endpoint duy nhất, sử dụng cú pháp SQL tiêu chuẩn và các ORM quen thuộc.

### Điểm đánh đổi

Aurora instance chạy truy vấn sẽ đọc các object S3 và xử lý kết quả. Công việc này dùng CPU, bộ nhớ và có thể cần bộ lưu trữ cục bộ trên instance.

### Kết luận

> **"Loại bỏ ETL không đồng nghĩa với loại bỏ công việc tính toán — nó chuyển trực tiếp công việc đó sang instance cơ sở dữ liệu của bạn."**

---

## Thử nghiệm 2: DuckDB nhúng tối ưu thao tác đọc như thế nào (và khi nào nó thất bại)?

### Cơ chế hoạt động

DuckDB không quét S3 một cách mù quáng. Cách triển khai của Aurora kết hợp ba trụ cột hiệu năng:

1. **Lược bỏ cột không cần thiết (Column Pruning):** Nếu file Parquet có 80 cột nhưng câu SQL chỉ chọn 2 cột, DuckDB có thể bỏ qua dữ liệu ở các cột còn lại.
2. **Đẩy điều kiện lọc xuống nguồn (Predicate Pushdown) và bỏ qua Row Group:** DuckDB đọc metadata của file Parquet và các file manifest của Iceberg. Nếu truy vấn lọc theo `date >= '2026-01-01'`, những row group có metadata cho thấy giá trị lớn nhất thấp hơn ngưỡng đó sẽ được bỏ qua hoàn toàn mà không cần tải dữ liệu xuống.
3. **Bộ nhớ đệm đọc trên đĩa (On-Disk Read Cache).** Aurora lưu các khối dữ liệu đã đọc từ S3 vào NVMe cục bộ hoặc Amazon EBS, tùy loại instance. Các truy vấn sau có thể dùng lại những khối này.

### Điều gì xảy ra nếu cách tổ chức Data Lake không tốt?

Nếu các hệ thống tạo dữ liệu ở thượng nguồn sinh ra hàng triệu file có kích thước 100 KB (vấn đề nổi tiếng **"Small Files Problem"**), hoặc dữ liệu không được partition theo những cột thường xuyên được dùng để lọc:

- DuckDB có thể cần nhiều yêu cầu S3 `GetObject` để đọc các tệp nhỏ.
- Số yêu cầu tăng làm tăng độ trễ dù tổng lượng dữ liệu đọc không lớn.
- Việc bỏ qua row group ít hiệu quả hơn khi metadata không đủ để loại trừ nhiều nhóm.

Theo AWS, cache bị xóa khi DB instance khởi động lại hoặc xảy ra failover. Các truy vấn sau đó có thể phải đọc lại những khối dữ liệu này từ S3. [Tài liệu AWS về bộ nhớ đệm đọc trên đĩa](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-analytics-resource-management.html)

### Kết luận

> **"Query engine của DuckDB có tốc độ rất cao, nhưng không thể bù đắp cho một Data Lake bị phân mảnh và không được partition hợp lý."**

---

## Thử nghiệm 3: Điều gì xảy ra khi truy vấn phân tích hết RAM?

### Thực tế về bộ nhớ trong Aurora

Theo mặc định, Aurora PostgreSQL dành khoảng hai phần ba bộ nhớ của instance cho `shared_buffers` để lưu các trang dữ liệu PostgreSQL phục vụ OLTP.

DuckDB dùng bộ nhớ riêng để quét dữ liệu. Tham số `aurora_analytics.query_mem` giới hạn bộ nhớ cho mỗi truy vấn phân tích. Khi truy vấn nối foreign table với bảng trong Aurora, bước đọc bảng PostgreSQL vẫn có thể dùng `shared_buffers`. [Tài liệu AWS về quản lý tài nguyên Aurora Analytics](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-analytics-resource-management.html)

Vì `shared_buffers` chiếm phần lớn RAM, ngân sách bộ nhớ còn lại dành cho các phép hash-join lớn và các phép tổng hợp group-by bị giới hạn đáng kể.

### Điều gì xảy ra khi vượt quá `query_mem`?

1. **Tràn dữ liệu ra đĩa (Disk Spilling):** DuckDB ghi các hash table trung gian, sort buffer và các cột đã giải nén xuống **bộ lưu trữ cục bộ** của instance.
2. **Tranh chấp I/O (I/O Contention).** Tệp tạm do spill và read cache dùng chung bộ lưu trữ cục bộ của instance. Nếu nhiều truy vấn ghi tệp tạm, các tác vụ khác trên cùng instance có thể chậm đi.
3. **Lỗi và hủy truy vấn.** Truy vấn có thể lỗi nếu tệp tạm làm đầy bộ lưu trữ cục bộ. Aurora cũng có thể hủy truy vấn khi instance thiếu bộ nhớ nghiêm trọng.

### Kết luận

> **"Các truy vấn foreign table không được ưu tiên về bộ nhớ trong một Aurora instance. Nếu không cấu hình `query_mem` cẩn thận, những truy vấn phân tích nặng sẽ tràn ra đĩa và trở thành nút thắt cổ chai I/O."**

---

## Thử nghiệm 4: Thêm Aurora Dedicated Reader có giải quyết được mọi tranh chấp tài nguyên không?

### Giải pháp phòng vệ dễ nghĩ đến

"Nếu các truy vấn phân tích có nguy cơ làm quá tải writer của môi trường production, chúng ta chỉ cần triển khai một **Aurora Dedicated Reader instance** và cấu hình các endpoint tùy chỉnh!"

Đây là phương án được AWS chính thức khuyến nghị. Trên một dedicated reader:

- Bạn có thể giảm giá trị `shared_buffers` và tăng `aurora_analytics.query_mem`.
- Đặt promotion tier 15 để reader phân tích có mức ưu tiên failover thấp nhất. Aurora vẫn có thể nâng nó thành writer nếu không còn reader nào khác. [Tài liệu AWS về reader dành riêng cho phân tích](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-analytics-dedicated-reader.html)
- Các thao tác ghi OLTP trên node primary được tách khỏi những đợt tăng đột biến CPU do DuckDB gây ra.

### Cạm bẫy tiềm ẩn: Dead Tuple Bloat và độ trễ VACUUM

Ngay cả trên dedicated reader, các Aurora instance vẫn chia sẻ cùng hệ thống lưu trữ phân tán bên dưới (`Aurora Cluster Volume`) và transaction catalog của PostgreSQL.

Nếu một truy vấn phân tích phức tạp trên reader chạy trong 45 phút:

1. Truy vấn giữ một transaction snapshot ở trạng thái mở.
2. Nó gửi phản hồi (`hot_standby_feedback`) đến primary writer instance.
3. Tiến trình autovacuum của PostgreSQL trên writer **không thể xóa các dead tuple** đã bị xóa sau thời điểm snapshot của truy vấn trên reader.
4. Kết quả: Table bloat tăng trên cơ sở dữ liệu giao dịch primary, các lượt quét index suy giảm hiệu năng và mức sử dụng đĩa tăng lên.

### Biện pháp giảm thiểu

Bạn phải áp dụng nghiêm ngặt `statement_timeout` trên analytics reader và liên tục theo dõi metric CloudWatch `oldest_reader_feedback_xid_age`.

### Kết luận

> **"Dedicated reader giúp cô lập CPU và bộ nhớ, nhưng các transaction chạy lâu vẫn có thể âm thầm làm suy giảm hiệu năng writer thông qua tình trạng MVCC bloat của PostgreSQL."**

---

## Thử nghiệm 5: Điều gì xảy ra khi bạn cố ghi dữ liệu hoặc sử dụng các kiểu dữ liệu Postgres phức tạp?

Trước khi thiết kế lại kiến trúc xoay quanh DuckDB foreign table, bạn cần kiểm tra các giới hạn nghiêm ngặt của tính năng này:

### 1. Bắt buộc chỉ đọc (Read-Only Enforcement)

Foreign table trong Aurora Analytics bị giới hạn nghiêm ngặt ở chế độ chỉ đọc:

- Không thể dùng `INSERT INTO ft_purchase_history ...` để ghi vào foreign table.
- Foreign table cũng không hỗ trợ `UPDATE`, `DELETE`, `TRUNCATE` và `COPY FROM`.

Để cập nhật dữ liệu nguồn, ghi tệp Parquet mới lên S3 hoặc dùng công cụ ghi được vào bảng Iceberg nguồn.

### 2. Thiếu ánh xạ kiểu dữ liệu (Data Type Mappings)

Aurora hỗ trợ `JSON` và `UUID` làm kiểu cột của foreign table. Định nghĩa cột của foreign table chưa hỗ trợ `JSONB`, mảng PostgreSQL, `SERIAL`, `XML`, kiểu mạng, kiểu khoảng hoặc kiểu hình học. Với dữ liệu lồng nhau như list, struct và map, có thể khai báo cột là `JSON` thay cho suy luận schema tự động. Giới hạn này áp dụng cho định nghĩa cột. Các biểu thức SQL truy vấn foreign table vẫn có thể dùng `JSONB`. [Bảng ánh xạ kiểu dữ liệu của AWS](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-analytics-type-mapping.html)

### 3. Giới hạn về Region và định danh

- **Một Region nguồn cho mỗi truy vấn.** Tất cả dữ liệu S3 được đọc trong cùng một truy vấn phải nằm trong một AWS Region. Aurora cluster có thể nằm ở Region khác. [Giới hạn foreign table của AWS](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-analytics-limitations.html)
- **Giới hạn định danh:** Tên cột lấy từ metadata Parquet không được vượt quá 63 ký tự; các tên bị trùng khi không phân biệt chữ hoa/chữ thường (ví dụ: `UserId` và `userid`) sẽ gây lỗi khởi tạo schema.
- **Không có system column:** Các thuộc tính hệ thống như `ctid` và `xmin` không khả dụng trên foreign table.

### Kết luận

> **"Foreign table là một góc nhìn phục vụ đọc và phân tích dữ liệu, không phải giải pháp thay thế lưu trữ PostgreSQL cho mọi mục đích."**

---

## Thử nghiệm 6: Hóa đơn AWS sẽ thay đổi như thế nào?

AWS không thu phí riêng cho tính năng này. Tài nguyên tính toán Aurora và mức dùng Amazon S3 vẫn tính theo bảng giá của từng dịch vụ.

```text
Traditional ETL Model Costs:
  - AWS Glue Jobs / EMR Cluster time
  - Lưu trữ dữ liệu sao chép trong Aurora
  - Inter-service transfer
Direct DuckDB Query Model Costs:
  - Aurora ACU (Serverless v2) or Provisioned DB Instance Compute
  - Yêu cầu API đến Amazon S3, chẳng hạn GET và LIST
  - Nhu cầu lưu trữ cục bộ cho tệp tạm và cache
```

### Cạm bẫy chi phí với Aurora Serverless v2

Khi nhiều người chạy truy vấn lớn cùng lúc, Aurora Serverless v2 có thể dùng thêm ACU (Aurora Capacity Units). Chi phí phụ thuộc vào dung lượng tính toán thực tế, Region, cấu hình Aurora và số yêu cầu S3. Hãy so sánh với chi phí chạy cùng khối lượng công việc theo lô. [Giá Aurora](https://aws.amazon.com/rds/aurora/pricing/) · [Giá Amazon S3](https://aws.amazon.com/s3/pricing/)

### Kết luận

> **"Chi phí không biến mất; nó chuyển từ các khoản xử lý theo lô (Glue/EMR) sang tài nguyên tính toán cơ sở dữ liệu (Aurora ACU) và số lượng request đến S3 API."**

---

## Tổng kết — Khung tư duy kiến trúc

### Mô hình phổ biến

Loại bỏ một pipeline ETL không làm mất đi công việc chuyển đổi dữ liệu, đệm dữ liệu trong bộ nhớ hay lọc dữ liệu. Nó chỉ chuyển khối lượng công việc đó vào bên trong database engine.

Khi đưa Data Lake vào PostgreSQL:

- Ứng dụng có thể kết hợp dữ liệu giao dịch và lịch sử trên S3 trong một câu SQL mà không phải chờ sao chép dữ liệu vào Aurora.
- Truy vấn phân tích nặng có thể cạnh tranh tài nguyên với truy vấn ứng dụng, ghi dữ liệu tạm ra đĩa hoặc giữ snapshot mở.

### Khung đánh giá gồm ba câu hỏi

Khi quyết định có nên sử dụng truy vấn trực tiếp Data Lake bằng Aurora + DuckDB hay không, hãy tự hỏi:

**1. "Hình dạng và tần suất truy vấn là gì?"**

- Các truy vấn tra cứu từng điểm kết hợp 100 dòng đang hoạt động với dữ liệu lịch sử đã tổng hợp và lọc? **Sử dụng DuckDB Foreign Table.**
- Các lượt quét tổng hợp nặng trên 500 triệu dòng, lặp lại nhiều lần mỗi phút? **Tiếp tục sử dụng một OLAP engine chuyên dụng (Athena, Redshift, Snowflake, ClickHouse).**

**2. "Đội ngũ của chúng ta có thể chấp nhận schema nghiêm ngặt và ngữ nghĩa chỉ đọc không?"**

- Schema của Data Lake có thay đổi thường xuyên không? Có các kiểu dữ liệu không được hỗ trợ như `JSONB` hoặc `ARRAY` không? Nếu có, foreign table sẽ làm tăng khó khăn trong việc bảo trì schema.

**3. "Để xảy ra lỗi ở đâu thì ít tốn kém hơn?"**

- Pipeline ETL gặp lỗi sẽ khiến các báo cáo phân tích bị cũ.
- Aurora database gặp lỗi có thể khiến ứng dụng ngừng hoạt động.

### Ma trận ra quyết định

| Mô hình kiến trúc | Trường hợp hoạt động hiệu quả | Đánh đổi / Rủi ro chính |
| --- | --- | --- |
| **Pipeline ETL truyền thống** | Truy vấn thông lượng cao, độ trễ dưới một giây, cần bảng đã tạo sẵn từ dữ liệu nguồn trong Aurora | Chi phí kỹ thuật và vận hành cao, độ trễ đồng bộ dữ liệu, lưu trữ trùng lặp |
| **Aurora + DuckDB nhúng** | Kết hợp dữ liệu giao dịch với lịch sử trên S3 cho báo cáo theo nhu cầu hoặc cổng thông tin nội bộ | Tốn bộ nhớ, có thể ghi dữ liệu tạm ra đĩa, mất cache cục bộ khi khởi động lại |
| **OLAP chuyên dụng (Athena / Redshift)** | Truy vấn phân tích lớn cho nhiều tenant, dashboard BI phức tạp, quét dữ liệu ở quy mô petabyte | Nhiều database endpoint, thông tin xác thực truy cập riêng biệt, kiến trúc phức tạp hơn |

### Lời kết

Một kỹ sư junior nhìn vào bản phát hành Aurora DuckDB mới và nói:

> **"Tuyệt vời! Chúng ta có thể xóa tất cả pipeline ETL và truy vấn mọi thứ trực tiếp từ PostgreSQL."**

Một kiến trúc sư cấp cao nhìn vào chính bản phát hành đó và đặt câu hỏi:

> **"Nếu một truy vấn đọc phần lớn bộ dữ liệu 500 GB trên S3 vào dịp Black Friday, nó dùng bao nhiêu CPU và bộ lưu trữ cục bộ trên reader phân tích?"**

Tư duy kiến trúc thực sự bắt đầu khi bạn nhìn xa hơn thông báo về tính năng mới và lập kế hoạch cho những đánh đổi vận hành ẩn phía sau nó.

## Minh chứng

[Xem bài đăng Blog 2 trên Facebook](https://www.facebook.com/photo/?fbid=1375378348009896)
