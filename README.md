# SQL Data Testing — Luyện kỹ năng kiểm thử dữ liệu ETL / Data Migration

Dự án mô phỏng một đợt **chuyển đổi dữ liệu (データ移行)** từ hệ thống bán hàng cũ sang hệ thống mới.
Bảng đích **có lỗi** được cài sẵn. Nhiệm vụ của bạn là dùng SQL để tìm ra lỗi, giống công việc của một tester dữ liệu.

- Không cần cài server: dùng **SQLite**, script **Python chỉ dùng thư viện chuẩn**.
- 6 level, 39 câu bài tập, có **tự chấm** và gợi ý khi làm sai.
- Có template **test spec** (テスト仕様書) với tên cột tiếng Nhật.
- **Phần 6, luyện tự làm migration:** từ hệ thống cũ 19 bảng sang hệ thống mới 8 bảng. Bạn tự viết mapping (移行定義書), SQL biến đổi và test case. Xem [migration/README.md](migration/README.md).

---

## 1. Cài đặt

Yêu cầu: **Python 3.9 trở lên** (SQLite đi kèm Python phải từ **3.39** để dùng `FULL OUTER JOIN` ở level 6).

```powershell
cd sql-data-testing
python --version
python -c "import sqlite3; print(sqlite3.sqlite_version)"
python scripts/init_db.py
```

Kết quả mong đợi:

```
Đã tạo db\practice.db  (SQLite 3.xx.x)
  src_order_lines        420 dòng
  src_product_master      50 dòng
  customers               80 dòng
  ...
```

> Làm hỏng dữ liệu khi thử nghiệm? Chạy lại `python scripts/init_db.py` — database được tạo mới hoàn toàn từ `db/seed.sql`.

---

## 2. Cấu trúc thư mục

```
sql-data-testing/
├── README.md
├── docs/mapping_spec.md       ← ĐẶC TẢ CHUYỂN ĐỔI — đọc đầu tiên
├── db/
│   ├── schema.sql             ← định nghĩa bảng
│   ├── seed.sql               ← dữ liệu (sinh tự động, đừng sửa tay)
│   └── practice.db            ← database (tạo bởi init_db.py)
├── scripts/
│   ├── init_db.py             ← tạo lại database
│   ├── run_sql.py             ← chạy SQL, in kết quả dạng bảng
│   └── check.py               ← tự chấm bài
├── exercises/                 ← BÀI TẬP — bạn viết query ở đây
│   ├── level1_count_and_sum.sql
│   ├── ...
│   └── level6_advanced.sql
├── test_specs/                ← test spec: template, ví dụ mẫu, khung để tự viết
├── migration/                 ← PHẦN 6: luyện biến đổi dữ liệu (có README riêng)
└── answers/                   ← ⚠️ ĐÁP ÁN — đừng mở trước khi làm
```

---

## 3. Dữ liệu

```
NGUỒN (hệ thống cũ)                          ĐÍCH (hệ thống mới)
src_order_lines      ── tách & chuẩn hóa ──►  customers / orders / order_items
  (1 dòng = 1 SP trong đơn, kèm lặp
   thông tin đơn + khách + sản phẩm)
src_product_master   ─────────────────────►  products
```

- Tên, địa chỉ tiếng Nhật; ngày đặt hàng trong năm 2024; số tiền tính bằng yên.
- **Nguồn được coi là đúng.** Bảng đích được ETL tạo ra và có thể có lỗi.
- Quy tắc chuyển đổi (lọc đơn hủy, định dạng ngày, làm tròn, cột bắt buộc...) nằm trong [docs/mapping_spec.md](docs/mapping_spec.md).
  Mọi "kết quả mong đợi" đều suy ra từ tài liệu này.

Xem nhanh dữ liệu:

```powershell
python scripts/run_sql.py -q "SELECT * FROM src_order_lines LIMIT 5"
python scripts/run_sql.py -q "SELECT * FROM customers LIMIT 5"
```

---

## 4. Cách làm bài

### Bước 1 — Đọc đề

Mỗi file trong `exercises/` là một level. Mỗi câu có dạng:

```sql
-- =====================================================================
-- @Q2.1  Khách hàng bị thiếu
-- ---------------------------------------------------------------------
-- Đề bài: ...
-- Cột kết quả: customer_code
-- Gợi ý: ...
-- >>>

-- <<<
```

### Bước 2 — Viết query vào giữa `-- >>>` và `-- <<<`

Quy tắc:

- Chỉ viết **một câu lệnh** `SELECT`. Được dùng `WITH ... SELECT`. Có hoặc không có `;` ở cuối đều được.
- Trả về **đúng số cột theo đúng thứ tự** đề yêu cầu. Tên cột không bị chấm.
- **Thứ tự dòng không quan trọng**, nên không cần `ORDER BY`.
- **Không sửa** các dòng `-- @Qx.y`, `-- >>>`, `-- <<<` vì script chấm dựa vào chúng.

### Bước 3 — Chạy thử

```powershell
# Chạy riêng bài làm của câu 2.1
python scripts/run_sql.py exercises/level2_missing_extra_rows.sql --block 2.1

# Thử nhanh một câu SQL bất kỳ
python scripts/run_sql.py -q "SELECT typeof(total_amount), COUNT(*) FROM orders GROUP BY 1"

# Chạy một file .sql tùy ý (nhiều câu lệnh)
python scripts/run_sql.py nhap.sql --max 200
```

`run_sql.py` in chuỗi có khoảng trắng ở đầu hoặc cuối kèm dấu nháy, ví dụ `'佐藤　太郎 '`, để bạn dễ phát hiện.

### Bước 4 — Chấm điểm

