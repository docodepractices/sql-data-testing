-- ĐÁP ÁN LEVEL 3 — Trùng khóa và NULL (重複・NULLチェック)

-- @Q3.1
SELECT customer_code, COUNT(*) AS cnt
FROM customers
GROUP BY customer_code
HAVING COUNT(*) > 1;

-- @Q3.2
SELECT order_no, line_no, COUNT(*) AS cnt
FROM order_items
GROUP BY order_no, line_no
HAVING COUNT(*) > 1;

-- @Q3.3
SELECT customer_code, 'customer_code' AS column_name FROM customers WHERE customer_code IS NULL
UNION ALL SELECT customer_code, 'customer_name' FROM customers WHERE customer_name IS NULL
UNION ALL SELECT customer_code, 'customer_kana' FROM customers WHERE customer_kana IS NULL
UNION ALL SELECT customer_code, 'phone'         FROM customers WHERE phone IS NULL
UNION ALL SELECT customer_code, 'postal_code'   FROM customers WHERE postal_code IS NULL
UNION ALL SELECT customer_code, 'prefecture'    FROM customers WHERE prefecture IS NULL
UNION ALL SELECT customer_code, 'address'       FROM customers WHERE address IS NULL;

-- @Q3.4
SELECT order_no, 'order_no' AS column_name FROM orders WHERE order_no IS NULL
UNION ALL SELECT order_no, 'order_date'     FROM orders WHERE order_date IS NULL
UNION ALL SELECT order_no, 'customer_code'  FROM orders WHERE customer_code IS NULL
UNION ALL SELECT order_no, 'order_status'   FROM orders WHERE order_status IS NULL
UNION ALL SELECT order_no, 'payment_method' FROM orders WHERE payment_method IS NULL
UNION ALL SELECT order_no, 'total_amount'   FROM orders WHERE total_amount IS NULL;

-- @Q3.5
SELECT order_no, line_no, 'order_no' AS column_name FROM order_items WHERE order_no IS NULL
UNION ALL SELECT order_no, line_no, 'line_no'       FROM order_items WHERE line_no IS NULL
UNION ALL SELECT order_no, line_no, 'product_code'  FROM order_items WHERE product_code IS NULL
UNION ALL SELECT order_no, line_no, 'quantity'      FROM order_items WHERE quantity IS NULL
UNION ALL SELECT order_no, line_no, 'unit_price'    FROM order_items WHERE unit_price IS NULL
UNION ALL SELECT order_no, line_no, 'discount_rate' FROM order_items WHERE discount_rate IS NULL
UNION ALL SELECT order_no, line_no, 'line_amount'   FROM order_items WHERE line_amount IS NULL;

-- @Q3.6
WITH versions AS (SELECT DISTINCT * FROM customers)
SELECT c.customer_code,
       COUNT(*) AS row_count,
       (SELECT COUNT(*) FROM versions v WHERE v.customer_code = c.customer_code) AS distinct_versions
FROM customers c
GROUP BY c.customer_code
HAVING COUNT(*) > 1;

-- @Q3.7
SELECT customer_code
FROM customers
WHERE email IS NOT NULL AND TRIM(email) = '';
