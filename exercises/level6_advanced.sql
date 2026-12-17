-- #####################################################################
--  LEVEL 6 — WINDOW FUNCTION, CTE, KIỂM TRA THEO NHÓM & THỜI GIAN
-- #####################################################################
--  Mục tiêu: các kiểm tra tổng hợp mà tester dữ liệu hay dùng trong
--  thực tế — đối chiếu theo tháng, theo khách, phát hiện lỗ hổng chuỗi,
--  áp dụng quy tắc "lấy bản ghi mới nhất", và báo cáo đối soát tổng.
--
--  Kỹ thuật chính:
--    WITH a AS (...), b AS (...)             → chia bài toán thành từng bước
--    ROW_NUMBER() / RANK() OVER (PARTITION BY ... ORDER BY ...)
--    FULL OUTER JOIN + COALESCE              → so sánh 2 phía khi cả 2 đều có thể thiếu
--    strftime('%Y-%m', date)                 → gom nhóm theo tháng
--
--  Chạy thử : python scripts/run_sql.py exercises/level6_advanced.sql --block 6.1
--  Chấm điểm: python scripts/check.py 6
-- #####################################################################


-- =====================================================================
-- @Q6.1  Đối chiếu số đơn theo tháng
-- ---------------------------------------------------------------------
-- Đề bài:
--   Đếm số đơn theo tháng ở nguồn (đơn không hủy) và ở đích, liệt kê
--   những tháng lệch nhau.
--     - Tháng nguồn : 7 ký tự đầu của order_date sau khi đổi '/' → '-'
--     - Tháng đích  : strftime('%Y-%m', order_date). Ngày không parse
--                     được sẽ cho NULL → nhóm NULL vẫn phải xuất hiện.
--     - diff = tgt_orders - src_orders; tháng không có ở một phía tính là 0.
-- Cột kết quả: month, src_orders, tgt_orders, diff
-- Gợi ý:
--   - 2 CTE (s, t) group theo tháng, rồi FULL OUTER JOIN (SQLite ≥ 3.39).
--   - NULL = NULL không đúng → nhóm NULL của t sẽ không JOIN được với s.
--     Đó là điều ta muốn.
--   - Tổng số đơn bằng nhau (Q1.3) nhưng phân bố theo tháng thì sao?
-- >>>

-- <<<


-- =====================================================================
-- @Q6.2  Lỗ hổng / trùng lặp trong line_no
-- ---------------------------------------------------------------------
-- Đề bài:
--   Trong mỗi đơn của order_items, line_no phải là dãy 1, 2, ..., n liên
--   tục và không trùng. Liệt kê order_no vi phạm (mỗi đơn 1 dòng).
-- Cột kết quả: order_no
-- Gợi ý:
--   - ROW_NUMBER() OVER (PARTITION BY order_no ORDER BY line_no) AS rn
--     → dãy đúng khi line_no = rn ở mọi dòng.
--   - Câu này KHÔNG cần đến bảng nguồn. Nó bắt được những lỗi nào trong
--     Q2.6/Q3.2, và bỏ sót lỗi nào? Vì sao?
-- >>>

-- <<<


-- =====================================================================
-- @Q6.3  Địa chỉ phải lấy từ đơn mới nhất
-- ---------------------------------------------------------------------
-- Đề bài:
--   Đặc tả: thông tin khách lấy từ đơn MỚI NHẤT của khách đó ở nguồn
--   (order_date lớn nhất; nếu bằng nhau thì order_no lớn nhất; tính cả
--   đơn bị hủy). Một số khách đã chuyển nhà nên địa chỉ khác nhau giữa
--   các đơn. Liệt kê khách có customers.address khác địa chỉ kỳ vọng.
-- Cột kết quả: customer_code, expected_address, actual_address
-- Gợi ý:
--   - ROW_NUMBER() OVER (PARTITION BY customer_code
--                        ORDER BY order_date DESC, order_no DESC) → lấy rn = 1
--   - order_date nguồn dạng 'YYYY/MM/DD' vẫn sắp xếp đúng theo chuỗi.
--   - Khách bị trùng ở đích: dòng nào đúng, dòng nào sai?
-- >>>

