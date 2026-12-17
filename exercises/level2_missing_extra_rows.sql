-- #####################################################################
--  LEVEL 2 — TÌM DÒNG THIẾU / THỪA (欠損・余剰データ)
-- #####################################################################
--  Mục tiêu: số dòng bằng nhau chưa chắc dữ liệu đúng. Cần so sánh theo
--  KHÓA để biết chính xác dòng nào thiếu (có ở nguồn, không có ở đích)
--  và dòng nào thừa (có ở đích, không có ở nguồn).
--
--  Kỹ thuật chính:
--    A EXCEPT B                        → dòng có trong A mà không có trong B
--    A LEFT JOIN B ... WHERE B.k IS NULL → giống EXCEPT nhưng lấy thêm cột khác
--    NOT EXISTS (SELECT 1 FROM B WHERE ...)
--
--  Chạy thử : python scripts/run_sql.py exercises/level2_missing_extra_rows.sql --block 2.1
--  Chấm điểm: python scripts/check.py 2
-- #####################################################################


-- =====================================================================
-- @Q2.1  Khách hàng bị thiếu
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê customer_code có trong src_order_lines nhưng không có trong
--   customers.
-- Cột kết quả: customer_code
-- Gợi ý:
--   - EXCEPT tự loại trùng, không cần DISTINCT.
-- >>>

-- <<<


-- =====================================================================
-- @Q2.2  Đơn hàng bị thiếu
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê order_no của các đơn KHÔNG bị hủy ở nguồn nhưng không có
--   trong orders.
-- Cột kết quả: order_no
-- Gợi ý:
--   - Lọc order_status ở vế nguồn trước khi EXCEPT.
-- >>>

-- <<<


-- =====================================================================
-- @Q2.3  Đơn hàng thừa (không lẽ ra phải có ở đích)
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê các đơn trong orders mà:
--     (a) hoàn toàn không có ở nguồn, HOẶC
--     (b) có ở nguồn nhưng order_status nguồn là 'CANCELLED'.
--   Kèm trạng thái ở nguồn (NULL nếu không có ở nguồn).
-- Cột kết quả: order_no, src_status
-- Gợi ý:
--   - Nguồn có nhiều dòng/đơn → JOIN thẳng sẽ nhân dòng. Hãy JOIN với
--     (SELECT DISTINCT order_no, order_status FROM src_order_lines).
--   - LEFT JOIN để giữ được cả trường hợp (a).
--   - Câu này kết hợp với Q2.2 giải thích kết quả "bằng nhau" ở Q1.3.
-- >>>

-- <<<


-- =====================================================================
-- @Q2.4  Dòng chi tiết bị thiếu
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê (order_no, line_no) có ở nguồn (đơn không bị hủy) nhưng
--   không có trong order_items.
-- Cột kết quả: order_no, line_no
-- Gợi ý:
--   - EXCEPT so sánh theo cả bộ cột → khóa phức hợp vẫn dùng được.
-- >>>

-- <<<


-- =====================================================================
-- @Q2.5  Sản phẩm thừa
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê sản phẩm có trong products nhưng không có trong
--   src_product_master, kèm tên sản phẩm ở đích.
-- Cột kết quả: product_code, product_name
-- Gợi ý:
--   - Cần lấy thêm cột không phải khóa → LEFT JOIN ... IS NULL tiện hơn
--     EXCEPT. (Vì sao EXCEPT trên cả 2 cột sẽ cho kết quả sai?)
-- >>>

-- <<<


-- =====================================================================
-- @Q2.6  Báo cáo chênh lệch 2 chiều cho order_items
-- ---------------------------------------------------------------------
-- Đề bài:
--   Trong MỘT query, liệt kê mọi khóa (order_no, line_no) bị lệch giữa
--   nguồn hợp lệ (đơn không hủy) và order_items, kèm loại chênh lệch:
--     'MISSING_IN_TARGET' : có ở nguồn, không có ở đích
--     'EXTRA_IN_TARGET'   : có ở đích, không có ở nguồn
-- Cột kết quả: order_no, line_no, diff_type
-- Gợi ý:
--   - WITH src AS (...), tgt AS (...)
--     SELECT ..., 'MISSING_IN_TARGET' FROM (src EXCEPT tgt)
--     UNION ALL
--     SELECT ..., 'EXTRA_IN_TARGET'   FROM (tgt EXCEPT src)
--   - So với Q1.4: chênh lệch số dòng là -1, nhưng có bao nhiêu khóa lệch?
-- >>>

-- <<<
