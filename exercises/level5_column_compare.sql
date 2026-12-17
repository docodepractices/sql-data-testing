-- #####################################################################
--  LEVEL 5 — SO SÁNH TỪNG CỘT GIỮA NGUỒN VÀ ĐÍCH (項目単位の比較)
-- #####################################################################
--  Mục tiêu: khóa khớp chưa đủ — giá trị từng cột cũng phải đúng theo
--  quy tắc chuyển đổi (đổi định dạng ngày, làm tròn, giữ nguyên chuỗi...).
--
--  Kỹ thuật chính:
--    a IS NOT b           → so sánh "khác nhau" an toàn với NULL
--                           (a <> b sẽ ra NULL nếu một bên NULL → bị bỏ sót!)
--    TRIM(x, ' 　')        → xóa khoảng trắng nửa góc và TOÀN GÓC (全角)
--    date(x), strftime()  → kiểm tra / chuyển đổi ngày
--    GLOB '[0-9]...'      → kiểm tra định dạng
--    typeof(x)            → kiểm tra kiểu dữ liệu thực sự được lưu
--
--  Chạy thử : python scripts/run_sql.py exercises/level5_column_compare.sql --block 5.1
--  Chấm điểm: python scripts/check.py 5
-- #####################################################################


-- =====================================================================
-- @Q5.1  So sánh tên khách hàng (chính xác tuyệt đối)
-- ---------------------------------------------------------------------
-- Đề bài:
--   So sánh customer_name ở nguồn và đích theo customer_code. Liệt kê
--   mọi trường hợp khác nhau, KỂ CẢ khác do khoảng trắng hay NULL.
-- Cột kết quả: customer_code, src_name, tgt_name
-- Gợi ý:
--   - Lấy (DISTINCT customer_code, customer_name) từ nguồn trước.
--   - Dùng IS NOT thay vì <> để không bỏ sót NULL.
--   - Khách bị trùng ở đích sẽ JOIN ra 2 dòng — đó là hành vi đúng.
--   - run_sql.py in chuỗi có khoảng trắng đầu/cuối trong dấu nháy để dễ thấy.
-- >>>

-- <<<


-- =====================================================================
-- @Q5.2  So sánh tên khách hàng sau khi bỏ khoảng trắng hai đầu
-- ---------------------------------------------------------------------
-- Đề bài:
--   Giống Q5.1 nhưng bỏ qua khoảng trắng ở ĐẦU và CUỐI (cả khoảng trắng
--   thường ' ' lẫn khoảng trắng toàn góc '　' U+3000).
--   Những gì còn lại là khác biệt "thật sự".
-- Cột kết quả: customer_code, src_name, tgt_name  (giá trị gốc, chưa trim)
-- Gợi ý:
--   - TRIM(x) chỉ xóa ' '. Dùng TRIM(x, ' 　') — tham số thứ 2 là tập ký tự cần xóa.
--   - Nhìn thật kỹ từng chữ Hán trong kết quả.
-- >>>

-- <<<


-- =====================================================================
-- @Q5.3  Ngày sai định dạng hoặc không hợp lệ
-- ---------------------------------------------------------------------
-- Đề bài:
--   Đặc tả: orders.order_date phải là ngày HỢP LỆ dạng 'YYYY-MM-DD'.
--   Liệt kê đơn vi phạm.
-- Cột kết quả: order_no, order_date
-- Gợi ý:
--   - date('2024/05/12') trả về NULL (SQLite không hiểu định dạng này).
--   - date('2024-04-31') KHÔNG trả về NULL mà tự "chuẩn hóa" thành ngày
--     khác → so sánh date(x) với chính x.
-- >>>

-- <<<


-- =====================================================================
-- @Q5.4  Ngày đúng định dạng nhưng sai giá trị
-- ---------------------------------------------------------------------
-- Đề bài:
--   Chỉ xét các đơn có order_date đúng định dạng (không vi phạm Q5.3).
--   So với ngày ở nguồn (sau khi đổi 'YYYY/MM/DD' → 'YYYY-MM-DD'),
--   liệt kê đơn bị lệch.
-- Cột kết quả: order_no, src_date, tgt_date
--   (src_date ở dạng 'YYYY-MM-DD')
-- Gợi ý:
--   - REPLACE(order_date, '/', '-')
--   - Lệch bao nhiêu ngày? Lỗi kiểu này thường do nguyên nhân gì?
-- >>>

