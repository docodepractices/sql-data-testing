# ⚠️ ĐÁP ÁN — ĐỪNG MỞ TRƯỚC KHI LÀM BÀI

Thư mục này chứa:

| File | Nội dung |
|---|---|
| `level1.sql` … `level6.sql` | Lời giải chuẩn, được `scripts/check.py` dùng để chấm |
| `hints.json` | Gợi ý hiện ra khi bạn làm sai |
| `bug_catalog.md` | Danh sách **toàn bộ lỗi đã cài** trong bảng đích |
| `generator/generate_data.py` | Script sinh `db/seed.sql` (chứa logic cài lỗi) |

Phần 6 (migration), thư mục `migration/`:

| File | Nội dung |
|---|---|
| `migration/M1_branches.sql` … `M8_inventory.sql` | SQL biến đổi chuẩn, được `check_migration.py` dùng để chấm |
| `migration/M0_table_inventory.md` | Phân loại 19 bảng nguồn + bằng chứng |
| `migration/mapping_answers.md` | Mapping tham khảo M2–M8 + số dòng kỳ vọng |
| `migration/hints.json` | Gợi ý theo cột khi chấm sai |
| `migration/generator/generate_legacy.py` | Script sinh dữ liệu hệ thống cũ |

Gợi ý cách dùng:

1. Làm bài trong `exercises/`, chấm bằng `python scripts/check.py`.
2. Khi đúng, mở `levelN.sql` để so cách viết: đáp án chỉ là **một** cách, cách của bạn có thể khác mà vẫn đúng.
3. Sau khi xong cả 6 level, đối chiếu test spec bạn viết với `bug_catalog.md` để xem bạn đã phát hiện bao nhiêu lỗi.

Sinh lại dữ liệu (chỉ khi cần, kết quả luôn giống hệt nhờ seed cố định):

```
python answers/generator/generate_data.py
python scripts/init_db.py
```
