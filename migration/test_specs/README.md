# Test case cho kết quả biến đổi của bạn

Ở phần 1–5, bạn kiểm tra kết quả ETL của *người khác*. Ở đây bạn kiểm tra kết quả **của chính mình**, dựa trên **mapping do chính bạn viết**.
Đây là việc của người làm migration thật: viết SQL biến đổi xong thì phải tự chứng minh nó đúng (単体テスト).

## Cách làm

1. Chạy SQL của bạn vào `migration.db`:
   ```powershell
   python migration/scripts/run_migration.py all
   ```
2. Copy [`../../test_specs/TEMPLATE.md`](../../test_specs/TEMPLATE.md) thành `M<x>_<bảng>_spec.md` trong thư mục này.
3. **Từ mỗi dòng mapping, sinh ra test case**, xem ví dụ cuối file [`../mapping/M1_branches_mapping.md`](../mapping/M1_branches_mapping.md).
4. Chạy query kiểm tra:
   ```powershell
   python scripts/run_sql.py --db migration -q "SELECT ..."
   ```
5. Điền 実績 và 判定. Nếu NG, sửa SQL biến đổi rồi chạy lại từ bước 1.
6. Sau khi tự test, mới dùng `check_migration.py` để đối chiếu với đáp án. Nếu test của bạn đều OK mà `check_migration.py` vẫn báo sai, nghĩa là **test case của bạn còn thiếu**. Hãy bổ sung test bắt được lỗi đó.

## Các nhóm test (観点) nên có cho bảng đích sau migration

| 観点 | Ví dụ |
|---|---|
| **件数** | Số dòng đích = 想定件数 trong mapping (tính bằng SQL trên nguồn, đã áp dụng 抽出条件) |
| **キー** | Khóa đích không trùng, không NULL |
| **全件照合** | Đối chiếu ngược: mỗi dòng nguồn trong phạm vi đều có dòng đích tương ứng (dùng `legacy_cust_cd`, sales_no...) và ngược lại |
| **変換ルール** | Mỗi dòng mapping có một test: so giá trị đích với **biểu thức kỳ vọng tính từ nguồn** |
| **コード変換** | Giá trị đích chỉ thuộc tập cho phép; phân bố mã ở đích = phân bố mã ở nguồn |
| **形式・型** | `typeof()`, `date(x) = x`, `GLOB`, không còn khoảng trắng đệm |
| **NULL** | NULL đúng chỗ (`''` → NULL), không NULL ở cột bắt buộc |
| **対象外** | Dữ liệu bị loại (xóa logic, hủy, NULL) **không** xuất hiện ở đích |
| **参照整合性** | FK giữa các bảng đích (sales_headers → customers...) |
| **合計** | Tổng tiền / tổng số lượng đích = nguồn (theo năm, chi nhánh...) |
| **業務ルール** | `total_amount = SUM(amount)`, `line_no` liên tục, 年度 → tháng đúng |

## Gợi ý: test "biểu thức kỳ vọng"

Không nên viết lại nguyên SQL biến đổi rồi so với chính nó. Nếu logic sai thì cả hai cùng sai. Hãy kiểm tra theo **cách khác**:

- **Đếm theo nhóm:** số khách `gender = 'M'` ở đích = số khách `sex_kbn = '1'` (chưa xóa) ở nguồn.
- **Chọn mẫu cụ thể:** 和暦 `'S64.01.05'` phải ra `'1989-01-05'`. Tự tra lịch, không dùng công thức.
- **Bất biến (不変条件):** `SUM(target_amount) / 1000` = tổng các ô không NULL ở nguồn.
- **Đối chiếu tổng:** `SUM(amount)` theo năm ở đích = `SUM(kingaku)` đã bỏ dấu phẩy ở nguồn.
