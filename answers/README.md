# ⚠️ ĐÁP ÁN — ĐỪNG MỞ TRƯỚC KHI LÀM BÀI

Thư mục này chứa:

| File | Nội dung |
|---|---|
| `level1.sql` … `level6.sql` | Lời giải chuẩn, được `scripts/check.py` dùng để chấm |
| `hints.json` | Gợi ý hiện ra khi bạn làm sai |
| `bug_catalog.md` | Danh sách **toàn bộ lỗi đã cài** trong bảng đích |
| `generator/generate_data.py` | Script sinh `db/seed.sql` (chứa logic cài lỗi) |

Gợi ý cách dùng:

1. Làm bài trong `exercises/`, chấm bằng `python scripts/check.py`.
2. Khi đúng, mở `levelN.sql` để so cách viết: đáp án chỉ là **một** cách, cách của bạn có thể khác mà vẫn đúng.
3. Sau khi xong cả 6 level, đối chiếu test spec bạn viết với `bug_catalog.md` để xem bạn đã phát hiện bao nhiêu lỗi.

Sinh lại dữ liệu (chỉ khi cần, kết quả luôn giống hệt nhờ seed cố định):

```
python answers/generator/generate_data.py
python scripts/init_db.py
```
