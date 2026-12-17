# ĐÁP ÁN — Tài liệu mapping M2–M8 (移行定義書)

> M1 xem ví dụ mẫu `migration/mapping/M1_branches_mapping.md`.
> Đây là **một** cách viết tham khảo. Mapping của bạn có thể khác về câu chữ, miễn là người khác đọc vào viết lại được SQL và test case.

Số dòng kỳ vọng (想定件数) đã kiểm chứng trên dữ liệu:

| Bài | Bảng đích | 想定件数 | Cách tính |
|---|---|---|---|
| M1 | branches | 3 | 4 − 1 (del_flg) |
| M2 | products | 46 | 50 − 4 (del_flg) |
| M3 | employees | 24 | 24 (lấy tất cả) |
| M4 | customers | 198 | (80 + 70 + 60) − 12 (del_flg) |
| M5 | sales_headers | 375 | (120 + 130 + 140) phiếu − 15 phiếu hủy |
| M6 | sales_details | 742 | (235 + 270 + 269) dòng − 32 dòng thuộc phiếu hủy |
| M7 | sales_targets | 402 | 35 dòng × 12 tháng − 18 ô NULL |
| M8 | inventory | 114 | 46 sản phẩm × 3 chi nhánh − 24 ô NULL |

---

## M2 — products

抽出条件: `old_item.del_flg = '0'`. 結合: `old_m_category_l` ON `cat_l_cd`; `old_m_category_m` ON `cat_l_cd` **AND** `cat_m_cd`. 粒度: 1:1.

| No | 移行元テーブル | 移行元項目 | 変換ルール | 移行先テーブル | 移行先項目 | 備考 |
|---|---|---|---|---|---|---|
| 1 | old_item | item_cd | RTRIM | products | product_code | PK |
| 2 | old_item | item_name | RTRIM | products | product_name | |
| 3 | old_m_category_l | cat_l_name | Tra master (結合キー: cat_l_cd) | products | category_l | |
| 4 | old_m_category_m | cat_m_name | Tra master (結合キー: cat_l_cd + cat_m_cd) | products | category_m | Khóa phức hợp |
| 5 | old_item | price | Bỏ `,` → INTEGER | products | unit_price | Giá hiện hành |
| 6 | old_item | tax_kbn | `'1'`→0.10, `'2'`→0.08 | products | tax_rate | REAL |
| 7 | old_item | sale_end_ymd | `0`→0, khác 0→1 | products | is_discontinued | |
| 8 | old_item | sale_end_ymd | `0`→NULL, khác→`'YYYY-MM-DD'` | products | discontinued_on | |

## M3 — employees

抽出条件: tất cả. 結合: `old_m_section` ON `sec_cd`. 粒度: 1:1.

| No | 移行元テーブル | 移行元項目 | 変換ルール | 移行先テーブル | 移行先項目 | 備考 |
|---|---|---|---|---|---|---|
| 1 | old_staff | staff_cd | `'E'` + staff_cd | employees | employee_code | PK |
| 2 | old_staff | staff_name | そのまま | employees | employee_name | |
| 3 | old_staff | staff_kana | そのまま | employees | employee_kana | |
| 4 | old_staff | br_cd | コード変換 `01/02/03`→`TKY/OSK/FKO` | employees | branch_code | |
| 5 | old_m_section | sec_name | Tra master (sec_cd) | employees | section_name | |
| 6 | old_staff | post_kbn | `1`一般 `2`主任 `3`課長 `4`部長 | employees | position | |
| 7 | old_staff | hire_wareki | 和暦→西暦: S=1925+yy, H=1988+yy, R=2018+yy → `'YYYY-MM-DD'` | employees | hired_on | |
| 8 | old_staff | retire_flg | `'0'`→1, `'1'`→0 | employees | is_active | Đảo nghĩa |

## M4 — customers

抽出条件: `del_flg = '0'` ở cả 3 bảng. 結合: `UNION ALL` 3 bảng + `old_m_pref` ON `pref_cd` + `old_m_rank` ON `rank_cd`. 粒度: 1:1.

| No | 移行元テーブル | 移行元項目 | 変換ルール | 移行先テーブル | 移行先項目 | 備考 |
|---|---|---|---|---|---|---|
| 1 | old_cust_tky/osk/fko | (tên bảng), cust_cd | `<mã chi nhánh>-<cust_cd>` | customers | customer_id | PK mới |
| 2 | old_cust_tky/osk/fko | (tên bảng) | 固定値: `_tky`→`TKY`, `_osk`→`OSK`, `_fko`→`FKO` | customers | branch_code | Không có cột nguồn |
| 3 | 〃 | cust_cd | そのまま | customers | legacy_cust_cd | Truy vết |
| 4 | 〃 | cust_name | RTRIM (giữ 全角スペース giữa họ tên) | customers | customer_name | |
| 5 | 〃 | cust_kana | RTRIM | customers | customer_kana | |
| 6 | 〃 | sex_kbn | `1`→M, `2`→F, khác→U | customers | gender | |
| 7 | 〃 | birth_wareki | `''`→NULL; 和暦→西暦 | customers | birth_date | |
| 8 | old_m_pref | pref_name | Tra master (pref_cd) | customers | prefecture | |
| 9 | 〃 | addr | そのまま | customers | address | |
| 10 | 〃 | tel | `''`→NULL; `NNNNNNNNNNN`→`NNN-NNNN-NNNN` | customers | phone | |
| 11 | old_m_rank | rank_name | Tra master (rank_cd) | customers | rank_name | |
| 12 | 〃 | entry_ymd | `YYYYMMDD`→`'YYYY-MM-DD'` | customers | registered_on | |

