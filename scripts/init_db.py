"""Khởi tạo (hoặc tạo lại) database luyện tập: db/practice.db

Cách dùng:
    python scripts/init_db.py
"""
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "db" / "practice.db"
SCHEMA = ROOT / "db" / "schema.sql"
SEED = ROOT / "db" / "seed.sql"
TABLES = ["src_order_lines", "src_product_master", "customers", "products", "orders", "order_items"]


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    for f in (SCHEMA, SEED):
        if not f.exists():
            sys.exit(f"Không tìm thấy {f}")
    if DB_PATH.exists():
        DB_PATH.unlink()
    conn = sqlite3.connect(DB_PATH)
    try:
        conn.executescript(SCHEMA.read_text(encoding="utf-8"))
        conn.executescript(SEED.read_text(encoding="utf-8"))
        conn.commit()
        print(f"Đã tạo {DB_PATH.relative_to(ROOT)}  (SQLite {sqlite3.sqlite_version})")
        for t in TABLES:
            n = conn.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]
            print(f"  {t:<20} {n:>5} dòng")
    finally:
        conn.close()


if __name__ == "__main__":
    main()
