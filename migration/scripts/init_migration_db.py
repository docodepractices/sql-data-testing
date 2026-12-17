"""Tạo (lại) migration/db/migration.db: 19 bảng nguồn có dữ liệu + 8 bảng đích rỗng.

    python migration/scripts/init_migration_db.py
"""
import sqlite3

from _mig import DB_PATH, MIG, build_db, setup_stdout


def main():
    setup_stdout()
    if DB_PATH.exists():
        DB_PATH.unlink()
    conn = sqlite3.connect(DB_PATH)
    try:
        build_db(conn)
        conn.commit()
        tables = [r[0] for r in conn.execute(
            "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name")]
        print(f"Đã tạo {DB_PATH.relative_to(MIG.parent)}")
        for t in tables:
            n = conn.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]
            kind = "nguồn" if t.startswith("old_") else "ĐÍCH "
            print(f"  [{kind}] {t:<26} {n:>5} dòng")
    finally:
        conn.close()


if __name__ == "__main__":
    main()
