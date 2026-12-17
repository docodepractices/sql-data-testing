# Tài liệu hệ thống cũ (旧販売管理システム 設計資料)

> Tài liệu được bàn giao từ người vận hành hệ thống cũ. Giống ngoài thực tế, **tài liệu không đầy đủ**: có bảng chỉ có tên, không có mô tả.
> Khi tài liệu không đủ, hãy **dùng SQL khảo sát dữ liệu** để tự kết luận (bài M0).

## 1. Bối cảnh

- Công ty bán lẻ có các chi nhánh: 東京本店 (`01`), 大阪支店 (`02`), 福岡支店 (`03`). 名古屋営業所 (`04`) đã đóng cửa năm 2015.
- Hệ thống cũ chạy từ 1998, được mở rộng chắp vá:
  - Mỗi chi nhánh có **bảng khách hàng riêng** và tự đánh mã khách từ `00001`, nên **mã khách có thể trùng giữa các chi nhánh**.
  - Bảng doanh số được **tạo mới mỗi năm** (`old_sales_YYYY`). Số phiếu `den_no` **đánh lại từ 1** mỗi năm.
- Phạm vi chuyển đổi: dữ liệu doanh số từ 2022 đến 2024.

## 2. Đặc điểm kỹ thuật chung (hệ thống cũ)

| Đặc điểm | Mô tả |
|---|---|
| Cột `CHAR(n)` | Hệ thống cũ dùng kiểu độ dài cố định nên giá trị được **đệm khoảng trắng nửa góc bên phải** cho đủ `n` ký tự. Áp dụng cho: `br_name`, `item_cd`, `item_name`, `cust_name`, `cust_kana`. |
| Xóa logic (論理削除) | Không xóa dòng mà đặt `del_flg = '1'`. |
| Ngày dạng số | `INTEGER` dạng `YYYYMMDD`, ví dụ `20230415`. Riêng `sale_end_ymd = 0` nghĩa là **không có ngày**. |
| Ngày 和暦 | `TEXT` dạng `<niên hiệu><năm 2 chữ số>.<MM>.<DD>`, ví dụ `H30.04.01`. Niên hiệu: `S` 昭和 (năm 1 = 1926), `H` 平成 (năm 1 = 1989), `R` 令和 (năm 1 = 2019). Chuỗi rỗng `''` nghĩa là **không rõ**. |
| Số tiền dạng chuỗi | `TEXT` có dấu phẩy phân cách hàng nghìn, ví dụ `'1,280'`, `'12,800'`. |
| Mã dạng số | Lưu bằng `TEXT` có số 0 ở đầu: `'01'`, `'0001'`. |

## 3. Danh sách bảng (テーブル一覧)

| # | Bảng | Tên tiếng Nhật | Mô tả |
|---|---|---|---|
| 1 | `old_m_branch` | 支店マスタ | Chi nhánh |
| 2 | `old_m_section` | 部署マスタ | Phòng ban |
| 3 | `old_staff` | 担当者マスタ | Nhân viên |
| 4 | `old_cust_tky` | 顧客マスタ（東京） | Khách hàng của 東京本店 |
| 5 | `old_cust_osk` | 顧客マスタ（大阪） | Khách hàng của 大阪支店 |
| 6 | `old_cust_fko` | 顧客マスタ（福岡） | Khách hàng của 福岡支店 |
| 7 | `old_m_pref` | 都道府県マスタ | Mã tỉnh/thành |
| 8 | `old_m_rank` | 顧客ランクマスタ | Hạng khách hàng |
| 9 | `old_item` | 商品マスタ | Sản phẩm |
| 10 | `old_m_category_l` | 大分類マスタ | Nhóm sản phẩm lớn |
| 11 | `old_m_category_m` | 中分類マスタ | Nhóm sản phẩm vừa |
| 12 | `old_sales_2022` | 売上明細（2022年） | Doanh số năm 2022 |
| 13 | `old_sales_2023` | 売上明細（2023年） | Doanh số năm 2023 |
| 14 | `old_sales_2024` | 売上明細（2024年） | Doanh số năm 2024 |
| 15 | `old_target_monthly` | 月別売上目標 | Chỉ tiêu doanh số theo tháng |
| 16 | `old_stock` | 在庫集計 | Tồn kho theo chi nhánh |
| 17 | `old_tmp_import_20190401` | — | (không có tài liệu) |
| 18 | `old_sys_log` | — | (không có tài liệu) |
| 19 | `old_bak_item_2020` | — | (không có tài liệu) |