-- <<<


-- =====================================================================
-- @Q5.5  So sánh từng cột của order_items
-- ---------------------------------------------------------------------
-- Đề bài:
--   JOIN src_order_lines với order_items theo (order_no, line_no).
--   So sánh 5 cột: product_code, quantity, unit_price, discount_rate,
--   line_amount. Mỗi ô khác nhau → 1 dòng kết quả.
-- Cột kết quả: order_no, line_no, column_name, src_value, tgt_value
--   column_name là tên cột viết thường, vd 'unit_price'.
-- Gợi ý:
--   - CTE j = JOIN 2 bảng lấy đủ cặp cột, sau đó 5 câu SELECT ... FROM j
--     WHERE s_x IS NOT t_x nối bằng UNION ALL. Đây là "khuôn" so sánh cột
--     dùng được cho mọi bảng.
--   - Giá unit_price ở nguồn là giá TẠI THỜI ĐIỂM đặt hàng — đối chiếu
--     với src_product_master để hiểu lỗi.
-- >>>

-- <<<


-- =====================================================================
-- @Q5.6  Phát hiện lỗi làm tròn
-- ---------------------------------------------------------------------
-- Đề bài:
--   Tìm các dòng order_items mà:
--     - unit_price đích = unit_price nguồn, NHƯNG
--     - line_amount đích ≠ line_amount nguồn, VÀ
--     - line_amount đích = kết quả CẮT BỎ phần thập phân (truncate) của
--       unit_price × quantity × (1 - discount_rate) tính từ nguồn.
--   (Đặc tả yêu cầu làm tròn, ETL lại cắt bỏ.)
-- Cột kết quả: order_no, line_no, src_amount, tgt_amount
-- Gợi ý:
--   - CAST(x AS INTEGER) cắt bỏ phần thập phân; ROUND(x) làm tròn.
--   - Thử SELECT 1980 * 3 * (1 - 0.15) để thấy kết quả số thực.
-- >>>

-- <<<


-- =====================================================================
-- @Q5.7  Mã bưu điện sai định dạng
-- ---------------------------------------------------------------------
-- Đề bài:
--   Đặc tả: postal_code dạng 'NNN-NNNN' (chữ số nửa góc 0-9, gạch '-').
--   Liệt kê khách vi phạm (bỏ qua NULL).
-- Cột kết quả: customer_code, postal_code
-- Gợi ý:
--   - x NOT GLOB '[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'
--   - LIKE không phân biệt được chữ số, GLOB thì được.
--   - Một số giá trị nhìn bằng mắt thì "đúng" — hãy so length() và unicode().
-- >>>

-- <<<


-- =====================================================================
-- @Q5.8  Sai kiểu dữ liệu được lưu
-- ---------------------------------------------------------------------
-- Đề bài:
--   SQLite cho phép lưu chuỗi vào cột INTEGER/REAL nếu chuỗi không
--   chuyển được thành số. Kiểm tra các cột số sau (bỏ qua NULL):
--     orders.total_amount         → phải là 'integer'
--     order_items.quantity        → 'integer'
--     order_items.unit_price      → 'integer'
--     order_items.discount_rate   → 'real'
--     order_items.line_amount     → 'integer'
--   Với mỗi ô sai kiểu, trả về 1 dòng.
-- Cột kết quả: table_name, row_key, column_name, stored_type
--   row_key: orders → order_no;  order_items → order_no || '-' || line_no (vd 'ORD00001-2')
--   stored_type: giá trị của typeof()
-- Gợi ý:
--   - typeof(x) trả về 'integer', 'real', 'text', 'blob' hoặc 'null'.
--   - Liên hệ với kết quả lạ ở Q1.5 và Q4.5.
-- >>>

-- <<<
