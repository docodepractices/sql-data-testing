-- =====================================================================
--  HỆ THỐNG CŨ (旧販売管理システム) — 19 bảng
--  Chi tiết ý nghĩa cột và bảng mã: migration/docs/legacy_system.md
-- =====================================================================

-- ---------- Master tổ chức ----------
DROP TABLE IF EXISTS old_m_branch;
CREATE TABLE old_m_branch (       -- 支店マスタ
    br_cd     TEXT,               -- '01','02',...
    br_name   TEXT,               -- CHAR(20): đệm khoảng trắng bên phải
    br_kbn    TEXT,               -- 区分: '1' 本店 / '2' 支店
    open_ymd  INTEGER,            -- Ngày mở cửa YYYYMMDD
    tel       TEXT,
    del_flg   TEXT                -- '0' đang dùng / '1' đã xóa (論理削除)
);

DROP TABLE IF EXISTS old_m_section;
CREATE TABLE old_m_section (      -- 部署マスタ
    sec_cd    TEXT,
    sec_name  TEXT
);

DROP TABLE IF EXISTS old_staff;
CREATE TABLE old_staff (          -- 担当者マスタ
    staff_cd     TEXT,            -- '0001'...
    staff_name   TEXT,
    staff_kana   TEXT,
    br_cd        TEXT,
    sec_cd       TEXT,
    post_kbn     TEXT,            -- 役職区分 (xem bảng mã)
    hire_wareki  TEXT,            -- Ngày vào công ty, 和暦 'H30.04.01'
    retire_flg   TEXT             -- '0' đang làm / '1' đã nghỉ
);

-- ---------- Master khách hàng (mỗi chi nhánh 1 bảng) ----------
DROP TABLE IF EXISTS old_cust_tky;
DROP TABLE IF EXISTS old_cust_osk;
DROP TABLE IF EXISTS old_cust_fko;
CREATE TABLE old_cust_tky (       -- 顧客マスタ（東京）
    cust_cd       TEXT,           -- '00001'... (đánh số riêng trong từng chi nhánh)
    cust_name     TEXT,           -- CHAR(20)
    cust_kana     TEXT,           -- CHAR(20)
    sex_kbn       TEXT,           -- '1' nam / '2' nữ / '0' không rõ
    birth_wareki  TEXT,           -- 和暦 'S63.05.12', '' = không rõ
    pref_cd       TEXT,           -- → old_m_pref
    addr          TEXT,
    tel           TEXT,           -- 11 chữ số, không gạch; '' = không có
    rank_cd       TEXT,           -- → old_m_rank
    entry_ymd     INTEGER,        -- Ngày đăng ký YYYYMMDD
    del_flg       TEXT
);
CREATE TABLE old_cust_osk AS SELECT * FROM old_cust_tky WHERE 0;   -- 顧客マスタ（大阪）
CREATE TABLE old_cust_fko AS SELECT * FROM old_cust_tky WHERE 0;   -- 顧客マスタ（福岡）

DROP TABLE IF EXISTS old_m_pref;
CREATE TABLE old_m_pref (         -- 都道府県マスタ
    pref_cd    TEXT,
    pref_name  TEXT
);

DROP TABLE IF EXISTS old_m_rank;
CREATE TABLE old_m_rank (         -- 顧客ランクマスタ
    rank_cd    TEXT,
    rank_name  TEXT
);

-- ---------- Master sản phẩm ----------
DROP TABLE IF EXISTS old_item;
CREATE TABLE old_item (           -- 商品マスタ
    item_cd       TEXT,           -- CHAR(8): 'K1001   '
    item_name     TEXT,           -- CHAR(40)
    cat_l_cd      TEXT,           -- 大分類コード
    cat_m_cd      TEXT,           -- 中分類コード (duy nhất TRONG một 大分類)
    price         TEXT,           -- Giá bán hiện hành, chuỗi có dấu phẩy '1,280'
    tax_kbn       TEXT,           -- 税区分: '1' 標準 / '2' 軽減
    sale_end_ymd  INTEGER,        -- Ngày ngừng bán YYYYMMDD, 0 = vẫn đang bán
    del_flg       TEXT
);

