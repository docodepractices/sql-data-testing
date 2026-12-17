-- ĐÁP ÁN M7 — sales_targets (unpivot 12 cột tháng)
INSERT INTO sales_targets (employee_code, target_month, target_amount)
WITH m(n) AS (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12)),
u AS (
    SELECT t.staff_cd, t.nendo, m.n,
           CASE m.n WHEN 1 THEN t.tgt_m01 WHEN 2 THEN t.tgt_m02 WHEN 3 THEN t.tgt_m03
                    WHEN 4 THEN t.tgt_m04 WHEN 5 THEN t.tgt_m05 WHEN 6 THEN t.tgt_m06
                    WHEN 7 THEN t.tgt_m07 WHEN 8 THEN t.tgt_m08 WHEN 9 THEN t.tgt_m09
                    WHEN 10 THEN t.tgt_m10 WHEN 11 THEN t.tgt_m11 WHEN 12 THEN t.tgt_m12 END AS v
    FROM old_target_monthly t
    CROSS JOIN m
)
SELECT
    'E' || staff_cd,
    -- 年度: m01 = tháng 4 của năm nendo ... m10..m12 = tháng 1..3 của năm nendo + 1
    printf('%04d-%02d', nendo + CASE WHEN n >= 10 THEN 1 ELSE 0 END, (n + 2) % 12 + 1),
    v * 1000                                                -- 千円 -> 円
FROM u
WHERE v IS NOT NULL;                                        -- NULL = chưa đặt chỉ tiêu; 0 vẫn giữ
