-- #####################################################################
--  LEVEL 1 — ĐỐI CHIẾU SỐ DÒNG VÀ TỔNG (件数・合計照合)
-- #####################################################################
--  Mục tiêu: kỹ thuật kiểm tra "vĩ mô" đầu tiên sau mỗi lần migrate —
--  đếm số dòng và tổng tiền ở nguồn và đích rồi so sánh.
--
--  Trước khi làm, đọc docs/mapping_spec.md (quy tắc chuyển đổi).
--  Cách làm:
--    - Viết MỘT câu SELECT (được dùng WITH ...) giữa dòng ">>>" và "<<<".
--    - Trả về ĐÚNG các cột theo ĐÚNG thứ tự đề yêu cầu (tên cột không bị chấm).
--    - Thứ tự dòng không quan trọng.
--    - Chạy thử : python scripts/run_sql.py exercises/level1_count_and_sum.sql --block 1.1
--    - Chấm điểm: python scripts/check.py 1      (hoặc check.py 1.1)
-- #####################################################################


-- =====================================================================
-- @Q1.1  Đếm số dòng của tất cả các bảng
-- ---------------------------------------------------------------------
-- Đề bài:
--   Trả về số dòng của 6 bảng: src_order_lines, src_product_master,
--   customers, products, orders, order_items — mỗi bảng 1 dòng.
--   Cột table_name phải ghi đúng tên bảng như trên.
-- Cột kết quả: table_name, row_count
-- Gợi ý:
--   - Ghép nhiều câu SELECT COUNT(*) bằng UNION ALL.
--   - SELECT 'customers' AS table_name, COUNT(*) FROM customers
-- >>>
select 'src_order_lines' as table_name, count(*) as row_count from src_order_lines
union all select 'src_product_master', count(*) from src_product_master
union all select 'customers', count(*) from customers
union all select 'products', count(*) from products
union all select 'orders', count(*) from orders
union all select 'order_items', count(*) from order_items;
-- <<<


-- =====================================================================
-- @Q1.2  Số khách hàng: kỳ vọng vs thực tế
-- ---------------------------------------------------------------------
-- Đề bài:
--   Theo đặc tả, customers có 1 dòng cho mỗi customer_code xuất hiện
--   trong src_order_lines (kể cả khách chỉ có đơn bị hủy).
--   Tính số dòng kỳ vọng (từ nguồn) và số dòng thực tế (bảng customers).
-- Cột kết quả: expected_count, actual_count   (1 dòng)
-- Gợi ý:
--   - Nguồn lặp lại khách hàng ở mỗi dòng đơn → cần COUNT(DISTINCT ...).
--   - Có thể dùng 2 scalar subquery: SELECT (SELECT ...) AS a, (SELECT ...) AS b
--   - Suy nghĩ sau khi làm: nếu 2 số bằng nhau, đã đủ để kết luận PASS chưa?
-- >>>
select (select count(distinct customer_code) from src_order_lines) as expected_count, (select count(*) from customers) as actual_count;
-- <<<


-- =====================================================================
-- @Q1.3  Số đơn hàng: kỳ vọng vs thực tế
-- ---------------------------------------------------------------------
-- Đề bài:
--   Theo đặc tả, đơn có order_status = 'CANCELLED' KHÔNG được migrate.
--   Tính số đơn kỳ vọng từ nguồn và số dòng thực tế trong orders.
-- Cột kết quả: expected_count, actual_count   (1 dòng)
-- Gợi ý:
--   - Một đơn có nhiều dòng ở nguồn.
--   - Nhớ áp dụng điều kiện lọc của đặc tả trước khi đếm.
-- >>>
select (select count(distinct order_no) from src_order_lines where order_status != 'CANCELLED') as expected_count, (select count(*) from orders) as actual_count;
-- <<<


-- =====================================================================
-- @Q1.4  Số dòng chi tiết đơn hàng: kỳ vọng, thực tế và chênh lệch
-- ---------------------------------------------------------------------
-- Đề bài:
--   order_items có 1 dòng cho mỗi dòng nguồn thuộc đơn không bị hủy.
--   Trả về số kỳ vọng, số thực tế và diff = thực tế - kỳ vọng.
-- Cột kết quả: expected_count, actual_count, diff   (1 dòng)
-- Gợi ý:
--   - Dùng CTE: WITH e AS (...), a AS (...) SELECT ... FROM e, a
-- >>>
with e as (select count(*) as expected_count from src_order_lines where order_status <> 'CANCELLED'), a as (select count(*) as actual_count from order_items) select e.expected_count as expected_count, a.actual_count as actual_count, a.actual_count - e.expected_count as diff from a, e;
-- <<<


-- =====================================================================
-- @Q1.5  Đối chiếu tổng tiền
-- ---------------------------------------------------------------------
-- Đề bài:
--   Tính 3 con số:
--     src_total    = tổng line_amount ở nguồn (chỉ đơn không bị hủy)
--     items_total  = tổng line_amount trong order_items
--     orders_total = tổng total_amount trong orders
--   Ba con số này lẽ ra phải bằng nhau.
-- Cột kết quả: src_total, items_total, orders_total   (1 dòng)
-- Gợi ý:
--   - Quan sát kiểu dữ liệu của orders_total trong kết quả. Vì sao nó
--     khác hai cột còn lại? Thử: SELECT typeof(total_amount), COUNT(*)
--     FROM orders GROUP BY 1
-- >>>
with s as (select sum(line_amount) as src_total from src_order_lines where order_status <> 'CANCELLED'), i as (select sum (line_amount) as items_total from order_items), o as (select sum(total_amount) as orders_total from orders) select s.src_total, i.items_total, o.orders_total from s, i, o;
-- <<<


-- =====================================================================
-- @Q1.6  Số dòng vs số khóa duy nhất
-- ---------------------------------------------------------------------
-- Đề bài:
--   Với bảng customers, trả về tổng số dòng và số customer_code khác nhau.
-- Cột kết quả: total_rows, distinct_codes   (1 dòng)
-- Gợi ý:
--   - So sánh kết quả với Q1.2. Điều gì đang bị che giấu?
-- >>>
select count(*) as total_rows, count(distinct customer_code) as distinct_codes from customers;
-- <<<