DROP TABLE IF EXISTS old_m_category_l;
CREATE TABLE old_m_category_l (   -- 大分類マスタ
    cat_l_cd    TEXT,
    cat_l_name  TEXT
);

DROP TABLE IF EXISTS old_m_category_m;
CREATE TABLE old_m_category_m (   -- 中分類マスタ
    cat_l_cd    TEXT,
    cat_m_cd    TEXT,
    cat_m_name  TEXT
);

-- ---------- Giao dịch bán hàng (mỗi năm 1 bảng) ----------
DROP TABLE IF EXISTS old_sales_2022;
DROP TABLE IF EXISTS old_sales_2023;
DROP TABLE IF EXISTS old_sales_2024;
CREATE TABLE old_sales_2022 (     -- 売上明細（2022年）
    den_no      INTEGER,          -- 伝票番号: đánh lại từ 1 mỗi năm
    gyo_no      INTEGER,          -- 行番号: 10, 20, 30... (có thể bị nhảy số)
    den_ymd     INTEGER,          -- Ngày bán YYYYMMDD
    br_cd       TEXT,
    cust_cd     TEXT,             -- Mã khách CỦA CHI NHÁNH br_cd
    staff_cd    TEXT,
    pay_kbn     TEXT,             -- 支払区分
    item_cd     TEXT,             -- CHAR(8)
    qty         INTEGER,
    tanka       TEXT,             -- Đơn giá lúc bán, '1,280'
    kingaku     TEXT,             -- Thành tiền = qty × tanka, '2,560'
    cancel_flg  TEXT              -- '0' bình thường / '1' hủy (cả phiếu)
);
CREATE TABLE old_sales_2023 AS SELECT * FROM old_sales_2022 WHERE 0;
CREATE TABLE old_sales_2024 AS SELECT * FROM old_sales_2022 WHERE 0;

-- ---------- Bảng dạng "ngang" ----------
DROP TABLE IF EXISTS old_target_monthly;
CREATE TABLE old_target_monthly ( -- 月別売上目標
    staff_cd  TEXT,
    nendo     INTEGER,            -- 年度 (năm tài chính bắt đầu từ tháng 4)
    tgt_m01 INTEGER, tgt_m02 INTEGER, tgt_m03 INTEGER, tgt_m04 INTEGER,
    tgt_m05 INTEGER, tgt_m06 INTEGER, tgt_m07 INTEGER, tgt_m08 INTEGER,
    tgt_m09 INTEGER, tgt_m10 INTEGER, tgt_m11 INTEGER, tgt_m12 INTEGER
                                  -- Đơn vị: 千円. m01 = tháng thứ 1 của 年度
);

DROP TABLE IF EXISTS old_stock;
CREATE TABLE old_stock (          -- 在庫集計
    item_cd  TEXT,
    qty_tky  INTEGER,             -- Tồn kho tại 東京; NULL = chi nhánh không kinh doanh
    qty_osk  INTEGER,
    qty_fko  INTEGER,
    upd_ymd  INTEGER
);

-- ---------- Các bảng khác ----------
DROP TABLE IF EXISTS old_tmp_import_20190401;
CREATE TABLE old_tmp_import_20190401 (
    cust_cd   TEXT,
    cust_name TEXT,
    tel       TEXT,
    imp_ymd   INTEGER
);

DROP TABLE IF EXISTS old_sys_log;
CREATE TABLE old_sys_log (
    log_id   INTEGER,
    log_dt   TEXT,
    user_id  TEXT,
    func_id  TEXT,
    msg      TEXT
);

DROP TABLE IF EXISTS old_bak_item_2020;
CREATE TABLE old_bak_item_2020 AS SELECT * FROM old_item WHERE 0;
