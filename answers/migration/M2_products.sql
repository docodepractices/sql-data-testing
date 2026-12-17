-- ĐÁP ÁN M2 — products
INSERT INTO products (product_code, product_name, category_l, category_m, unit_price,
                      tax_rate, is_discontinued, discontinued_on)
SELECT
    RTRIM(i.item_cd),
    RTRIM(i.item_name),
    l.cat_l_name,
    m.cat_m_name,
    CAST(REPLACE(i.price, ',', '') AS INTEGER),       -- '1,280' -> 1280
    CASE i.tax_kbn WHEN '1' THEN 0.10 WHEN '2' THEN 0.08 END,
    CASE WHEN i.sale_end_ymd = 0 THEN 0 ELSE 1 END,
    CASE WHEN i.sale_end_ymd = 0 THEN NULL
         ELSE substr(i.sale_end_ymd, 1, 4) || '-' || substr(i.sale_end_ymd, 5, 2) || '-' || substr(i.sale_end_ymd, 7, 2)
    END
FROM old_item i
JOIN old_m_category_l l ON l.cat_l_cd = i.cat_l_cd
JOIN old_m_category_m m ON m.cat_l_cd = i.cat_l_cd     -- 中分類 có khóa phức hợp (cat_l_cd, cat_m_cd)
                       AND m.cat_m_cd = i.cat_m_cd
WHERE i.del_flg = '0';
