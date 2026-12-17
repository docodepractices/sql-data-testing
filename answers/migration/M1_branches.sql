-- ĐÁP ÁN M1 — branches
INSERT INTO branches (branch_code, branch_name, branch_type, opened_on, phone)
SELECT
    CASE br_cd WHEN '01' THEN 'TKY' WHEN '02' THEN 'OSK' WHEN '03' THEN 'FKO' END,
    RTRIM(br_name),                                   -- CHAR(20) đệm khoảng trắng
    CASE br_kbn WHEN '1' THEN '本店' WHEN '2' THEN '支店' END,
    substr(open_ymd, 1, 4) || '-' || substr(open_ymd, 5, 2) || '-' || substr(open_ymd, 7, 2),
    tel
FROM old_m_branch
WHERE del_flg = '0';                                  -- 名古屋営業所 đã đóng cửa
