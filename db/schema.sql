-- =====================================================================
--  SCHEMA: Dự án chuyển đổi dữ liệu bán hàng (データ移行プロジェクト)
-- =====================================================================
--  Hệ thống cũ (nguồn)  : src_order_lines, src_product_master
--  Hệ thống mới (đích)  : customers, products, orders, order_items
--
--  Lưu ý: bảng đích KHÔNG khai báo PRIMARY KEY / NOT NULL / FOREIGN KEY.
--  Đây là cố ý — giống môi trường staging thật, nơi ràng buộc chỉ nằm
--  trong tài liệu đặc tả (xem docs/mapping_spec.md) và tester phải tự
--  viết SQL để kiểm chứng.
-- =====================================================================

DROP TABLE IF EXISTS src_order_lines;
DROP TABLE IF EXISTS src_product_master;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS order_items;

-- ---------------------------------------------------------------------
-- NGUỒN 1: Dòng đơn hàng (chưa chuẩn hóa)
-- Mỗi dòng = 1 sản phẩm trong 1 đơn hàng, kèm lặp lại thông tin đơn,
-- khách hàng và sản phẩm.
-- ---------------------------------------------------------------------
CREATE TABLE src_order_lines (
    order_no        TEXT,     -- Mã đơn hàng, vd: ORD00001
    line_no         INTEGER,  -- Số thứ tự dòng trong đơn (1, 2, 3...)
    order_date      TEXT,     -- Ngày đặt hàng, định dạng 'YYYY/MM/DD'
    order_status    TEXT,     -- COMPLETED / SHIPPED / CANCELLED
    payment_method  TEXT,     -- Phương thức thanh toán
    customer_code   TEXT,     -- Mã khách hàng, vd: C0001
    customer_name   TEXT,     -- Họ tên (kanji)
    customer_kana   TEXT,     -- Họ tên (katakana)
    email           TEXT,     -- Có thể NULL
    phone           TEXT,
    postal_code     TEXT,     -- 〒 dạng 'NNN-NNNN'
    prefecture      TEXT,     -- 都道府県
    address         TEXT,     -- Địa chỉ sau tỉnh/thành
    product_code    TEXT,
    product_name    TEXT,
    category        TEXT,
    unit_price      INTEGER,  -- Đơn giá TẠI THỜI ĐIỂM đặt hàng (yên)
    quantity        INTEGER,
    discount_rate   REAL,     -- 0, 0.05, 0.1, 0.15, 0.2
    line_amount     INTEGER   -- Thành tiền (yên) đã làm tròn
);

-- ---------------------------------------------------------------------
-- NGUỒN 2: Danh mục sản phẩm (giá hiện hành)
-- ---------------------------------------------------------------------
CREATE TABLE src_product_master (
    product_code  TEXT,
    product_name  TEXT,
    category      TEXT,
    unit_price    INTEGER,    -- Giá hiện hành (có thể khác giá trong đơn cũ)
    is_active     INTEGER     -- 1 = đang bán, 0 = ngừng bán
);

-- ---------------------------------------------------------------------
-- ĐÍCH: các bảng đã chuẩn hóa
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_code  TEXT,      -- Khóa (theo đặc tả)
    customer_name  TEXT,
    customer_kana  TEXT,
    email          TEXT,
    phone          TEXT,
    postal_code    TEXT,
    prefecture     TEXT,
    address        TEXT
);

CREATE TABLE products (
    product_code  TEXT,       -- Khóa (theo đặc tả)
    product_name  TEXT,
    category      TEXT,
    unit_price    INTEGER,
    is_active     INTEGER
);

CREATE TABLE orders (
    order_no        TEXT,     -- Khóa (theo đặc tả)
    order_date      TEXT,     -- Định dạng 'YYYY-MM-DD'
    customer_code   TEXT,     -- FK -> customers
    order_status    TEXT,
    payment_method  TEXT,
    total_amount    INTEGER   -- Tổng thành tiền của đơn
);

CREATE TABLE order_items (
    order_no       TEXT,      -- Khóa (order_no, line_no); FK -> orders
    line_no        INTEGER,
    product_code   TEXT,      -- FK -> products
    quantity       INTEGER,
    unit_price     INTEGER,
    discount_rate  REAL,
    line_amount    INTEGER
);
