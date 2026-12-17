-- ĐÁP ÁN LEVEL 4 — Khóa ngoại và tính toàn vẹn (参照整合性)

-- @Q4.1
SELECT o.order_no, o.customer_code
FROM orders o
LEFT JOIN customers c ON c.customer_code = o.customer_code
WHERE c.customer_code IS NULL;

-- @Q4.2
SELECT i.order_no, i.line_no
FROM order_items i
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.order_no = i.order_no);

-- @Q4.3
SELECT i.order_no, i.line_no, i.product_code
FROM order_items i
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.product_code = i.product_code);

-- @Q4.4
SELECT o.order_no
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.order_no = o.order_no);

-- @Q4.5
WITH s AS (
    SELECT order_no, SUM(line_amount) AS items_sum
    FROM order_items
    GROUP BY order_no
)
SELECT o.order_no, o.total_amount, s.items_sum
FROM orders o
JOIN s ON s.order_no = o.order_no
WHERE o.total_amount IS NOT s.items_sum;

-- @Q4.6
SELECT DISTINCT c.customer_code,
       CASE WHEN EXISTS (SELECT 1 FROM src_order_lines s
                         WHERE s.customer_code = c.customer_code
                           AND s.order_status <> 'CANCELLED')
            THEN 'MISSING_ORDERS'
            ELSE 'ONLY_CANCELLED'
       END AS reason
FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_code = c.customer_code);
