# Test spec — products (テスト仕様書)

> Khung để bạn tự viết. Xem cách trình bày ở `customers_spec.md`, khung trống ở `TEMPLATE.md`.
> Các mục kiểm tra dưới đây chỉ là **gợi ý tối thiểu** — hãy tự bổ sung.

| Mục | Nội dung |
|---|---|
| Đối tượng (対象) | `products ← src_product_master` |
| Căn cứ (参照資料) | `docs/mapping_spec.md` mục 2.2 |
| Môi trường (環境) | `db/practice.db` (SQLite) |
| Người thực hiện (実施者) | |
| Ngày thực hiện (実施日) | |

## 1. Bảng test case

| ID | Mục kiểm tra<br>テスト項目 | Điều kiện tiền đề<br>前提条件 | Query kiểm tra<br>確認SQL | Kết quả mong đợi<br>期待値 | Kết quả thực tế<br>実績 | Pass/Fail<br>判定 |
|---|---|---|---|---|---|---|
| TC-PRD-01 | Số dòng (件数) | | [SQL-01](#sql-01) | | | |
| TC-PRD-02 | Khóa không trùng (キー重複) | | [SQL-02](#sql-02) | | | |
| TC-PRD-03 | Không thiếu / không thừa (欠損・余剰) | | [SQL-03](#sql-03) | | | |
| TC-PRD-04 | Cột bắt buộc không NULL (必須項目) | | [SQL-04](#sql-04) | | | |
| TC-PRD-05 | Giá trị từng cột = master (項目値) | | [SQL-05](#sql-05) | | | |

**Tổng hợp:** ... TC — OK ... / NG ...

## 2. Query kiểm tra (確認SQL)

### SQL-01

```sql
-- TC-PRD-01: Số dòng (件数)

```

### SQL-02

```sql
-- TC-PRD-02: Khóa không trùng (キー重複)

```

### SQL-03

```sql
-- TC-PRD-03: Không thiếu / không thừa (欠損・余剰)

```

### SQL-04

```sql
-- TC-PRD-04: Cột bắt buộc không NULL (必須項目)

```

### SQL-05

```sql
-- TC-PRD-05: Giá trị từng cột = master (項目値)

```

## 3. Lỗi phát hiện (不具合一覧)

| ID lỗi | TC | Mô tả hiện tượng (現象) | Dữ liệu liên quan | Nguyên nhân dự đoán (推定原因) |
|---|---|---|---|---|
| BUG-PRD-01 | | | | |