Định nghĩa cột chi tiết: xem comment trong [`db/legacy_schema.sql`](../db/legacy_schema.sql).

## 4. Ghi chú theo bảng

### old_staff
- `staff_cd` là mã duy nhất trên toàn công ty (không trùng giữa các chi nhánh).
- Nhân viên đã nghỉ vẫn được giữ lại (`retire_flg = '1'`) vì có liên kết với dữ liệu doanh số cũ.

### old_cust_tky / old_cust_osk / old_cust_fko
- Ba bảng có **cấu trúc giống hệt nhau**. Bảng **không có cột chi nhánh**: chi nhánh được xác định bằng **tên bảng**.
- Cùng một người có thể đăng ký ở nhiều chi nhánh. Hệ thống mới **chưa gộp** những trường hợp này, mỗi bản ghi chi nhánh là một khách riêng.

### old_item / old_m_category_l / old_m_category_m
- 中分類 có mã `cat_m_cd` **chỉ duy nhất trong cùng một 大分類**. Ví dụ `('3','02')` là 紙製品 của 日用品, còn `('4','02')` là 紙製品 của 文具. Khóa của 中分類 là `(cat_l_cd, cat_m_cd)`.
- `price` là **giá hiện hành**. Giá có thể đã thay đổi theo thời gian, nên giá trong phiếu bán cũ có thể khác.

### old_sales_YYYY
- Mỗi dòng là 1 sản phẩm trong 1 phiếu bán (伝票). Thông tin phiếu (`den_ymd`, `br_cd`, `cust_cd`, `staff_cd`, `pay_kbn`, `cancel_flg`) **lặp lại** ở mọi dòng của phiếu.
- `cust_cd` là mã khách **trong bảng khách của chi nhánh `br_cd`**.
- `gyo_no` tăng theo bước 10 (10, 20, 30...). Khi một dòng bị xóa trên màn hình cũ thì số bị bỏ trống, **không đánh lại**.
- `tanka` là đơn giá **tại thời điểm bán**. `kingaku = qty × tanka`.
- `cancel_flg = '1'` nghĩa là **cả phiếu** bị hủy.
- Thứ tự dòng trong bảng **không** đảm bảo theo số phiếu.

### old_target_monthly
- Một dòng ứng với một nhân viên × một 年度. Năm tài chính của công ty bắt đầu từ **tháng 4**: `tgt_m01` là tháng 4, `tgt_m09` là tháng 12, `tgt_m10` đến `tgt_m12` là tháng 1 đến tháng 3 **của năm sau**.
- Đơn vị là **千円** (nghìn yên).
- `NULL` nghĩa là chưa đặt chỉ tiêu (ví dụ nhân viên chưa vào công ty). `0` nghĩa là chỉ tiêu bằng 0 (ví dụ nghỉ phép dài ngày).

### old_stock
- Một dòng ứng với một sản phẩm. Ba cột `qty_tky`, `qty_osk`, `qty_fko` là tồn kho của từng chi nhánh.
- `NULL` nghĩa là chi nhánh **không kinh doanh** sản phẩm đó. `0` nghĩa là có kinh doanh nhưng đang hết hàng.

## 5. Bảng mã (コード表)

| Bảng.cột | Giá trị | Ý nghĩa |
|---|---|---|
| `old_m_branch.br_kbn` | `1` / `2` | 本店 / 支店 |
| `*.del_flg` | `0` / `1` | Đang dùng / Đã xóa logic |
| `old_staff.post_kbn` (役職区分) | `1` / `2` / `3` / `4` | 一般 / 主任 / 課長 / 部長 |
| `old_staff.retire_flg` | `0` / `1` | Đang làm việc / Đã nghỉ |
| `old_cust_*.sex_kbn` | `1` / `2` / `0` | Nam / Nữ / Không rõ |
| `old_item.tax_kbn` | `1` / `2` | 標準税率 10% / 軽減税率 8% |
| `old_sales_*.pay_kbn` | `1` / `2` / `3` | 現金 / クレジットカード / 銀行振込 |
| `old_sales_*.cancel_flg` | `0` / `1` | Bình thường / Đã hủy |
