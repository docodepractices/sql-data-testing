-- #####################################################################
--  LEVEL 3 — TRÙNG KHÓA VÀ NULL (重複・NULLチェック)
-- #####################################################################
--  Mục tiêu: bảng đích không có PRIMARY KEY / NOT NULL ở mức DB, nên
--  tester phải tự kiểm tra tính duy nhất của khóa và cột bắt buộc.
--  Danh sách cột bắt buộc nằm trong docs/mapping_spec.md.
--
--  Kỹ thuật chính:
--    GROUP BY key HAVING COUNT(*) > 1
--    col IS NULL   (KHÔNG dùng col = NULL — luôn ra NULL, không bao giờ đúng)
--    UNION ALL để gộp kết quả kiểm tra nhiều cột
--
--  Chạy thử : python scripts/run_sql.py exercises/level3_duplicates_and_nulls.sql --block 3.1
--  Chấm điểm: python scripts/check.py 3
-- #####################################################################


-- =====================================================================
-- @Q3.1  Trùng khóa trong customers
-- ---------------------------------------------------------------------
-- Đề bài:
--   Liệt kê customer_code xuất hiện nhiều hơn 1 lần trong customers,
--   kèm số lần xuất hiện.
-- Cột kết quả: customer_code, cnt
-- Gợi ý:
--   - GROUP BY ... HAVING
-- >>>

-- <<<


-- =====================================================================
-- @Q3.2  Trùng khóa phức hợp trong order_items
-- ---------------------------------------------------------------------
-- Đề bài:
--   Khóa của order_items là (order_no, line_no). Liệt kê các khóa bị
--   trùng và số lần xuất hiện.
-- Cột kết quả: order_no, line_no, cnt
-- Gợi ý:
--   - GROUP BY nhiều cột.
-- >>>

-- <<<


-- =====================================================================
-- @Q3.3  NULL ở cột bắt buộc — customers
-- ---------------------------------------------------------------------
-- Đề bài:
--   Cột bắt buộc của customers: customer_code, customer_name,
--   customer_kana, phone, postal_code, prefecture, address.
--   (email KHÔNG bắt buộc.)
--   Với mỗi giá trị NULL ở cột bắt buộc, trả về 1 dòng gồm mã khách và
--   tên cột bị NULL (viết đúng tên cột, chữ thường).
-- Cột kết quả: customer_code, column_name
-- Gợi ý:
--   - SELECT customer_code, 'customer_name' FROM customers WHERE customer_name IS NULL
--     UNION ALL
--     SELECT customer_code, 'phone' FROM customers WHERE phone IS NULL
--     ...
-- >>>

-- <<<


-- =====================================================================
-- @Q3.4  NULL ở cột bắt buộc — orders
-- ---------------------------------------------------------------------
-- Đề bài:
--   Tất cả cột của orders đều bắt buộc: order_no, order_date,
--   customer_code, order_status, payment_method, total_amount.
--   Trả về mỗi giá trị NULL thành 1 dòng.
-- Cột kết quả: order_no, column_name
-- >>>

-- <<<


-- =====================================================================
-- @Q3.5  NULL ở cột bắt buộc — order_items
-- ---------------------------------------------------------------------
-- Đề bài:
--   Tất cả cột của order_items đều bắt buộc: order_no, line_no,
--   product_code, quantity, unit_price, discount_rate, line_amount.
-- Cột kết quả: order_no, line_no, column_name
-- Gợi ý:
--   - Sau khi tìm ra, kiểm tra thử: line_amount của dòng đó có NULL không?
--     Điều này nói gì về logic ETL?
-- >>>

-- <<<


-- =====================================================================
-- @Q3.6  Trùng hoàn toàn hay trùng khóa nhưng khác nội dung?
-- ---------------------------------------------------------------------
-- Đề bài:
--   Với mỗi customer_code bị trùng trong customers, trả về:
--     row_count         = số dòng có mã đó
--     distinct_versions = số phiên bản KHÁC NHAU (xét toàn bộ các cột)
--   distinct_versions = 1 → chỉ là load lặp; > 1 → dữ liệu mâu thuẫn.
-- Cột kết quả: customer_code, row_count, distinct_versions
-- Gợi ý:
--   - SELECT DISTINCT * FROM customers → các phiên bản khác nhau.
--   - Đếm số phiên bản theo customer_code rồi kết hợp với Q3.1.
-- >>>

-- <<<


-- =====================================================================
-- @Q3.7  NULL bị biến thành chuỗi rỗng
-- ---------------------------------------------------------------------
-- Đề bài:
--   Đặc tả: email NULL ở nguồn phải giữ NULL ở đích. Liệt kê khách có
--   email là chuỗi rỗng hoặc chỉ toàn khoảng trắng (không phải NULL).
-- Cột kết quả: customer_code
-- Gợi ý:
--   - '' IS NULL → false. Kiểm tra IS NULL sẽ bỏ sót các dòng này!
--   - TRIM(email) = ''
-- >>>

-- <<<