```powershell
python scripts/check.py            # chấm tất cả
python scripts/check.py 2          # chấm level 2
python scripts/check.py 2.1        # chấm riêng câu 2.1
python scripts/check.py 2 --diff   # khi sai: in dòng thiếu/thừa (lộ một phần đáp án)
```

Ví dụ kết quả:

```
===== Level 2: level2_missing_extra_rows.sql =====
✅ Q2.1  Đúng (1 dòng)
❌ Q2.2  Sai
     • Số dòng: mong đợi 1, bạn trả về 15 → thiếu 0 dòng, thừa 14 dòng
     💡 Gợi ý: Nhớ lọc order_status <> 'CANCELLED' ở vế nguồn; ...
⏳ Q2.3  Chưa làm
💥 Q2.4  Lỗi SQL: near "SELEC": syntax error
```

Khi chấm, database được mở ở chế độ **chỉ đọc**.

### Bước 5 — Viết test spec

Sau mỗi vài level, chuyển các query của bạn thành test case trong `test_specs/`:

| File | Nội dung |
|---|---|
| `TEMPLATE.md` / `TEMPLATE.csv` | Khung trống. Bản CSV mở được bằng Excel và không lỗi font tiếng Nhật. |
| `customers_spec.md` | **Ví dụ mẫu đã điền đầy đủ** (11 TC, có 実績 và 判定). |
| `products_spec.md`, `orders_spec.md`, `order_items_spec.md` | Khung có sẵn vài mục gợi ý để bạn tự viết. |

Các cột của template:

| ID | テスト項目 | 前提条件 | 確認SQL | 期待値 | 実績 | 判定 |
|---|---|---|---|---|---|---|
| Mã TC | Mục kiểm tra | Điều kiện tiền đề | Query kiểm tra | Kết quả mong đợi | Kết quả thực tế | Pass/Fail (OK/NG) |

### Bước 6 — Đối chiếu

Làm xong, mở `answers/bug_catalog.md` để xem bạn đã phát hiện được bao nhiêu lỗi trong tổng số lỗi đã cài.

---

## 5. Lộ trình 6 level

| Level | Chủ đề | Kỹ thuật SQL |
|---|---|---|
| 1 | Đối chiếu số dòng và tổng (件数・合計) | `COUNT`, `COUNT(DISTINCT)`, `SUM`, scalar subquery, `UNION ALL` |
| 2 | Tìm dòng thiếu / thừa (欠損・余剰) | `EXCEPT`, `LEFT JOIN ... IS NULL`, `NOT EXISTS` |
| 3 | Trùng khóa và NULL (重複・NULL) | `GROUP BY ... HAVING`, `IS NULL`, `SELECT DISTINCT *` |
| 4 | Khóa ngoại và toàn vẹn (参照整合性) | anti-join, so sánh header với `SUM` chi tiết, `CASE WHEN EXISTS` |
| 5 | So sánh từng cột (項目比較) | `IS NOT`, `TRIM(x, ' 　')`, `date()`, `GLOB`, `typeof()`, `CAST` |
| 6 | Nâng cao (分析・照合) | CTE, `ROW_NUMBER`, `RANK`, `FULL OUTER JOIN`, đối chiếu theo tháng/khách |

Mẹo: các level được thiết kế để **liên kết với nhau**. Một con số "đúng" ở level 1 có thể chỉ là kết quả của hai lỗi bù trừ nhau, và các level sau sẽ giải thích vì sao.

---

## 6. Chạy SQLite trực tiếp trong VS Code (tùy chọn)

Bạn có thể dùng thêm extension để xem bảng và chạy query ngay trong editor. **Kết quả chấm chính thức vẫn là `check.py`.**

| Extension | Dùng để | Ghi chú |
|---|---|---|
| **SQLite Viewer** (Florian Klampfer, `qwtel.sqlite-viewer`) | Mở `db/practice.db` như một bảng tính: xem, lọc, sắp xếp dữ liệu | Click trực tiếp vào file `.db` |
| **SQLite** (alexcvzz, `alexcvzz.vscode-sqlite`) | Chạy query trong file `.sql`: chuột phải → *Run Query* / *Run Selected Query* | Lần đầu chạy: `Ctrl+Shift+P` → *SQLite: Use Database* → chọn `practice.db` |
| **SQLTools** + **SQLTools SQLite** | Bộ công cụ SQL đầy đủ hơn (kết nối, lịch sử, định dạng code) | Driver SQLite có thể yêu cầu cài thêm package Node khi dùng lần đầu |

Lưu ý:

- Khi chạy cả file bài tập bằng extension, mọi câu đều chạy. Hãy bôi đen query cần chạy rồi chọn *Run Selected Query*.
- Extension có thể dùng phiên bản SQLite khác với Python. Nếu `FULL OUTER JOIN` báo lỗi trong extension, hãy dùng `run_sql.py`.
- Đóng các kết nối đang mở tới `practice.db` trước khi chạy `init_db.py`, vì trên Windows file đang mở có thể không xóa được.

---

## 7. Câu hỏi thường gặp

**`check.py` báo "Chưa có database"** → chạy `python scripts/init_db.py`.

**Terminal hiển thị chữ Nhật bị lỗi** → dùng terminal của VS Code hoặc Windows Terminal. Các script đã tự cấu hình UTF-8 cho output.

**Muốn làm lại từ đầu** → sao lưu thư mục `exercises/` trước khi làm. Nếu dùng git, chạy `git checkout exercises/`.

**Kết quả của tôi đúng về logic nhưng bị chấm sai?** → kiểm tra thứ tự cột, kiểu giá trị (`'1'` khác `1`) và dòng lặp. Chạy với `--diff` để xem khác biệt cụ thể.
