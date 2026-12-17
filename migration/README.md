# Phần 6 — Luyện biến đổi dữ liệu (データ移行)

Ở phần 1–5 bạn **kiểm tra** kết quả migration. Ở phần này bạn **tự làm** migration:

```
Hệ thống cũ (19 bảng)  ──[ bạn viết mapping + INSERT ... SELECT ]──►  Hệ thống mới (8 bảng)
                                          │
                                          └──[ bạn viết test case ]──► chứng minh kết quả đúng
```

Dữ liệu nguồn **không bị cài lỗi**, nhưng có nhiều đặc điểm của hệ thống cũ cần xử lý đúng đặc tả:
- mã `CHAR` có khoảng trắng đệm;
- ngày 和暦 và ngày dạng `20230415`;
- tiền dạng `'1,280'`;
- xóa logic;
- mỗi năm hoặc mỗi chi nhánh một bảng;
- bảng "ngang" cần unpivot.

## 1. Khởi tạo

```powershell
cd sql-data-testing
python migration/scripts/init_migration_db.py
```

Lệnh này tạo `migration/db/migration.db` gồm 19 bảng `old_*` có dữ liệu và 8 bảng đích **rỗng**. DB này độc lập với `db/practice.db` của phần trước.

## 2. Tài liệu cần đọc

| File | Nội dung |
|---|---|
| [docs/legacy_system.md](docs/legacy_system.md) | Hệ thống cũ: bối cảnh, đặc điểm kỹ thuật, danh sách bảng, **bảng mã (コード表)** |
| [docs/target_overview.md](docs/target_overview.md) | Hệ thống mới: sơ đồ quan hệ, khóa, quy ước chung |
| [db/legacy_schema.sql](db/legacy_schema.sql) / [db/target_schema.sql](db/target_schema.sql) | Định nghĩa cột |

## 3. Lộ trình bài tập

| Bài | Bảng đích | Kiểu biến đổi chính | Độ khó |
|---|---|---|---|
| [M0](exercises/M0_table_inventory.md) | — | Khảo sát 19 bảng, xác định bảng không dùng | ★★☆☆☆ |
| [M1](exercises/M1_branches.sql) | branches | CASE, RTRIM, ngày số → ISO, lọc xóa logic | ★☆☆☆☆ |
| [M2](exercises/M2_products.sql) | products | **Gộp master con bằng JOIN**, `'1,280'` → số | ★★☆☆☆ |
| [M3](exercises/M3_employees.sql) | employees | JOIN, CASE, **和暦 → 西暦** | ★★☆☆☆ |
| [M4](exercises/M4_customers.sql) | customers | **Gộp 3 bảng theo chi nhánh**, khóa mới, `''` → NULL | ★★★★☆ |
| [M5](exercises/M5_sales_headers.sql) | sales_headers | **Gộp 3 bảng theo năm**, **tách bảng (header)**, GROUP BY | ★★★★☆ |
| [M6](exercises/M6_sales_details.sql) | sales_details | Tách bảng (chi tiết), đánh lại số dòng bằng ROW_NUMBER | ★★★☆☆ |
| [M7](exercises/M7_sales_targets.sql) | sales_targets | **Unpivot** 12 tháng, 年度 → tháng dương lịch, 千円 → 円 | ★★★★☆ |
| [M8](exercises/M8_inventory.sql) | inventory | **Unpivot** theo chi nhánh | ★★★☆☆ |

## 4. Quy trình cho mỗi bài (M1–M8)

### Bước 1: Viết mapping (移行定義書)

Copy [mapping/TEMPLATE_mapping.md](mapping/TEMPLATE_mapping.md) (hoặc bản `.csv` cho Excel) thành `mapping/M<x>_<bảng>_mapping.md`.
Xem ví dụ đã điền sẵn: [mapping/M1_branches_mapping.md](mapping/M1_branches_mapping.md).

