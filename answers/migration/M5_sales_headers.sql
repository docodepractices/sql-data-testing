-- ĐÁP ÁN M5 — sales_headers
INSERT INTO sales_headers (sales_no, sales_date, branch_code, customer_id, employee_code,
                           payment_method, total_amount)
WITH lines AS (                         -- Gộp 3 bảng theo năm; năm nằm ở TÊN BẢNG
    SELECT 2022 AS yr, * FROM old_sales_2022
    UNION ALL
    SELECT 2023, * FROM old_sales_2023
    UNION ALL
    SELECT 2024, * FROM old_sales_2024
),
hdr AS (                                -- Tách header: 1 dòng / phiếu
    SELECT yr, den_no, den_ymd, br_cd, cust_cd, staff_cd, pay_kbn,
           SUM(CAST(REPLACE(kingaku, ',', '') AS INTEGER)) AS total_amount
    FROM lines
    WHERE cancel_flg = '0'
    GROUP BY yr, den_no, den_ymd, br_cd, cust_cd, staff_cd, pay_kbn
)
SELECT
    yr || '-' || printf('%06d', den_no),            -- den_no đánh lại mỗi năm -> ghép năm
    substr(den_ymd, 1, 4) || '-' || substr(den_ymd, 5, 2) || '-' || substr(den_ymd, 7, 2),
    CASE br_cd WHEN '01' THEN 'TKY' WHEN '02' THEN 'OSK' WHEN '03' THEN 'FKO' END,
    CASE br_cd WHEN '01' THEN 'TKY' WHEN '02' THEN 'OSK' WHEN '03' THEN 'FKO' END || '-' || cust_cd,
    'E' || staff_cd,
    CASE pay_kbn WHEN '1' THEN 'CASH' WHEN '2' THEN 'CARD' WHEN '3' THEN 'BANK' END,
    total_amount
FROM hdr;
