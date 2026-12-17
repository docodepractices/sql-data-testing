-- =====================================================================
--  HỆ THỐNG MỚI (新システム) — 8 bảng đích
--  Quy tắc chi tiết của từng cột nằm trong migration/exercises/Mx_*.sql
-- =====================================================================

DROP TABLE IF EXISTS branches;
CREATE TABLE branches (
    branch_code   TEXT,      -- PK: 'TKY' / 'OSK' / 'FKO'
    branch_name   TEXT,
    branch_type   TEXT,      -- '本店' / '支店'
    opened_on     TEXT,      -- 'YYYY-MM-DD'
    phone         TEXT
);

DROP TABLE IF EXISTS products;
CREATE TABLE products (
    product_code     TEXT,     -- PK
    product_name     TEXT,
    category_l       TEXT,     -- Tên 大分類
    category_m       TEXT,     -- Tên 中分類
    unit_price       INTEGER,
    tax_rate         REAL,     -- 0.10 / 0.08
    is_discontinued  INTEGER,  -- 0 / 1
    discontinued_on  TEXT      -- 'YYYY-MM-DD' hoặc NULL
);

DROP TABLE IF EXISTS employees;
CREATE TABLE employees (
    employee_code  TEXT,       -- PK: 'E0001'
    employee_name  TEXT,
    employee_kana  TEXT,
    branch_code    TEXT,       -- FK → branches
    section_name   TEXT,
    position       TEXT,
    hired_on       TEXT,       -- 'YYYY-MM-DD'
    is_active      INTEGER     -- 1 đang làm / 0 đã nghỉ
);

DROP TABLE IF EXISTS customers;
CREATE TABLE customers (
    customer_id     TEXT,      -- PK: 'TKY-00001'
    branch_code     TEXT,      -- FK → branches
    legacy_cust_cd  TEXT,      -- Mã khách ở hệ thống cũ (để truy vết)
    customer_name   TEXT,
    customer_kana   TEXT,
    gender          TEXT,      -- 'M' / 'F' / 'U'
    birth_date      TEXT,      -- 'YYYY-MM-DD' hoặc NULL
    prefecture      TEXT,      -- Tên tỉnh/thành
    address         TEXT,
    phone           TEXT,      -- 'NNN-NNNN-NNNN' hoặc NULL
    rank_name       TEXT,
    registered_on   TEXT       -- 'YYYY-MM-DD'
);

DROP TABLE IF EXISTS sales_headers;
CREATE TABLE sales_headers (
    sales_no        TEXT,      -- PK: 'YYYY-NNNNNN'
    sales_date      TEXT,      -- 'YYYY-MM-DD'
    branch_code     TEXT,      -- FK → branches
    customer_id     TEXT,      -- FK → customers
    employee_code   TEXT,      -- FK → employees
    payment_method  TEXT,      -- 'CASH' / 'CARD' / 'BANK'
    total_amount    INTEGER
);

DROP TABLE IF EXISTS sales_details;
CREATE TABLE sales_details (
    sales_no      TEXT,        -- PK (sales_no, line_no); FK → sales_headers
    line_no       INTEGER,     -- 1, 2, 3...
    product_code  TEXT,        -- FK → products
    quantity      INTEGER,
    unit_price    INTEGER,
    amount        INTEGER
);

DROP TABLE IF EXISTS sales_targets;
CREATE TABLE sales_targets (
    employee_code  TEXT,       -- PK (employee_code, target_month); FK → employees
    target_month   TEXT,       -- 'YYYY-MM' (tháng dương lịch)
    target_amount  INTEGER     -- Đơn vị: yên
);

DROP TABLE IF EXISTS inventory;
CREATE TABLE inventory (
    product_code  TEXT,        -- PK (product_code, branch_code)
    branch_code   TEXT,
    quantity      INTEGER,
    updated_on    TEXT         -- 'YYYY-MM-DD'
);
