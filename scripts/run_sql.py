"""Chạy SQL trên db/practice.db và in kết quả dạng bảng.

Cách dùng:
    python scripts/run_sql.py -q "SELECT * FROM customers LIMIT 5"
    python scripts/run_sql.py my_query.sql                 # chạy mọi câu lệnh trong file
    python scripts/run_sql.py exercises/level2_missing_extra_rows.sql --block 2.3
                                                           # chỉ chạy bài làm của câu 2.3
    python scripts/run_sql.py -q "SELECT ..." --max 200    # in tối đa 200 dòng (mặc định 50)
    python scripts/run_sql.py --db migration -q "SELECT * FROM old_item LIMIT 5"
                                                           # chạy trên DB của phần migration

Giá trị có khoảng trắng ở đầu/cuối hoặc chuỗi rỗng được in kèm dấu nháy, vd: '佐藤　太郎 '.
"""
import argparse
import sqlite3
import sys
from pathlib import Path

from _common import connect, format_table, is_empty_sql, parse_blocks, setup_stdout


def split_statements(text):
    stmts, buf = [], ""
    for line in text.splitlines(keepends=True):
        buf += line
        if sqlite3.complete_statement(buf):
            if not is_empty_sql(buf):
                stmts.append(buf.strip())
            buf = ""
    if not is_empty_sql(buf):
        stmts.append(buf.strip())
    return stmts


def main():
    setup_stdout()
    ap = argparse.ArgumentParser(description="Chạy SQL trên db/practice.db")
    ap.add_argument("file", nargs="?", help="File .sql cần chạy")
    ap.add_argument("-q", "--query", help="Câu SQL chạy trực tiếp")
    ap.add_argument("--block", help="Chỉ chạy khối bài làm @Q<x.y> trong file bài tập, vd: 2.3")
    ap.add_argument("--max", type=int, default=50, help="Số dòng tối đa in ra (mặc định 50)")
    ap.add_argument("--db", default="practice",
                    help="practice (mặc định) | migration | đường dẫn file .db")
    args = ap.parse_args()

    if args.query:
        stmts = split_statements(args.query)
    elif args.file:
        text = Path(args.file).read_text(encoding="utf-8")
        if args.block:
            blocks = parse_blocks(text)
            if args.block not in blocks:
                sys.exit(f"Không tìm thấy khối @Q{args.block} trong {args.file}")
            if is_empty_sql(blocks[args.block]):
                sys.exit(f"Khối @Q{args.block} chưa có query.")
            stmts = [blocks[args.block]]
        else:
            stmts = split_statements(text)
    else:
        ap.print_help()
        return

    conn = connect(db=args.db)
    try:
        for i, sql in enumerate(stmts, 1):
            if len(stmts) > 1:
                first = sql.splitlines()[0]
                print(f"\n[{i}/{len(stmts)}] {first[:80]}")
            try:
                cur = conn.execute(sql)
            except sqlite3.Error as e:
                print(f"LỖI SQL: {e}")
                continue
            if cur.description:
                cols = [d[0] for d in cur.description]
                print(format_table(cols, cur.fetchall(), args.max))
            else:
                print(f"OK ({cur.rowcount} dòng bị ảnh hưởng)")
        conn.commit()
    finally:
        conn.close()


if __name__ == "__main__":
    main()
