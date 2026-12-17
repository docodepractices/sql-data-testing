# ĐÁP ÁN M0 — 移行対象テーブル一覧

| # | Bảng nguồn | Phân loại | Bảng đích / Dùng ở bài | Lý do / Bằng chứng |
|---|---|---|---|---|
| 1 | old_m_branch | 移行対象 | branches (M1) | Master chi nhánh. Dòng `04` bị loại do `del_flg = '1'` |
| 2 | old_m_section | 参照のみ | employees.section_name (M3) | Chỉ cần tên phòng ban; hệ thống mới không có bảng phòng ban riêng |
| 3 | old_staff | 移行対象 | employees (M3) | |
| 4 | old_cust_tky | 移行対象 | customers (M4) | Gộp 3 bảng theo chi nhánh |
| 5 | old_cust_osk | 移行対象 | customers (M4) | 〃 |
| 6 | old_cust_fko | 移行対象 | customers (M4) | 〃 |
| 7 | old_m_pref | 参照のみ | customers.prefecture (M4) | Lấy tên tỉnh từ mã |
| 8 | old_m_rank | 参照のみ | customers.rank_name (M4) | Lấy tên hạng từ mã |
| 9 | old_item | 移行対象 | products (M2); điều kiện lọc ở M8 | |
| 10 | old_m_category_l | 参照のみ | products.category_l (M2) | |
| 11 | old_m_category_m | 参照のみ | products.category_m (M2) | Khóa phức hợp `(cat_l_cd, cat_m_cd)` |
| 12 | old_sales_2022 | 移行対象 | sales_headers (M5), sales_details (M6) | Gộp theo năm, tách header/chi tiết |
| 13 | old_sales_2023 | 移行対象 | 〃 | 〃 |
| 14 | old_sales_2024 | 移行対象 | 〃 | 〃 |
| 15 | old_target_monthly | 移行対象 | sales_targets (M7) | Unpivot |
| 16 | old_stock | 移行対象 | inventory (M8) | Unpivot |
| 17 | old_tmp_import_20190401 | **対象外** | — | Xem bên dưới |
| 18 | old_sys_log | **対象外** | — | Xem bên dưới |
| 19 | old_bak_item_2020 | **対象外** | — | Xem bên dưới |

## Bằng chứng cho các bảng 対象外

### old_tmp_import_20190401

```sql
SELECT MIN(imp_ymd), MAX(imp_ymd), COUNT(*) FROM old_tmp_import_20190401;
-- 20190401 | 20190401 | 40
SELECT COUNT(*) FROM old_tmp_import_20190401 t
JOIN old_cust_tky c ON c.cust_cd = t.cust_cd AND RTRIM(c.cust_name) = t.cust_name;
-- 0
```

- Toàn bộ dữ liệu được tạo trong **một ngày duy nhất** (2019-04-01), đúng như tên bảng. Đây là bảng trung gian của một lần import.
- Thiếu các cột bắt buộc của khách hàng (chi nhánh, địa chỉ, hạng...). Nội dung không khớp với master khách hiện tại, nên dữ liệu đã cũ hoặc đã được xử lý.
- Không bảng nào tham chiếu tới.

### old_sys_log

```sql
SELECT MIN(log_dt), MAX(log_dt), COUNT(*), COUNT(DISTINCT func_id) FROM old_sys_log;
-- 2019-03-01 ... | 2019-03-31 ... | 150 | 5
```

- Đây là log vận hành, không phải dữ liệu nghiệp vụ. Hệ thống mới có cơ chế log riêng.
- Dữ liệu chỉ có trong tháng 3/2019, có vẻ là log còn sót lại sau khi xoay vòng log (log rotation).
- Nếu có yêu cầu lưu trữ log (監査), xử lý bằng cách xuất file và lưu trữ (アーカイブ), không migrate vào DB mới.

### old_bak_item_2020

```sql
SELECT COUNT(*), SUM(i.item_cd IS NOT NULL), SUM(b.price <> i.price)
FROM old_bak_item_2020 b LEFT JOIN old_item i ON i.item_cd = b.item_cd;
-- 46 | 46 | 46
```

- Cấu trúc giống hệt `old_item`, mọi `item_cd` đều tồn tại trong `old_item`. Đây là **bản sao lưu** của master sản phẩm năm 2020.
- Giá khác với giá hiện hành, tức là **dữ liệu cũ**. Migrate bảng này sẽ gây trùng và mâu thuẫn với `products`.
- Lịch sử giá thực tế đã được giữ trong `tanka` của các phiếu bán (`sales_details.unit_price`).

## Trả lời câu hỏi thêm

Cần có **danh sách bảng ngoài phạm vi (移行対象外一覧)** được khách hàng phê duyệt (承認), ghi lý do, cách xử lý dữ liệu (xóa / xuất file lưu trữ / giữ DB cũ ở chế độ chỉ đọc) và người chịu trách nhiệm. Bảng trên kèm phần bằng chứng chính là bản nháp của tài liệu đó.
