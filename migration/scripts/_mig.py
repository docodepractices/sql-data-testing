"""Hàm dùng chung cho các script phần migration."""
import sqlite3
import sys
from pathlib import Path

MIG = Path(__file__).resolve().parents[1]
ROOT = MIG.parent
DB_PATH = MIG / "db" / "migration.db"
LEGACY_SCHEMA = MIG / "db" / "legacy_schema.sql"
LEGACY_SEED = MIG / "db" / "legacy_seed.sql"
TARGET_SCHEMA = MIG / "db" / "target_schema.sql"
EXERCISE_DIR = MIG / "exercises"
ANSWER_DIR = ROOT / "answers" / "migration"

sys.path.insert(0, str(ROOT / "scripts"))
from _common import format_table, is_empty_sql, setup_stdout  # noqa: E402,F401

# Bài -> (file, bảng đích, cột khóa)
EXERCISES = {
    "M1": ("M1_branches.sql", "branches", ["branch_code"]),
    "M2": ("M2_products.sql", "products", ["product_code"]),
    "M3": ("M3_employees.sql", "employees", ["employee_code"]),
    "M4": ("M4_customers.sql", "customers", ["customer_id"]),
    "M5": ("M5_sales_headers.sql", "sales_headers", ["sales_no"]),
    "M6": ("M6_sales_details.sql", "sales_details", ["sales_no", "line_no"]),
    "M7": ("M7_sales_targets.sql", "sales_targets", ["employee_code", "target_month"]),
    "M8": ("M8_inventory.sql", "inventory", ["product_code", "branch_code"]),
}
ORDER = list(EXERCISES)


def read(p):
    return Path(p).read_text(encoding="utf-8")


def build_db(conn):
    """Nạp nguồn (có dữ liệu) và đích (rỗng) vào connection."""
    conn.executescript(read(LEGACY_SCHEMA))
    conn.executescript(read(LEGACY_SEED))
    conn.executescript(read(TARGET_SCHEMA))


def user_sql(ex_id, path=None):
    """Lấy phần bài làm giữa '-- >>>' và '-- <<<'."""
    text = read(path or EXERCISE_DIR / EXERCISES[ex_id][0])
    if "-- >>>" not in text:
        return text
    body = text.split("-- >>>", 1)[1]
    body = body.split("\n", 1)[1] if "\n" in body else ""
    return body.split("-- <<<", 1)[0].strip()


def answer_sql(ex_id):
    return read(ANSWER_DIR / EXERCISES[ex_id][0])


def norm_id(s):
    s = s.upper()
    return s if s.startswith("M") else "M" + s


def open_db():
    if not DB_PATH.exists():
        sys.exit("Chưa có database. Hãy chạy:  python migration/scripts/init_migration_db.py")
    return sqlite3.connect(DB_PATH)
