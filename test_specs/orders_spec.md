# Test spec — orders (テスト仕様書)

> Khung để bạn tự viết. Xem cách trình bày ở `customers_spec.md`, khung trống ở `TEMPLATE.md`.
> Các mục kiểm tra dưới đây chỉ là **gợi ý tối thiểu** — hãy tự bổ sung.

| Mục | Nội dung |
|---|---|
| Đối tượng (対象) | `orders ← src_order_lines (đơn không hủy)` |
| Căn cứ (参照資料) | `docs/mapping_spec.md` mục 2.3 |
| Môi trường (環境) | `db/practice.db` (SQLite) |
| Người thực hiện (実施者) | |
| Ngày thực hiện (実施日) | |

## 1. Bảng test case

| ID | Mục kiểm tra<br>テスト項目 | Điều kiện tiền đề<br>前提条件 | Query kiểm tra<br>確認SQL | Kết quả mong đợi<br>期待値 | Kết quả thực tế<br>実績 | Pass/Fail<br>判定 |
|---|---|---|---|---|---|---|
| TC-ORD-01 | Số dòng (件数) | | [SQL-01](#sql-01) | | | |
| TC-ORD-02 | Khóa không trùng | | [SQL-02](#sql-02) | | | |
| TC-ORD-03 | Không thiếu / không thừa | | [SQL-03](#sql-03) | | | |
| TC-ORD-04 | Cột bắt buộc không NULL | | [SQL-04](#sql-04) | | | |
| TC-ORD-05 | FK customer_code tồn tại (参照整合性) | | [SQL-05](#sql-05) | | | |
| TC-ORD-06 | order_date đúng định dạng & giá trị | | [SQL-06](#sql-06) | | | |
| TC-ORD-07 | total_amount = tổng chi tiết | | [SQL-07](#sql-07) | | | |
| TC-ORD-08 | Kiểu dữ liệu (型) | | [SQL-08](#sql-08) | | | |

**Tổng hợp:** ... TC — OK ... / NG ...

## 2. Query kiểm tra (確認SQL)

### SQL-01

```sql
-- TC-ORD-01: Số dòng (件数)

```

### SQL-02

```sql
-- TC-ORD-02: Khóa không trùng

```

### SQL-03

```sql
-- TC-ORD-03: Không thiếu / không thừa

```

### SQL-04

```sql
-- TC-ORD-04: Cột bắt buộc không NULL

```

### SQL-05

```sql
-- TC-ORD-05: FK customer_code tồn tại (参照整合性)

```

### SQL-06

```sql
-- TC-ORD-06: order_date đúng định dạng & giá trị

```

### SQL-07

```sql
-- TC-ORD-07: total_amount = tổng chi tiết

```

### SQL-08

```sql
-- TC-ORD-08: Kiểu dữ liệu (型)

```

## 3. Lỗi phát hiện (不具合一覧)

| ID lỗi | TC | Mô tả hiện tượng (現象) | Dữ liệu liên quan | Nguyên nhân dự đoán (推定原因) |
|---|---|---|---|---|
| BUG-ORD-01 | | | | |
