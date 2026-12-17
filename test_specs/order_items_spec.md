# Test spec — order_items (テスト仕様書)

> Khung để bạn tự viết. Xem cách trình bày ở `customers_spec.md`, khung trống ở `TEMPLATE.md`.
> Các mục kiểm tra dưới đây chỉ là **gợi ý tối thiểu** — hãy tự bổ sung.

| Mục | Nội dung |
|---|---|
| Đối tượng (対象) | `order_items ← src_order_lines (đơn không hủy)` |
| Căn cứ (参照資料) | `docs/mapping_spec.md` mục 2.4 |
| Môi trường (環境) | `db/practice.db` (SQLite) |
| Người thực hiện (実施者) | |
| Ngày thực hiện (実施日) | |

## 1. Bảng test case

| ID | Mục kiểm tra<br>テスト項目 | Điều kiện tiền đề<br>前提条件 | Query kiểm tra<br>確認SQL | Kết quả mong đợi<br>期待値 | Kết quả thực tế<br>実績 | Pass/Fail<br>判定 |
|---|---|---|---|---|---|---|
| TC-ITM-01 | Số dòng (件数) | | [SQL-01](#sql-01) | | | |
| TC-ITM-02 | Khóa (order_no, line_no) không trùng | | [SQL-02](#sql-02) | | | |
| TC-ITM-03 | Không thiếu / không thừa | | [SQL-03](#sql-03) | | | |
| TC-ITM-04 | Cột bắt buộc không NULL | | [SQL-04](#sql-04) | | | |
| TC-ITM-05 | FK order_no / product_code tồn tại | | [SQL-05](#sql-05) | | | |
| TC-ITM-06 | Giá trị từng cột = nguồn | | [SQL-06](#sql-06) | | | |
| TC-ITM-07 | line_amount làm tròn đúng | | [SQL-07](#sql-07) | | | |
| TC-ITM-08 | line_no liên tục 1..n | | [SQL-08](#sql-08) | | | |

**Tổng hợp:** ... TC — OK ... / NG ...

## 2. Query kiểm tra (確認SQL)

### SQL-01

```sql
-- TC-ITM-01: Số dòng (件数)

```

### SQL-02

```sql
-- TC-ITM-02: Khóa (order_no, line_no) không trùng

```

### SQL-03

```sql
-- TC-ITM-03: Không thiếu / không thừa

```

### SQL-04

```sql
-- TC-ITM-04: Cột bắt buộc không NULL

```

### SQL-05

```sql
-- TC-ITM-05: FK order_no / product_code tồn tại

```

### SQL-06

```sql
-- TC-ITM-06: Giá trị từng cột = nguồn

```

### SQL-07

```sql
-- TC-ITM-07: line_amount làm tròn đúng

```

### SQL-08

```sql
-- TC-ITM-08: line_no liên tục 1..n

```

## 3. Lỗi phát hiện (不具合一覧)

| ID lỗi | TC | Mô tả hiện tượng (現象) | Dữ liệu liên quan | Nguyên nhân dự đoán (推定原因) |
|---|---|---|---|---|
| BUG-ITM-01 | | | | |
