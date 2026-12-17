-- ĐÁP ÁN M8 — inventory (unpivot 3 cột chi nhánh)
INSERT INTO inventory (product_code, branch_code, quantity, updated_on)
WITH s AS (                            -- chỉ sản phẩm được migrate (không bị xóa logic)
    SELECT st.*,
           substr(st.upd_ymd, 1, 4) || '-' || substr(st.upd_ymd, 5, 2) || '-' || substr(st.upd_ymd, 7, 2) AS upd
    FROM old_stock st
    JOIN old_item i ON i.item_cd = st.item_cd AND i.del_flg = '0'
)
SELECT RTRIM(item_cd), 'TKY', qty_tky, upd FROM s WHERE qty_tky IS NOT NULL
UNION ALL
SELECT RTRIM(item_cd), 'OSK', qty_osk, upd FROM s WHERE qty_osk IS NOT NULL
UNION ALL
SELECT RTRIM(item_cd), 'FKO', qty_fko, upd FROM s WHERE qty_fko IS NOT NULL;