Các cột mapping: **No | 移行元テーブル | 移行元項目 | 変換ルール | 移行先テーブル | 移行先項目 | 備考**

> Viết mapping **trước** SQL. Nếu không viết được mapping rõ ràng, nghĩa là bạn chưa hiểu bài.

### Bước 2: Viết SQL biến đổi

Viết vào file `exercises/M<x>_*.sql`, giữa `-- >>>` và `-- <<<`:

```sql
-- >>>
INSERT INTO branches (branch_code, branch_name, ...)
SELECT ...
FROM old_m_branch
WHERE ...;
-- <<<
```

- Được viết nhiều câu lệnh, ví dụ tạo bảng tạm rồi INSERT.
- **Không cần** `DELETE`: script tự xóa bảng đích trước khi chạy.
- Chỉ ghi vào bảng đích của bài đó.

### Bước 3: Chạy

```powershell
python migration/scripts/run_migration.py M1            # chạy 1 bài, in 5 dòng đầu
python migration/scripts/run_migration.py M1 --show 20  # in 20 dòng
python migration/scripts/run_migration.py all           # chạy M1 → M8
```

Xem kết quả bằng `run_sql.py` với `--db migration`:

```powershell
python scripts/run_sql.py --db migration -q "SELECT * FROM branches"
```

### Bước 4: Viết test case và tự kiểm tra

Xem [test_specs/README.md](test_specs/README.md). Từ mỗi dòng mapping, viết test case, chạy và điền 実績 / 判定.

### Bước 5: Đối chiếu với đáp án

```powershell
python migration/scripts/check_migration.py M4
python migration/scripts/check_migration.py              # tất cả
python migration/scripts/check_migration.py M4 --examples 10
```

Ví dụ kết quả khi sai:

```
❌ M4 customers: chưa đúng
     • Số dòng: mong đợi 198, bạn tạo ra 150
     • Khóa THIẾU (đáp án có, bạn không có): 56 (vd: FKO-00001, FKO-00002, FKO-00003 ...)
       💡 customer_id = mã chi nhánh mới || '-' || cust_cd, vd 'TKY-00001'. Nhớ gộp đủ 3 bảng.
     • Khóa THỪA (bạn có, đáp án không có): 8 (vd: OSK-00002, OSK-00006, OSK-00026 ...)
       💡 Khách bị xóa logic không được migrate.
     • Cột customer_name: sai ở 142/142 dòng
         TKY-00001: bạn '藤田　由美               '  ≠  đáp án '藤田　由美'
       💡 CHAR(20) có khoảng trắng đệm. ...
     • Cột birth_date: sai ở 139/142 dòng
         TKY-00001: bạn '32-11-22'  ≠  đáp án '1957-11-22'
       💡 '' → NULL. 和暦 S/H/R như M3. Kiểm tra các ca biên S64 và H01.
```

(`　` là khoảng trắng toàn góc giữa họ và tên. Đó là dữ liệu đúng.)

- Script chấm so **theo khóa** rồi **theo từng cột**. Kiểu dữ liệu cũng được so: `1280` khác `'1,280'`.
- Mỗi bài được chấm **độc lập**: các bảng của bài trước được nạp sẵn bằng đáp án.
- Script chạy trên DB tạm trong bộ nhớ, không ảnh hưởng `migration.db` của bạn.

> **Quan trọng:** hãy làm bước 4 **trước** bước 5. Nếu test của bạn đều OK mà `check_migration.py` báo sai, test case của bạn đang **thiếu**. Đây chính là bài học đáng giá nhất của phần này.

## 5. Đáp án

Đáp án nằm trong `answers/migration/`:
- SQL của M1–M8;
- `M0_table_inventory.md`;
- `mapping_answers.md`;
- `hints.json`;
- script sinh dữ liệu.

Đáp án chỉ là **một** cách làm. Cách của bạn khác mà `check_migration.py` báo ✅ thì vẫn là đúng.
