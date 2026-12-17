# Test spec — customers (テスト仕様書・顧客マスタ) — VÍ DỤ MẪU

> ⚠️ Đây là ví dụ đã điền đầy đủ, **lộ một phần đáp án** của level 1–6 cho bảng `customers`.
> Bạn nên làm xong các bài tập liên quan trước, hoặc chỉ xem phần cách trình bày.

| Mục | Nội dung |
|---|---|
| Đối tượng (対象) | `customers` ← `src_order_lines` |
| Căn cứ (参照資料) | `docs/mapping_spec.md` mục 2.1 |
| Môi trường (環境) | `db/practice.db` (SQLite) |
| Người thực hiện (実施者) | (ví dụ mẫu) |
| Ngày thực hiện (実施日) | 2026-12-17 |

## 1. Bảng test case

| ID | Mục kiểm tra<br>テスト項目 | Điều kiện tiền đề<br>前提条件 | Query kiểm tra<br>確認SQL | Kết quả mong đợi<br>期待値 | Kết quả thực tế<br>実績 | Pass/Fail<br>判定 |
|---|---|---|---|---|---|---|
| TC-CUS-01 | Số dòng (件数) | Đã chạy init_db.py | [SQL-01](#sql-01) | actual_count = expected_count (= số customer_code distinct ở nguồn) | expected 80, actual 80 | OK ※1 |
| TC-CUS-02 | Khóa không trùng (キー重複) | TC-CUS-01 đã chạy | [SQL-02](#sql-02) | 0 dòng | 1 dòng: C0025 (2 lần) | NG |
| TC-CUS-03 | Không thiếu khách (欠損) | 〃 | [SQL-03](#sql-03) | 0 dòng | 1 dòng: C0052 | NG |
| TC-CUS-04 | Không thừa khách (余剰) | 〃 | [SQL-04](#sql-04) | 0 dòng | 0 dòng | OK |
| TC-CUS-05 | Cột bắt buộc không NULL (必須項目) | Cột bắt buộc theo spec 2.1 | [SQL-05](#sql-05) | 0 dòng | 2 dòng: C0040.customer_name, C0046.prefecture | NG |
| TC-CUS-06 | customer_name = nguồn (氏名) | So sánh tuyệt đối, không trim | [SQL-06](#sql-06) | 0 dòng | 6 dòng: C0007 (髙), C0013, C0049, C0051, C0053 (khoảng trắng), C0040 (NULL) | NG |
| TC-CUS-07 | customer_kana = nguồn (カナ) | 〃 | [SQL-07](#sql-07) | 0 dòng | 0 dòng | OK |
| TC-CUS-08 | email = nguồn, NULL giữ NULL (メール) | So sánh bằng IS NOT | [SQL-08](#sql-08) | 0 dòng | 2 dòng: C0029, C0061 (NULL → '') | NG |
| TC-CUS-09 | phone = nguồn (電話番号) | 〃 | [SQL-09](#sql-09) | 0 dòng | 0 dòng | OK |
| TC-CUS-10 | postal_code đúng dạng NNN-NNNN (郵便番号形式) | Bỏ qua NULL | [SQL-10](#sql-10) | 0 dòng | 3 dòng: C0041, C0076 (thiếu '-'), C0047 (全角) | NG |
| TC-CUS-11 | 〒・都道府県・住所 lấy từ đơn mới nhất (最新注文の住所) | Quy tắc "đơn mới nhất" spec 2.1 | [SQL-11](#sql-11) | 0 dòng | 7 dòng: C0025, C0031, C0039 (địa chỉ cũ); C0041, C0046, C0047, C0076 (cùng lỗi với TC-CUS-05, 10) | NG |

**Tổng hợp:** 11 TC — OK 4 / NG 7

※1 TC-CUS-01 **OK nhưng không đáng tin**: số dòng khớp chỉ vì thiếu 1 khách (TC-CUS-03) và trùng 1 khách (TC-CUS-02) bù trừ nhau.
→ Bài học: test **件数** luôn phải đi kèm test **欠損 / 余剰 / 重複**.

## 2. Query kiểm tra (確認SQL)

### SQL-01

```sql
-- TC-CUS-01: Số dòng
SELECT (SELECT COUNT(DISTINCT customer_code) FROM src_order_lines) AS expected_count,
       (SELECT COUNT(*) FROM customers)                            AS actual_count;
```

### SQL-02

```sql
-- TC-CUS-02: Khóa trùng
SELECT customer_code, COUNT(*) AS cnt
FROM customers
GROUP BY customer_code
HAVING COUNT(*) > 1;
```

### SQL-03

```sql
-- TC-CUS-03: Khách thiếu
SELECT customer_code FROM src_order_lines
EXCEPT
SELECT customer_code FROM customers;
```

### SQL-04

```sql
-- TC-CUS-04: Khách thừa
SELECT customer_code FROM customers
EXCEPT
SELECT customer_code FROM src_order_lines;
```

### SQL-05

```sql
-- TC-CUS-05: NULL ở cột bắt buộc
SELECT customer_code, 'customer_code' AS column_name FROM customers WHERE customer_code IS NULL
UNION ALL SELECT customer_code, 'customer_name' FROM customers WHERE customer_name IS NULL
UNION ALL SELECT customer_code, 'customer_kana' FROM customers WHERE customer_kana IS NULL
UNION ALL SELECT customer_code, 'phone'         FROM customers WHERE phone IS NULL
UNION ALL SELECT customer_code, 'postal_code'   FROM customers WHERE postal_code IS NULL
UNION ALL SELECT customer_code, 'prefecture'    FROM customers WHERE prefecture IS NULL
UNION ALL SELECT customer_code, 'address'       FROM customers WHERE address IS NULL;
```

### SQL-06

```sql
-- TC-CUS-06: customer_name
WITH s AS (SELECT DISTINCT customer_code, customer_name FROM src_order_lines)
SELECT s.customer_code, s.customer_name AS src, c.customer_name AS tgt
FROM s JOIN customers c ON c.customer_code = s.customer_code
WHERE c.customer_name IS NOT s.customer_name;
```

### SQL-07

```sql
-- TC-CUS-07: customer_kana
WITH s AS (SELECT DISTINCT customer_code, customer_kana FROM src_order_lines)
SELECT s.customer_code, s.customer_kana AS src, c.customer_kana AS tgt
FROM s JOIN customers c ON c.customer_code = s.customer_code
WHERE c.customer_kana IS NOT s.customer_kana;
```

### SQL-08

```sql
-- TC-CUS-08: email (IS NOT xử lý được NULL ↔ '')
WITH s AS (SELECT DISTINCT customer_code, email FROM src_order_lines)
SELECT s.customer_code, s.email AS src, c.email AS tgt
FROM s JOIN customers c ON c.customer_code = s.customer_code
WHERE c.email IS NOT s.email;
```

### SQL-09

```sql
-- TC-CUS-09: phone
WITH s AS (SELECT DISTINCT customer_code, phone FROM src_order_lines)
SELECT s.customer_code, s.phone AS src, c.phone AS tgt
FROM s JOIN customers c ON c.customer_code = s.customer_code
WHERE c.phone IS NOT s.phone;
```

### SQL-10

```sql
-- TC-CUS-10: Định dạng mã bưu điện
SELECT customer_code, postal_code
FROM customers
WHERE postal_code NOT GLOB '[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]';
```

### SQL-11

```sql
-- TC-CUS-11: Địa chỉ theo đơn mới nhất
WITH ranked AS (
    SELECT customer_code, postal_code, prefecture, address,
           ROW_NUMBER() OVER (PARTITION BY customer_code
                              ORDER BY order_date DESC, order_no DESC) AS rn
    FROM src_order_lines
)
SELECT c.customer_code,
       r.postal_code AS exp_postal, c.postal_code AS act_postal,
       r.prefecture  AS exp_pref,   c.prefecture  AS act_pref,
       r.address     AS exp_addr,   c.address     AS act_addr
FROM ranked r
JOIN customers c ON c.customer_code = r.customer_code
WHERE r.rn = 1
  AND (c.postal_code IS NOT r.postal_code
    OR c.prefecture  IS NOT r.prefecture
    OR c.address     IS NOT r.address);
```

## 3. Lỗi phát hiện (不具合一覧)

| ID lỗi | TC | Mô tả hiện tượng (現象) | Dữ liệu liên quan | Nguyên nhân dự đoán (推定原因) |
|---|---|---|---|---|
| BUG-CUS-01 | TC-CUS-03 | Khách tồn tại ở nguồn nhưng không được migrate | C0052 | Lỗi điều kiện trích xuất / lỗi khi insert |
| BUG-CUS-02 | TC-CUS-02, 11 | 1 mã khách có 2 dòng: địa chỉ mới và địa chỉ cũ | C0025 | Không loại trùng sau khi lấy thông tin từ nhiều đơn |
| BUG-CUS-03 | TC-CUS-05 | customer_name / prefecture bị NULL | C0040, C0046 | Mapping cột sai hoặc lỗi chuyển mã |
| BUG-CUS-04 | TC-CUS-06 | Thừa khoảng trắng ở đầu/cuối tên (cả 全角スペース) | C0013, C0049, C0051, C0053 | Thiếu xử lý trim, hoặc dữ liệu đệm cố định độ dài |
| BUG-CUS-05 | TC-CUS-06 | 高 → 髙 (異体字) | C0007 | Lỗi bảng chuyển mã ký tự (文字コード変換) |
| BUG-CUS-06 | TC-CUS-08 | email NULL bị đổi thành '' | C0029, C0061 | ETL đổi NULL thành chuỗi rỗng |
| BUG-CUS-07 | TC-CUS-10 | Mã bưu điện thiếu '-' hoặc dùng 全角 | C0041, C0076, C0047 | Thiếu chuẩn hóa định dạng |
| BUG-CUS-08 | TC-CUS-11 | Địa chỉ lấy từ đơn cũ nhất thay vì mới nhất | C0031, C0039 | Sắp xếp ASC thay vì DESC khi lấy dòng đại diện |
