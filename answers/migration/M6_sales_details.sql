-- ĐÁP ÁN M6 — sales_details
INSERT INTO sales_details (sales_no, line_no, product_code, quantity, unit_price, amount)
WITH lines AS (
    SELECT 2022 AS yr, * FROM old_sales_2022
    UNION ALL
    SELECT 2023, * FROM old_sales_2023
    UNION ALL
    SELECT 2024, * FROM old_sales_2024
)
SELECT
    yr || '-' || printf('%06d', den_no),
    ROW_NUMBER() OVER (PARTITION BY yr, den_no ORDER BY gyo_no),   -- 10,30,40 -> 1,2,3
    RTRIM(item_cd),
    qty,
    CAST(REPLACE(tanka, ',', '') AS INTEGER),
    CAST(REPLACE(kingaku, ',', '') AS INTEGER)
FROM lines
WHERE cancel_flg = '0';
