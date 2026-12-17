# M0 — Khảo sát hệ thống cũ (現行調査・移行対象の整理)

## Bối cảnh

Trước khi viết bất kỳ SQL biến đổi nào, đội migration phải trả lời câu hỏi: **bảng nào của hệ thống cũ sẽ đi đâu?**
Tài liệu bàn giao ([legacy_system.md](../docs/legacy_system.md)) không đầy đủ: 3 bảng hoàn toàn không có mô tả.

## Yêu cầu

1. Phân loại **19 bảng** nguồn thành 3 nhóm:

   | Nhóm | Ý nghĩa |
   |---|---|
   | **移行対象** (bảng chính) | Dữ liệu được chuyển sang một bảng đích |
   | **参照のみ** (master phụ) | Không có bảng đích riêng, chỉ dùng để `JOIN` lấy tên hoặc giá trị khi biến đổi |
   | **対象外** (ngoài phạm vi) | Không migrate |

2. Với mỗi bảng thuộc nhóm **対象外**, ghi **lý do** kèm **bằng chứng từ dữ liệu**, tức là query bạn đã chạy và kết quả của nó.
   "Tên bảng có chữ tmp" là **chưa đủ**. Hãy tìm các dấu hiệu như:
   - dữ liệu cập nhật lần cuối khi nào;
   - có bảng nào khác tham chiếu tới không;
   - nội dung có trùng với bảng khác không;
   - có ý nghĩa nghiệp vụ không.
3. Điền bảng dưới đây (có thể sửa trực tiếp file này).

## Gợi ý SQL khảo sát

```sql
-- Xem cấu trúc và vài dòng mẫu
SELECT * FROM old_tmp_import_20190401 LIMIT 5;
-- Khoảng thời gian của dữ liệu
SELECT MIN(log_dt), MAX(log_dt) FROM old_sys_log;
-- So sánh với bảng "gốc"
SELECT COUNT(*) FROM old_bak_item_2020 b JOIN old_item i ON i.item_cd = b.item_cd;
```

Chạy bằng:

```powershell
python scripts/run_sql.py --db migration -q "SELECT ..."
```

## Bài làm (移行対象テーブル一覧)

| # | Bảng nguồn | Phân loại (移行対象 / 参照のみ / 対象外) | Bảng đích / Dùng ở bài | Lý do / Bằng chứng |
|---|---|---|---|---|
| 1 | old_m_branch | | | |
| 2 | old_m_section | | | |
| 3 | old_staff | | | |
| 4 | old_cust_tky | | | |
| 5 | old_cust_osk | | | |
| 6 | old_cust_fko | | | |
| 7 | old_m_pref | | | |
| 8 | old_m_rank | | | |
| 9 | old_item | | | |
| 10 | old_m_category_l | | | |
| 11 | old_m_category_m | | | |
| 12 | old_sales_2022 | | | |
| 13 | old_sales_2023 | | | |
| 14 | old_sales_2024 | | | |
| 15 | old_target_monthly | | | |
| 16 | old_stock | | | |
| 17 | old_tmp_import_20190401 | | | |
| 18 | old_sys_log | | | |
| 19 | old_bak_item_2020 | | | |

**Câu hỏi thêm:** nếu một ngày nào đó người dùng hỏi *"dữ liệu trong `old_sys_log` đi đâu rồi?"*, đội migration nên có tài liệu gì để trả lời?

Đáp án tham khảo: `answers/migration/M0_table_inventory.md`. Bài này không có tự chấm.
