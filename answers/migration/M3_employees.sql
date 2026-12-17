-- ĐÁP ÁN M3 — employees
INSERT INTO employees (employee_code, employee_name, employee_kana, branch_code, section_name,
                       position, hired_on, is_active)
SELECT
    'E' || s.staff_cd,
    s.staff_name,
    s.staff_kana,
    CASE s.br_cd WHEN '01' THEN 'TKY' WHEN '02' THEN 'OSK' WHEN '03' THEN 'FKO' END,
    sec.sec_name,
    CASE s.post_kbn WHEN '1' THEN '一般' WHEN '2' THEN '主任' WHEN '3' THEN '課長' WHEN '4' THEN '部長' END,
    -- 和暦 'H30.04.01' -> '2018-04-01'
    printf('%04d', CASE substr(s.hire_wareki, 1, 1)
                       WHEN 'S' THEN 1925 WHEN 'H' THEN 1988 WHEN 'R' THEN 2018 END
                   + CAST(substr(s.hire_wareki, 2, 2) AS INTEGER))
        || '-' || substr(s.hire_wareki, 5, 2) || '-' || substr(s.hire_wareki, 8, 2),
    CASE s.retire_flg WHEN '0' THEN 1 ELSE 0 END
FROM old_staff s
JOIN old_m_section sec ON sec.sec_cd = s.sec_cd;