-- <<<


-- =====================================================================
-- @Q6.4  Đối chiếu theo từng khách hàng
-- ---------------------------------------------------------------------
-- Đề bài:
--   Với mỗi customer_code, so sánh:
--     - src_orders : số đơn không hủy ở nguồn
--     - tgt_orders : số đơn trong orders (theo orders.customer_code)
--     - src_amount : tổng line_amount nguồn (đơn không hủy)
--     - tgt_amount : tổng order_items.line_amount của các đơn trong orders
--   Phía nào không có thì tính 0. Liệt kê khách lệch số đơn HOẶC tổng tiền.
-- Cột kết quả: customer_code, src_orders, tgt_orders, src_amount, tgt_amount
-- Gợi ý:
--   - Phía đích: orders LEFT JOIN order_items rồi GROUP BY customer_code.
--     Dùng COUNT(DISTINCT order_no) vì JOIN nhân dòng.
--   - FULL OUTER JOIN để giữ cả mã chỉ có ở một phía.
--   - Dòng order_items mồ côi (không có header) có được tính vào tgt_amount không?
-- >>>

-- <<<


-- =====================================================================
-- @Q6.5  Thứ hạng sản phẩm bán chạy
-- ---------------------------------------------------------------------
-- Đề bài:
--   Xếp hạng sản phẩm theo tổng quantity (giảm dần) bằng RANK(), riêng
--   cho nguồn (đơn không hủy) và cho order_items.
--   Với các sản phẩm thuộc TOP 10 ở nguồn (src_rank <= 10), liệt kê sản
--   phẩm có thứ hạng hoặc tổng quantity ở đích khác với nguồn.
-- Cột kết quả: product_code, src_qty, tgt_qty, src_rank, tgt_rank
-- Gợi ý:
--   - RANK() OVER (ORDER BY SUM(quantity) DESC) dùng được ngay trong câu
--     có GROUP BY.
--   - SUM() bỏ qua NULL — dòng có quantity NULL ảnh hưởng thế nào?
--   - Một lỗi nhỏ ở 1 dòng có thể làm đổi thứ hạng của sản phẩm khác.
-- >>>

-- <<<


-- =====================================================================
-- @Q6.6  Báo cáo đối soát tổng (Reconciliation report)
-- ---------------------------------------------------------------------
-- Đề bài:
--   MỘT query trả về 4 dòng cho 4 bảng đích: customers, products,
--   orders, order_items. Mỗi dòng gồm:
--     src_count    = số khóa kỳ vọng từ nguồn (đã áp dụng quy tắc lọc)
--     tgt_count    = số DÒNG trong bảng đích
--     missing_keys = số khóa có ở nguồn mà không có ở đích
--     extra_keys   = số khóa (khác nhau) có ở đích mà không có ở nguồn
--     dup_keys     = số khóa xuất hiện > 1 lần ở đích
--   Khóa: customers → customer_code, products → product_code (nguồn là
--   src_product_master), orders → order_no, order_items → (order_no, line_no).
-- Cột kết quả: table_name, src_count, tgt_count, missing_keys, extra_keys, dup_keys
-- Gợi ý:
--   - Chuẩn hóa mọi bảng thành dạng (t, k):
--       WITH src AS (SELECT 'customers' AS t, customer_code AS k ... UNION ALL ...),
--            tgt AS (...)
--     Khóa phức hợp: order_no || '#' || line_no
--   - Sau đó dùng scalar subquery hoặc GROUP BY t.
--   - Đây là query bạn có thể đưa vào test spec làm "kiểm tra tổng quát".
-- >>>

-- <<<
