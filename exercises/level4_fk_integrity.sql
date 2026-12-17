-- #####################################################################
--  LEVEL 4 — KHÓA NGOẠI VÀ TÍNH TOÀN VẸN (参照整合性チェック)
-- #####################################################################
--  Mục tiêu: kiểm tra quan hệ giữa các bảng đích:
--    orders.customer_code      → customers.customer_code
--    order_items.order_no      → orders.order_no
--    order_items.product_code  → products.product_code
--  và các quy tắc nghiệp vụ liên bảng (header = tổng chi tiết...).
--
--  Kỹ thuật chính:
--    LEFT JOIN cha ON ... WHERE cha.key IS NULL   → bản ghi con "mồ côi"
--    NOT EXISTS (SELECT 1 FROM ...)
--    So sánh header với SUM() của chi tiết
--
--  Chạy thử : python scripts/run_sql.py exercises/level4_fk_integrity.sql --block 4.1
--  Chấm điểm: python scripts/check.py 4
-- #####################################################################


-- =====================================================================
-- @Q4.1  Đơn hàng trỏ tới khách không tồn tại
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê đơn trong orders có customer_code không tồn tại trong customers.
-- Cột kết quả: order_no, customer_code
-- Gợi ý:
--   - Nhìn kỹ kết quả: có giá trị nào trông "giống" mã hợp lệ không?
-- >>>

-- <<<


-- =====================================================================
-- @Q4.2  Dòng chi tiết trỏ tới đơn không tồn tại
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê dòng order_items có order_no không tồn tại trong orders.
-- Cột kết quả: order_no, line_no
-- Gợi ý:
--   - Thử viết bằng NOT EXISTS thay vì LEFT JOIN.
--   - Đối chiếu với Q2.2 — chuyện gì đã xảy ra với đơn này trong ETL?
-- >>>

-- <<<


-- =====================================================================
-- @Q4.3  Dòng chi tiết trỏ tới sản phẩm không tồn tại
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê dòng order_items có product_code không tồn tại trong products.
-- Cột kết quả: order_no, line_no, product_code
-- >>>

-- <<<


-- =====================================================================
-- @Q4.4  Đơn hàng không có dòng chi tiết nào
-- ---------------------------------------------------------------------
-- Đề bài:
--   Mỗi đơn phải có ít nhất 1 dòng order_items. Liệt kê đơn vi phạm.
-- Cột kết quả: order_no
-- Gợi ý:
--   - Chiều ngược lại của Q4.2: cha không có con.
-- >>>

-- <<<


-- =====================================================================
-- @Q4.5  Tổng tiền header ≠ tổng chi tiết
-- ---------------------------------------------------------------------
-- Đề bài:
--   Với mỗi đơn CÓ dòng chi tiết, so sánh orders.total_amount với
--   SUM(order_items.line_amount) của đơn đó. Liệt kê đơn bị lệch,
--   giữ nguyên giá trị total_amount như đang lưu trong DB.
-- Cột kết quả: order_no, total_amount, items_sum
-- Gợi ý:
--   - Tính SUM theo order_no trong CTE trước, rồi JOIN với orders
--     (JOIN trực tiếp rồi GROUP BY cũng được nhưng dễ nhầm).
--   - Một đơn có total_amount trông "đúng" nhưng vẫn lệch — vì sao?
--   - Mỗi dòng lệch tương ứng với lỗi ở header hay ở chi tiết? Hãy thử
--     giải thích từng dòng bằng kết quả các câu trước.
-- >>>

-- <<<


-- =====================================================================
-- @Q4.6  Khách hàng không có đơn hàng nào
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê khách trong customers không có đơn nào trong orders, kèm lý do:
--     'ONLY_CANCELLED' : ở nguồn khách này chỉ có đơn bị hủy (hợp lệ)
--     'MISSING_ORDERS' : ở nguồn khách có đơn hợp lệ nhưng đích không có (lỗi)
-- Cột kết quả: customer_code, reason
-- Gợi ý:
--   - CASE WHEN EXISTS (SELECT 1 FROM src_order_lines ... ) THEN ... ELSE ... END
--   - Bài học: không phải "bất thường" nào cũng là lỗi — phải đối chiếu đặc tả.
-- >>>

-- <<<
