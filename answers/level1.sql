-- ĐÁP ÁN LEVEL 1 — Đối chiếu số dòng và tổng (件数・合計照合)

-- @Q1.1
SELECT 'src_order_lines' AS table_name, COUNT(*) AS row_count FROM src_order_lines
UNION ALL SELECT 'src_product_master', COUNT(*) FROM src_product_master
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;

-- @Q1.2
SELECT
    (SELECT COUNT(DISTINCT customer_code) FROM src_order_lines) AS expected_count,
    (SELECT COUNT(*) FROM customers)                            AS actual_count;
-- Kết quả bằng nhau nhưng KHÔNG có nghĩa là đúng: thiếu 1 + trùng 1 bù trừ nhau (xem Q1.6, level 2, 3).

-- @Q1.3
SELECT
    (SELECT COUNT(DISTINCT order_no) FROM src_order_lines WHERE order_status <> 'CANCELLED') AS expected_count,
    (SELECT COUNT(*) FROM orders)                                                            AS actual_count;

-- @Q1.4
WITH e AS (SELECT COUNT(*) AS n FROM src_order_lines WHERE order_status <> 'CANCELLED'),
     a AS (SELECT COUNT(*) AS n FROM order_items)
SELECT e.n AS expected_count, a.n AS actual_count, a.n - e.n AS diff
FROM e, a;

-- @Q1.5
SELECT
    (SELECT SUM(line_amount)  FROM src_order_lines WHERE order_status <> 'CANCELLED') AS src_total,
    (SELECT SUM(line_amount)  FROM order_items)                                       AS items_total,
    (SELECT SUM(total_amount) FROM orders)                                            AS orders_total;
-- orders_total ra số thực (dạng 1234.0) vì có 1 giá trị TEXT trong total_amount -> SUM chuyển sang REAL.

-- @Q1.6
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customer_code) AS distinct_codes
FROM customers;