## M5 — sales_headers

抽出条件: `cancel_flg = '0'`. 結合: `UNION ALL` 3 năm. 粒度: **N:1** (nhiều dòng nguồn → 1 phiếu), `GROUP BY` năm + den_no.

| No | 移行元テーブル | 移行元項目 | 変換ルール | 移行先テーブル | 移行先項目 | 備考 |
|---|---|---|---|---|---|---|
| 1 | old_sales_YYYY | (tên bảng), den_no | `YYYY-` + den_no 6 chữ số | sales_headers | sales_no | PK mới |
| 2 | 〃 | den_ymd | `YYYYMMDD`→`'YYYY-MM-DD'` | sales_headers | sales_date | |
| 3 | 〃 | br_cd | コード変換 | sales_headers | branch_code | |
| 4 | 〃 | br_cd, cust_cd | `<mã chi nhánh mới>-<cust_cd>` | sales_headers | customer_id | FK → customers |
| 5 | 〃 | staff_cd | `'E'` + staff_cd | sales_headers | employee_code | FK → employees |
| 6 | 〃 | pay_kbn | `1`CASH `2`CARD `3`BANK | sales_headers | payment_method | |
| 7 | 〃 | kingaku | Bỏ `,` → INTEGER, SUM theo phiếu | sales_headers | total_amount | |

## M6 — sales_details

抽出条件: `cancel_flg = '0'`. 粒度: 1:1.

| No | 移行元テーブル | 移行元項目 | 変換ルール | 移行先テーブル | 移行先項目 | 備考 |
|---|---|---|---|---|---|---|
| 1 | old_sales_YYYY | (tên bảng), den_no | Như M5 | sales_details | sales_no | PK (1/2) |
| 2 | 〃 | gyo_no | 採番: `ROW_NUMBER()` theo gyo_no trong phiếu | sales_details | line_no | PK (2/2) |
| 3 | 〃 | item_cd | RTRIM | sales_details | product_code | FK → products |
| 4 | 〃 | qty | そのまま | sales_details | quantity | |
| 5 | 〃 | tanka | Bỏ `,` → INTEGER | sales_details | unit_price | Giá lúc bán |
| 6 | 〃 | kingaku | Bỏ `,` → INTEGER | sales_details | amount | |

## M7 — sales_targets

抽出条件: ô tháng `IS NOT NULL`. 粒度: **1:N** (1 dòng nguồn → tối đa 12 dòng đích).

| No | 移行元テーブル | 移行元項目 | 変換ルール | 移行先テーブル | 移行先項目 | 備考 |
|---|---|---|---|---|---|---|
| 1 | old_target_monthly | staff_cd | `'E'` + staff_cd | sales_targets | employee_code | PK (1/2) |
| 2 | old_target_monthly | nendo, (tên cột tgt_mNN) | Unpivot. NN=01..09 → `nendo-(NN+3)`; NN=10..12 → `(nendo+1)-(NN−9)` | sales_targets | target_month | PK (2/2) |
| 3 | old_target_monthly | tgt_m01 … tgt_m12 | Giá trị của cột tương ứng × 1000 | sales_targets | target_amount | NULL → không tạo dòng; 0 → giữ |

## M8 — inventory

抽出条件: `old_item.del_flg = '0'` (JOIN theo item_cd) và ô số lượng `IS NOT NULL`. 粒度: **1:N** (tối đa 3).

| No | 移行元テーブル | 移行元項目 | 変換ルール | 移行先テーブル | 移行先項目 | 備考 |
|---|---|---|---|---|---|---|
| 1 | old_stock | item_cd | RTRIM | inventory | product_code | PK (1/2) |
| 2 | old_stock | (tên cột qty_xxx) | Unpivot: `qty_tky`→TKY, `qty_osk`→OSK, `qty_fko`→FKO | inventory | branch_code | PK (2/2) |
| 3 | old_stock | qty_tky / qty_osk / qty_fko | Giá trị cột tương ứng | inventory | quantity | NULL → không tạo dòng |
| 4 | old_stock | upd_ymd | `YYYYMMDD`→`'YYYY-MM-DD'` | inventory | updated_on | |
