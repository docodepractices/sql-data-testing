"""Chạy SQL biến đổi của bạn vào migration/db/migration.db.

    python migration/scripts/run_migration.py M1          # xóa sạch bảng branches rồi chạy bài M1
    python migration/scripts/run_migration.py all         # chạy lần lượt M1 → M8
    python migration/scripts/run_migration.py M4 --show 20  # in 20 dòng đầu của bảng đích

Mỗi lần chạy, bảng đích của bài đó được DELETE trước → chạy lại bao nhiêu lần cũng được.
Sau khi chạy, kiểm tra kết quả bằng:
    python scripts/run_sql.py --db migration -q "SELECT * FROM customers LIMIT 10"
"""
import argparse
import sqlite3
import sys

from _mig import EXERCISES, ORDER, format_table, is_empty_sql, norm_id, open_db, setup_stdout, user_sql


def run_one(conn, ex_id, show):
    file, table, _ = EXERCISES[ex_id]
    sql = user_sql(ex_id)
    if is_empty_sql(sql):
        print(f"⏳ {ex_id} {table}: chưa có bài làm trong exercises/{file}")
        return
    conn.execute(f"DELETE FROM {table}")
    try:
        conn.executescript(sql)
    except sqlite3.Error as e:
        conn.rollback()
        print(f"💥 {ex_id} {table}: lỗi SQL — {e}")
        return
    conn.commit()
    n = conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    print(f"▶ {ex_id} {table}: {n} dòng")
    if show:
        cur = conn.execute(f"SELECT * FROM {table} LIMIT {show}")
        print(format_table([d[0] for d in cur.description], cur.fetchall(), show))


def main():
    setup_stdout()
    ap = argparse.ArgumentParser(description="Chạy SQL biến đổi vào migration.db")
    ap.add_argument("target", help="M1..M8 hoặc all")
    ap.add_argument("--show", type=int, default=5, help="Số dòng in ra sau khi chạy (mặc định 5, 0 = không in)")
    args = ap.parse_args()
    ids = ORDER if args.target.lower() == "all" else [norm_id(args.target)]
    for i in ids:
        if i not in EXERCISES:
            sys.exit(f"Không có bài {i}. Chọn M1..M8 hoặc all")
    conn = open_db()
    try:
        for i in ids:
            run_one(conn, i, args.show)
    finally:
        conn.close()


if __name__ == "__main__":
    main()
