-- ĐÁP ÁN LEVEL 5 — So sánh từng cột nguồn ↔ đích (項目単位の比較)

-- @Q5.1
WITH s AS (SELECT DISTINCT customer_code, customer_name FROM src_order_lines)
SELECT s.customer_code, s.customer_name AS src_name, c.customer_name AS tgt_name
FROM s
JOIN customers c ON c.customer_code = s.customer_code
WHERE c.customer_name IS NOT s.customer_name;   -- IS NOT: so sánh an toàn với NULL

-- @Q5.2
WITH s AS (SELECT DISTINCT customer_code, customer_name FROM src_order_lines)
SELECT s.customer_code, s.customer_name AS src_name, c.customer_name AS tgt_name
FROM s
JOIN customers c ON c.customer_code = s.customer_code
WHERE TRIM(c.customer_name, ' 　') IS NOT TRIM(s.customer_name, ' 　');  -- ' ' + '　'(全角)

-- @Q5.3
SELECT order_no, order_date
FROM orders
WHERE order_date IS NULL
   OR date(order_date) IS NULL          -- không parse được: '2024/05/12', '20241123'
   OR date(order_date) <> order_date;   -- parse được nhưng bị "chuẩn hóa": '2024-04-31' -> '2024-05-01'

-- @Q5.4
WITH s AS (SELECT DISTINCT order_no, REPLACE(order_date, '/', '-') AS src_date FROM src_order_lines)
SELECT o.order_no, s.src_date, o.order_date AS tgt_date
FROM orders o
JOIN s ON s.order_no = o.order_no
WHERE date(o.order_date) = o.order_date
  AND o.order_date <> s.src_date;

-- @Q5.5
WITH j AS (
    SELECT s.order_no, s.line_no,
           s.product_code  AS s_pc, t.product_code  AS t_pc,
           s.quantity      AS s_q,  t.quantity      AS t_q,
           s.unit_price    AS s_up, t.unit_price    AS t_up,
           s.discount_rate AS s_d,  t.discount_rate AS t_d,
           s.line_amount   AS s_a,  t.line_amount   AS t_a
    FROM src_order_lines s
    JOIN order_items t ON t.order_no = s.order_no AND t.line_no = s.line_no
)
SELECT order_no, line_no, 'product_code' AS column_name, s_pc AS src_value, t_pc AS tgt_value FROM j WHERE s_pc IS NOT t_pc
UNION ALL SELECT order_no, line_no, 'quantity',      s_q,  t_q  FROM j WHERE s_q  IS NOT t_q
UNION ALL SELECT order_no, line_no, 'unit_price',    s_up, t_up FROM j WHERE s_up IS NOT t_up
UNION ALL SELECT order_no, line_no, 'discount_rate', s_d,  t_d  FROM j WHERE s_d  IS NOT t_d
UNION ALL SELECT order_no, line_no, 'line_amount',   s_a,  t_a  FROM j WHERE s_a  IS NOT t_a;

-- @Q5.6
SELECT t.order_no, t.line_no, s.line_amount AS src_amount, t.line_amount AS tgt_amount
FROM order_items t
JOIN src_order_lines s ON s.order_no = t.order_no AND s.line_no = t.line_no
WHERE t.line_amount <> s.line_amount
  AND t.unit_price = s.unit_price
  AND t.line_amount = CAST(s.unit_price * s.quantity * (1 - s.discount_rate) AS INTEGER);

-- @Q5.7
SELECT customer_code, postal_code
FROM customers
WHERE postal_code NOT GLOB '[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]';

-- @Q5.8
SELECT 'orders' AS table_name, order_no AS row_key, 'total_amount' AS column_name, typeof(total_amount) AS stored_type
FROM orders WHERE typeof(total_amount) NOT IN ('integer', 'null')
UNION ALL
SELECT 'order_items', order_no || '-' || line_no, 'quantity', typeof(quantity)
FROM order_items WHERE typeof(quantity) NOT IN ('integer', 'null')
UNION ALL
SELECT 'order_items', order_no || '-' || line_no, 'unit_price', typeof(unit_price)
FROM order_items WHERE typeof(unit_price) NOT IN ('integer', 'null')
UNION ALL
SELECT 'order_items', order_no || '-' || line_no, 'discount_rate', typeof(discount_rate)
FROM order_items WHERE typeof(discount_rate) NOT IN ('real', 'null')
UNION ALL
SELECT 'order_items', order_no || '-' || line_no, 'line_amount', typeof(line_amount)
FROM order_items WHERE typeof(line_amount) NOT IN ('integer', 'null');
