# Danh sách lỗi đã cài (バグ一覧) — ⚠️ SPOILER

File này được sinh tự động bởi `answers/generator/generate_data.py`.

- Số dòng nguồn: 420 dòng đơn hàng / 220 đơn / 80 khách / 50 sản phẩm
- Đơn CANCELLED ở nguồn: 15 (trong đó 3 khách chỉ có đơn hủy: C0014, C0043, C0057)
- Khách đổi địa chỉ (hợp lệ, không phải lỗi): C0025, C0031, C0039, C0042, C0064
- Sản phẩm đổi giá từ 2024-04-01 (đơn trước ngày này dùng giá cũ — hợp lệ): P0002, P0005, P0007, P0008, P0030, P0035

| # | Bảng | Khóa | Loại lỗi | Mô tả |
|---|---|---|---|---|
| 1 | customers | C0052 | Thiếu dòng | Khách bị mất khi migrate; các đơn của khách thành FK mồ côi |
| 2 | customers | C0031 | Sai giá trị | Lấy địa chỉ từ đơn CŨ NHẤT thay vì mới nhất (khách đã chuyển nhà) |
| 3 | customers | C0039 | Sai giá trị | Lấy địa chỉ từ đơn CŨ NHẤT thay vì mới nhất (khách đã chuyển nhà) |
| 4 | customers | C0025 | Trùng khóa | 2 dòng cùng customer_code: 1 dòng địa chỉ mới, 1 dòng địa chỉ cũ (bù trừ với khách bị thiếu => tổng số dòng vẫn bằng nguồn) |
| 5 | customers | C0051 | Khoảng trắng thừa | Thừa khoảng trắng ASCII ở CUỐI customer_name |
| 6 | customers | C0049 | Khoảng trắng thừa | Thừa khoảng trắng ASCII ở CUỐI customer_name |
| 7 | customers | C0013 | Khoảng trắng thừa | Thừa khoảng trắng ASCII ở ĐẦU customer_name |
| 8 | customers | C0053 | Khoảng trắng thừa | Thừa khoảng trắng TOÀN GÓC (全角スペース) ở cuối customer_name — TRIM() mặc định không xóa |
| 9 | customers | C0040 | NULL cột bắt buộc | customer_name = NULL |
| 10 | customers | C0007 | Sai giá trị | Dị thể tự: 高橋 bị đổi thành 髙橋 (lỗi chuyển mã ký tự) |
| 11 | customers | C0046 | NULL cột bắt buộc | prefecture = NULL |
| 12 | customers | C0029 | Sai giá trị (NULL→'') | email nguồn là NULL nhưng đích lưu chuỗi rỗng '' |
| 13 | customers | C0061 | Sai giá trị (NULL→'') | email nguồn là NULL nhưng đích lưu chuỗi rỗng '' |
| 14 | customers | C0076 | Sai định dạng | postal_code mất dấu gạch: 'NNNNNNN' |
| 15 | customers | C0041 | Sai định dạng | postal_code mất dấu gạch: 'NNNNNNN' |
| 16 | customers | C0047 | Sai định dạng | postal_code dùng chữ số toàn góc (全角) |
| 17 | products | P0004 | Sai giá trị | unit_price sai (gõ nhầm chữ số): 1580 → 1850 |
| 18 | products | P0031 | NULL cột bắt buộc | category = NULL |
| 19 | products | P0028 | Khoảng trắng thừa | product_name thừa khoảng trắng cuối |
| 20 | products | P9001 | Thừa dòng | Dữ liệu test còn sót lại, không có trong master |
| 21 | orders | ORD00031 | FK không tồn tại | customer_code C0052 không có trong customers (do khách bị thiếu) |
| 22 | orders | ORD00166 | FK không tồn tại | customer_code C0052 không có trong customers (do khách bị thiếu) |
| 23 | orders | ORD00176 | FK không tồn tại | customer_code C0052 không có trong customers (do khách bị thiếu) |
| 24 | orders | ORD00194 | FK không tồn tại | customer_code C0052 không có trong customers (do khách bị thiếu) |
| 25 | orders | ORD00012 | Thiếu dòng | Header đơn bị mất, nhưng 2 dòng chi tiết vẫn được load → order_items mồ côi. Bù trừ với đơn hủy bị migrate nhầm => số dòng orders vẫn bằng nguồn |
| 26 | orders | ORD00149 | Thừa dòng | Đơn CANCELLED bị migrate nhầm (đặc tả: loại bỏ đơn hủy); không có dòng chi tiết |
| 27 | orders | ORD00219 | Sai định dạng ngày | order_date còn dạng 'YYYY/MM/DD' (chưa chuyển đổi) |
| 28 | orders | ORD00108 | Sai định dạng ngày | order_date còn dạng 'YYYY/MM/DD' (chưa chuyển đổi) |
| 29 | orders | ORD00212 | Sai định dạng ngày | order_date dạng 'YYYYMMDD' |
| 30 | orders | ORD00067 | Ngày không hợp lệ | order_date là ngày 31 của tháng chỉ có 30 ngày |
| 31 | orders | ORD00135 | Sai giá trị | order_date lệch -1 ngày (lỗi múi giờ UTC) → nhảy sang tháng trước |
| 32 | orders | ORD00146 | Sai giá trị | order_date lệch -1 ngày (lỗi múi giờ UTC) |
| 33 | orders | ORD00170 | FK không tồn tại | customer_code gõ nhầm số 0 thành chữ O: CO024 |
| 34 | orders | ORD00046 | Sai kiểu dữ liệu | total_amount lưu dạng TEXT có dấu phẩy: '7,532' |
| 35 | orders | ORD00022 | Sai giá trị | total_amount lớn hơn tổng chi tiết 1000 yên (lỗi ở header) |
| 36 | orders | ORD00099 | NULL cột bắt buộc | order_status = NULL |
| 37 | order_items | ORD00012#1 | FK không tồn tại | order_no không có trong orders (header bị thiếu) |
| 38 | order_items | ORD00012#2 | FK không tồn tại | order_no không có trong orders (header bị thiếu) |
| 39 | order_items | ORD00010#1 | Thiếu dòng | Thiếu dòng chi tiết số 1 (tạo lỗ hổng line_no) |
| 40 | order_items | ORD00184#2 | Thiếu dòng | Thiếu dòng chi tiết ở giữa (tạo lỗ hổng line_no) |
| 41 | order_items | ORD00179#2 | Thiếu dòng | Thiếu dòng chi tiết cuối cùng (không tạo lỗ hổng) |
| 42 | order_items | ORD00025#4 | Trùng khóa | Dòng bị load 2 lần (trùng hoàn toàn) |
| 43 | order_items | ORD00188#5 | Thừa dòng | Dòng không có ở nguồn (line_no nối tiếp nên không tạo lỗ hổng) |
| 44 | order_items | ORD00094#1 | FK không tồn tại | product_code P0999 không có trong products |
| 45 | order_items | ORD00141#1 | Lỗi làm tròn | line_amount bị cắt bỏ phần thập phân (956.8 → 956, đúng là 957) |
| 46 | order_items | ORD00059#1 | Lỗi làm tròn | line_amount bị cắt bỏ phần thập phân (278.80 → 278, đúng là 279) |
| 47 | order_items | ORD00220#1 | Lỗi làm tròn | line_amount bị cắt bỏ phần thập phân (1612.8 → 1612, đúng là 1613) |
| 48 | order_items | ORD00153#2 | Lỗi làm tròn | line_amount bị cắt bỏ phần thập phân (712.8 → 712, đúng là 713) |
| 49 | order_items | ORD00016#1 | Sai giá trị | unit_price lấy giá master hiện hành (798) thay vì giá lúc đặt hàng (698); line_amount tính lại theo giá sai |
| 50 | order_items | ORD00017#3 | Sai giá trị | unit_price lấy giá master hiện hành (1980) thay vì giá lúc đặt hàng (1880); line_amount tính lại theo giá sai |
| 51 | order_items | ORD00122#2 | NULL cột bắt buộc | quantity = NULL (line_amount vẫn giữ giá trị) |
| 52 | order_items | ORD00214#1 | Sai kiểu dữ liệu | discount_rate lưu TEXT '10%' thay vì số 0.1 |

## Các trường hợp lỗi bù trừ (số dòng vẫn khớp)

- **customers**: thiếu `C0052` + trùng `C0025` → COUNT(*) = số khách nguồn.
- **orders**: thiếu `ORD00012` + thừa đơn hủy `ORD00149` → COUNT(*) = số đơn hợp lệ ở nguồn.
- **order_items**: thiếu 3, trùng 1, thừa 1 → chỉ lệch -1, che giấu 5 lỗi.
