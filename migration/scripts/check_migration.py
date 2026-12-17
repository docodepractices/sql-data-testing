"""Tự chấm bài migration: so bảng đích do SQL của bạn tạo ra với bảng đích của đáp án.

    python migration/scripts/check_migration.py M4      # chấm 1 bài
    python migration/scripts/check_migration.py         # chấm tất cả
    python migration/scripts/check_migration.py M4 --examples 5   # in tối đa 5 ví dụ mỗi cột sai

Cách chấm:
    - Mỗi bài chạy trong một DB tạm (in-memory), không đụng migration.db.
    - Các bài TRƯỚC đó được nạp sẵn bằng đáp án → lỗi ở M4 không làm M5 sai theo.
    - So sánh theo KHÓA của bảng đích: số dòng, khóa thiếu / thừa / trùng,
      rồi so từng cột của các dòng khớp khóa (kể cả kiểu dữ liệu: 1280 ≠ '1280').
"""
import argparse
import json
import sqlite3
import sys
from collections import Counter

from _mig import (ANSWER_DIR, EXERCISES, ORDER, answer_sql, build_db, is_empty_sql, norm_id,
                  setup_stdout, user_sql)


def norm(v):
    if isinstance(v, float):
        return int(v) if v.is_integer() else round(v, 6)
    return v


def show(v):
    return "NULL" if v is None else repr(v)


def snapshot(conn, table, keys):
    cur = conn.execute(f"SELECT * FROM {table}")
    cols = [d[0] for d in cur.description]
    rows = [tuple(norm(v) for v in r) for r in cur.fetchall()]
    kidx = [cols.index(k) for k in keys]
    return cols, rows, kidx


def check(ex_id, hints, n_examples, user_path=None):
    file, table, keys = EXERCISES[ex_id]
    sql = user_sql(ex_id, user_path)
    if is_empty_sql(sql):
        print(f"⏳ {ex_id} {table}: chưa làm")
        return None

    conn = sqlite3.connect(":memory:")
    build_db(conn)
    for prev in ORDER[:ORDER.index(ex_id)]:
        conn.executescript(answer_sql(prev))
    try:
        conn.executescript(sql)
    except sqlite3.Error as e:
        print(f"💥 {ex_id} {table}: lỗi SQL — {e}")
        return False
    cols, urows, kidx = snapshot(conn, table, keys)
    conn.execute(f"DELETE FROM {table}")
    conn.executescript(answer_sql(ex_id))
    _, erows, _ = snapshot(conn, table, keys)
    conn.close()

    h = hints.get(ex_id, {})
    if Counter(urows) == Counter(erows):
        print(f"✅ {ex_id} {table}: đúng hoàn toàn ({len(urows)} dòng)")
        return True

    print(f"❌ {ex_id} {table}: chưa đúng")
    print(f"     • Số dòng: mong đợi {len(erows)}, bạn tạo ra {len(urows)}")

    def key(r):
        return tuple(r[i] for i in kidx)

    ucount = Counter(key(r) for r in urows)
    ekeys = {key(r): r for r in erows}
    umap = {}
    for r in urows:
        umap.setdefault(key(r), r)
    dups = [k for k, c in ucount.items() if c > 1]
    missing = [k for k in ekeys if k not in ucount]
    extra = [k for k in ucount if k not in ekeys]

    def fmt_keys(ks):
        s = ", ".join("/".join(map(str, k)) for k in sorted(ks, key=lambda k: tuple(map(str, k)))[:n_examples])
        return s + (" ..." if len(ks) > n_examples else "")

    if dups:
        print(f"     • Khóa bị TRÙNG: {len(dups)} khóa (vd: {fmt_keys(dups)})")
        if h.get("_dup"):
            print(f"       💡 {h['_dup']}")
    if missing:
        print(f"     • Khóa THIẾU (đáp án có, bạn không có): {len(missing)} (vd: {fmt_keys(missing)})")
        if h.get("_missing"):
            print(f"       💡 {h['_missing']}")
    if extra:
        print(f"     • Khóa THỪA (bạn có, đáp án không có): {len(extra)} (vd: {fmt_keys(extra)})")
        if h.get("_extra"):
            print(f"       💡 {h['_extra']}")

    common = [k for k in ekeys if k in umap]
    any_col = False
    for ci, c in enumerate(cols):
        if ci in kidx:
            continue
        bad = [(k, umap[k][ci], ekeys[k][ci]) for k in common
               if umap[k][ci] != ekeys[k][ci] or type(umap[k][ci]) is not type(ekeys[k][ci])]
        if not bad:
            continue
        any_col = True
        print(f"     • Cột {c}: sai ở {len(bad)}/{len(common)} dòng")
        for k, u, e in bad[:n_examples]:
            print(f"         {'/'.join(map(str, k))}: bạn {show(u)}  ≠  đáp án {show(e)}")
        if h.get(c):
            print(f"       💡 {h[c]}")
    if not any_col and not (dups or missing or extra):
        print("     • Giá trị khớp theo khóa nhưng tập dòng khác nhau — kiểm tra dòng trùng lặp hoàn toàn.")
    return False


def main():
    setup_stdout()
    ap = argparse.ArgumentParser(description="Tự chấm bài migration")
    ap.add_argument("target", nargs="?", help="M1..M8; bỏ trống = tất cả")
    ap.add_argument("--examples", type=int, default=3, help="Số ví dụ in ra cho mỗi loại lỗi (mặc định 3)")
    ap.add_argument("--file", help="Chấm file bài làm khác (cần chỉ định bài)")
    args = ap.parse_args()
    if args.file and not args.target:
        sys.exit("Dùng --file thì phải chỉ định bài, vd: check_migration.py M4 --file bai_lam.sql")
    ids = [norm_id(args.target)] if args.target else ORDER
    for i in ids:
        if i not in EXERCISES:
            sys.exit(f"Không có bài {i}. Chọn M1..M8")
    hf = ANSWER_DIR / "hints.json"
    hints = json.loads(hf.read_text(encoding="utf-8")) if hf.exists() else {}
    passed = done = 0
    for i in ids:
        r = check(i, hints, args.examples, args.file)
        done += r is not None
        passed += r is True
    print(f"\nKết quả: {passed}/{len(ids)} bài đúng")


if __name__ == "__main__":
    main()
