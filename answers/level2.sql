-- ĐÁP ÁN LEVEL 2 — Tìm dòng thiếu / thừa (欠損・余剰データ)

-- @Q2.1
SELECT customer_code FROM src_order_lines
EXCEPT
SELECT customer_code FROM customers;

-- @Q2.2
SELECT order_no FROM src_order_lines WHERE order_status <> 'CANCELLED'
EXCEPT
SELECT order_no FROM orders;

-- @Q2.3
SELECT o.order_no, s.order_status AS src_status
FROM orders o
LEFT JOIN (SELECT DISTINCT order_no, order_status FROM src_order_lines) s
       ON s.order_no = o.order_no
WHERE s.order_no IS NULL            -- hoàn toàn không có ở nguồn
   OR s.order_status = 'CANCELLED'; -- có ở nguồn nhưng lẽ ra bị loại

-- @Q2.4
SELECT order_no, line_no FROM src_order_lines WHERE order_status <> 'CANCELLED'
EXCEPT
SELECT order_no, line_no FROM order_items;

-- @Q2.5
SELECT p.product_code, p.product_name
FROM products p
LEFT JOIN src_product_master m ON m.product_code = p.product_code
WHERE m.product_code IS NULL;

-- @Q2.6
WITH src AS (SELECT order_no, line_no FROM src_order_lines WHERE order_status <> 'CANCELLED'),
     tgt AS (SELECT order_no, line_no FROM order_items)
SELECT order_no, line_no, 'MISSING_IN_TARGET' AS diff_type FROM (SELECT * FROM src EXCEPT SELECT * FROM tgt)
UNION ALL
SELECT order_no, line_no, 'EXTRA_IN_TARGET'              FROM (SELECT * FROM tgt EXCEPT SELECT * FROM src);
