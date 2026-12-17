# 移行定義書 (Tài liệu mapping) — branches — VÍ DỤ MẪU

> Ví dụ đã điền đầy đủ cho bài khởi động M1. Dùng làm mẫu khi viết mapping cho M2–M8.

| Mục | Nội dung |
|---|---|
| Bảng đích (移行先テーブル) | `branches` |
| Bảng nguồn (移行元テーブル) | `old_m_branch` |
| Bài | M1 |
| Người viết (作成者) | (ví dụ mẫu) |
| Ngày (作成日) | 2026-12-17 |

## 1. Điều kiện trích xuất (抽出条件)

| Mục | Nội dung |
|---|---|
| Phạm vi (対象範囲) | `old_m_branch.del_flg = '0'` |
| Cách kết hợp bảng (結合条件) | Không có (chỉ 1 bảng) |
| Độ hạt (粒度) | 1 dòng `old_m_branch` = 1 dòng `branches` |
| Số dòng kỳ vọng (想定件数) | **3** — `SELECT COUNT(*) FROM old_m_branch WHERE del_flg = '0'` |

## 2. Mapping cột (項目マッピング)

| No | 移行元テーブル<br>Bảng nguồn | 移行元項目<br>Cột nguồn | 変換ルール<br>Quy tắc biến đổi | 移行先テーブル<br>Bảng đích | 移行先項目<br>Cột đích | 備考<br>Ghi chú |
|---|---|---|---|---|---|---|
| 1 | old_m_branch | br_cd | コード変換: xem bảng 3-1 | branches | branch_code | Khóa chính |
| 2 | old_m_branch | br_name | RTRIM: bỏ khoảng trắng nửa góc bên phải | branches | branch_name | Nguồn là CHAR(20) |
| 3 | old_m_branch | br_kbn | コード変換: xem bảng 3-2 | branches | branch_type | |
| 4 | old_m_branch | open_ymd | `YYYYMMDD` (INTEGER) → `'YYYY-MM-DD'` (TEXT) | branches | opened_on | |
| 5 | old_m_branch | tel | そのまま (giữ nguyên) | branches | phone | Nguồn đã có dấu gạch |
| — | old_m_branch | del_flg | Chỉ dùng làm điều kiện trích xuất | — | — | Không có cột đích |

## 3. Bảng chuyển mã (コード変換表)

**3-1. br_cd → branch_code**

| Giá trị cũ | Giá trị mới | Ghi chú |
|---|---|---|
| `01` | `TKY` | 東京本店 |
| `02` | `OSK` | 大阪支店 |
| `03` | `FKO` | 福岡支店 |
| `04` | — | 名古屋営業所: đã đóng (`del_flg = '1'`), không migrate |

**3-2. br_kbn → branch_type**

| Giá trị cũ | Giá trị mới |
|---|---|
| `1` | `本店` |
| `2` | `支店` |

## 4. Dữ liệu không migrate (移行対象外データ)

| Điều kiện | Số dòng | Lý do |
|---|---|---|
| `del_flg = '1'` | 1 (`04` 名古屋営業所) | Đã đóng cửa năm 2015, không có giao dịch trong phạm vi migrate (2022–2024) |

## 5. Vấn đề còn mở (課題・確認事項)

| # | Nội dung | Người hỏi | Trả lời |
|---|---|---|---|
| 1 | Nếu sau này có giao dịch cũ của `04` cần migrate, mã mới là gì? | Tester | Đã xác nhận: không có giao dịch của `04` trong `old_sales_2022`–`2024` → không cần mã mới |

---

### Từ mapping đến test case

Mỗi dòng mapping sinh ra **ít nhất một** test case:

| Dòng mapping | Test case gợi ý |
|---|---|
| Mục 1 (想定件数 = 3) | COUNT(*) của branches = 3 |
| No 1 + bảng 3-1 | Mọi `branch_code` thuộc `{'TKY','OSK','FKO'}`, không trùng, và đối chiếu ngược được với `br_cd` |
| No 2 | `branch_name` không có khoảng trắng cuối: `WHERE branch_name <> RTRIM(branch_name)` → 0 dòng |
| No 4 | `opened_on` là ngày hợp lệ: `WHERE date(opened_on) IS NOT opened_on` → 0 dòng |
| Mục 4 | Không có chi nhánh `04` / 名古屋 ở đích |
