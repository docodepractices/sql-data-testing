-- ĐÁP ÁN M4 — customers
INSERT INTO customers (customer_id, branch_code, legacy_cust_cd, customer_name, customer_kana, gender,
                       birth_date, prefecture, address, phone, rank_name, registered_on)
WITH all_cust AS (                      -- Gộp 3 bảng cùng cấu trúc; chi nhánh nằm ở TÊN BẢNG
    SELECT 'TKY' AS branch_code, * FROM old_cust_tky
    UNION ALL
    SELECT 'OSK', * FROM old_cust_osk
    UNION ALL
    SELECT 'FKO', * FROM old_cust_fko
)
SELECT
    c.branch_code || '-' || c.cust_cd,  -- cust_cd trùng giữa các chi nhánh -> khóa mới
    c.branch_code,
    c.cust_cd,
    RTRIM(c.cust_name),
    RTRIM(c.cust_kana),
    CASE c.sex_kbn WHEN '1' THEN 'M' WHEN '2' THEN 'F' ELSE 'U' END,
    CASE WHEN c.birth_wareki = '' OR c.birth_wareki IS NULL THEN NULL
         ELSE printf('%04d', CASE substr(c.birth_wareki, 1, 1)
                                 WHEN 'S' THEN 1925 WHEN 'H' THEN 1988 WHEN 'R' THEN 2018 END
                             + CAST(substr(c.birth_wareki, 2, 2) AS INTEGER))
              || '-' || substr(c.birth_wareki, 5, 2) || '-' || substr(c.birth_wareki, 8, 2)
    END,
    p.pref_name,
    c.addr,
    CASE WHEN c.tel = '' OR c.tel IS NULL THEN NULL
         ELSE substr(c.tel, 1, 3) || '-' || substr(c.tel, 4, 4) || '-' || substr(c.tel, 8, 4)
    END,
    r.rank_name,
    substr(c.entry_ymd, 1, 4) || '-' || substr(c.entry_ymd, 5, 2) || '-' || substr(c.entry_ymd, 7, 2)
FROM all_cust c
JOIN old_m_pref p ON p.pref_cd = c.pref_cd
JOIN old_m_rank r ON r.rank_cd = c.rank_cd
WHERE c.del_flg = '0';
