-- ĐÁP ÁN LEVEL 6 — Window function, CTE, kiểm tra theo nhóm & thời gian

-- @Q6.1
WITH s AS (
    SELECT substr(REPLACE(order_date, '/', '-'), 1, 7) AS month,
           COUNT(DISTINCT order_no) AS src_orders
    FROM src_order_lines
    WHERE order_status <> 'CANCELLED'
    GROUP BY 1
),
t AS (
    SELECT strftime('%Y-%m', order_date) AS month, COUNT(*) AS tgt_orders
    FROM orders
    GROUP BY 1
)
SELECT COALESCE(s.month, t.month)                            AS month,
       COALESCE(s.src_orders, 0)                             AS src_orders,
       COALESCE(t.tgt_orders, 0)                             AS tgt_orders,
       COALESCE(t.tgt_orders, 0) - COALESCE(s.src_orders, 0) AS diff
FROM s
FULL OUTER JOIN t ON t.month = s.month
WHERE COALESCE(s.src_orders, 0) <> COALESCE(t.tgt_orders, 0);

-- @Q6.2
WITH r AS (
    SELECT order_no, line_no,
           ROW_NUMBER() OVER (PARTITION BY order_no ORDER BY line_no) AS rn
    FROM order_items
)
SELECT DISTINCT order_no
FROM r
WHERE line_no <> rn;

-- @Q6.3
WITH ranked AS (
    SELECT customer_code, address,
           ROW_NUMBER() OVER (PARTITION BY customer_code
                              ORDER BY order_date DESC, order_no DESC) AS rn
    FROM src_order_lines
),
latest AS (SELECT customer_code, address FROM ranked WHERE rn = 1)
SELECT l.customer_code, l.address AS expected_address, c.address AS actual_address
FROM latest l
JOIN customers c ON c.customer_code = l.customer_code
WHERE c.address IS NOT l.address;

-- @Q6.4
WITH s AS (
    SELECT customer_code,
           COUNT(DISTINCT order_no) AS src_orders,
           SUM(line_amount)         AS src_amount
    FROM src_order_lines
    WHERE order_status <> 'CANCELLED'
    GROUP BY customer_code
),
t AS (
    SELECT o.customer_code,
           COUNT(DISTINCT o.order_no) AS tgt_orders,
           SUM(i.line_amount)         AS tgt_amount
    FROM orders o
    LEFT JOIN order_items i ON i.order_no = o.order_no
    GROUP BY o.customer_code
)
SELECT COALESCE(s.customer_code, t.customer_code) AS customer_code,
       COALESCE(s.src_orders, 0) AS src_orders, COALESCE(t.tgt_orders, 0) AS tgt_orders,
       COALESCE(s.src_amount, 0) AS src_amount, COALESCE(t.tgt_amount, 0) AS tgt_amount
FROM s
FULL OUTER JOIN t ON t.customer_code = s.customer_code
WHERE COALESCE(s.src_orders, 0) <> COALESCE(t.tgt_orders, 0)
   OR COALESCE(s.src_amount, 0) <> COALESCE(t.tgt_amount, 0);

-- @Q6.5
WITH s AS (
    SELECT product_code, SUM(quantity) AS src_qty,
           RANK() OVER (ORDER BY SUM(quantity) DESC) AS src_rank
    FROM src_order_lines
    WHERE order_status <> 'CANCELLED'
    GROUP BY product_code
),
t AS (
    SELECT product_code, SUM(quantity) AS tgt_qty,
           RANK() OVER (ORDER BY SUM(quantity) DESC) AS tgt_rank
    FROM order_items
    GROUP BY product_code
)
SELECT s.product_code, s.src_qty, t.tgt_qty, s.src_rank, t.tgt_rank
FROM s
LEFT JOIN t ON t.product_code = s.product_code
WHERE s.src_rank <= 10
  AND (t.tgt_rank IS NOT s.src_rank OR t.tgt_qty IS NOT s.src_qty);

-- @Q6.6
WITH src AS (
    SELECT DISTINCT 'customers' AS t, customer_code AS k FROM src_order_lines
    UNION ALL
    SELECT DISTINCT 'products', product_code FROM src_product_master
    UNION ALL
    SELECT DISTINCT 'orders', order_no FROM src_order_lines WHERE order_status <> 'CANCELLED'
    UNION ALL
    SELECT DISTINCT 'order_items', order_no || '#' || line_no FROM src_order_lines WHERE order_status <> 'CANCELLED'
),
tgt AS (
    SELECT 'customers' AS t, customer_code AS k FROM customers
    UNION ALL SELECT 'products', product_code FROM products
    UNION ALL SELECT 'orders', order_no FROM orders
    UNION ALL SELECT 'order_items', order_no || '#' || line_no FROM order_items
),
tables AS (SELECT DISTINCT t FROM src)
SELECT x.t AS table_name,
       (SELECT COUNT(*) FROM src WHERE src.t = x.t) AS src_count,
       (SELECT COUNT(*) FROM tgt WHERE tgt.t = x.t) AS tgt_count,
       (SELECT COUNT(*) FROM src
         WHERE src.t = x.t
           AND NOT EXISTS (SELECT 1 FROM tgt WHERE tgt.t = src.t AND tgt.k = src.k)) AS missing_keys,
       (SELECT COUNT(DISTINCT k) FROM tgt
         WHERE tgt.t = x.t
           AND NOT EXISTS (SELECT 1 FROM src WHERE src.t = tgt.t AND src.k = tgt.k)) AS extra_keys,
       (SELECT COUNT(*) FROM (SELECT k FROM tgt WHERE tgt.t = x.t GROUP BY k HAVING COUNT(*) > 1)) AS dup_keys
FROM tables x;
