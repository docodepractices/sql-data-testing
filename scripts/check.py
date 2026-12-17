"""Tự chấm bài: chạy query trong exercises/ và so với đáp án trong answers/.

Cách dùng:
    python scripts/check.py            # chấm tất cả level
    python scripts/check.py 2          # chấm level 2
    python scripts/check.py 2.3        # chấm riêng câu 2.3
    python scripts/check.py 2 --diff   # khi sai, in tối đa 10 dòng thiếu/thừa (lộ một phần đáp án!)
    python scripts/check.py 2 --file my_level2.sql   # chấm một file bài làm khác

Quy tắc chấm:
    - So sánh theo TẬP dòng (không quan tâm thứ tự dòng), nhưng có tính số lần lặp.
    - Thứ tự CỘT phải đúng như đề yêu cầu; tên cột không bị chấm.
    - Số thực được làm tròn 6 chữ số; 12.0 được coi bằng 12.
    - Database được mở chỉ-đọc khi chấm, bài làm không thể làm hỏng dữ liệu.
"""
import argparse
import json
import sqlite3
import sys
from collections import Counter
from pathlib import Path

from _common import (ANSWER_DIR, EXERCISE_DIR, LEVEL_FILES, connect, format_table,
                     is_empty_sql, parse_blocks, setup_stdout)


def norm(v):
    if isinstance(v, float):
        return int(v) if v.is_integer() else round(v, 6)
    if isinstance(v, bytes):
        return v.hex()
    return v


def run(conn, sql):
    cur = conn.execute(sql)
    cols = [d[0] for d in cur.description] if cur.description else []
    return cols, [tuple(norm(v) for v in r) for r in cur.fetchall()]


def load_hints():
    f = ANSWER_DIR / "hints.json"
    return json.loads(f.read_text(encoding="utf-8")) if f.exists() else {}


def qkey(q):
    a, b = q.split(".")
    return int(a), int(b)


def check_one(conn, qid, user_sql, answer_sql, hint, show_diff):
    if user_sql is None or is_empty_sql(user_sql):
        print(f"⏳ Q{qid}  Chưa làm")
        return None
    if answer_sql is None:
        print(f"❔ Q{qid}  Không có đáp án để so sánh")
        return None
    try:
        ucols, urows = run(conn, user_sql)
    except sqlite3.Error as e:
        print(f"💥 Q{qid}  Lỗi SQL: {e}")
        if "one statement" in str(e):
            print("     → Mỗi câu chỉ được có 1 câu lệnh SELECT (có thể dùng WITH ... SELECT).")
        return False
    ecols, erows = run(conn, answer_sql)

    if not ucols:
        print(f"❌ Q{qid}  Câu lệnh không trả về bảng kết quả (cần là SELECT)")
        return False

    problems = []
    if len(ucols) != len(ecols):
        problems.append(f"Số cột: mong đợi {len(ecols)} ({', '.join(ecols)}), bạn trả về {len(ucols)} ({', '.join(ucols)})")
    exp, got = Counter(erows), Counter(urows)
    missing, extra = exp - got, got - exp
    if not problems and not missing and not extra:
        print(f"✅ Q{qid}  Đúng ({len(urows)} dòng)")
        return True

    if not problems:
        problems.append(f"Số dòng: mong đợi {len(erows)}, bạn trả về {len(urows)} "
                        f"→ thiếu {sum(missing.values())} dòng, thừa {sum(extra.values())} dòng")
        def bag(rows):
            return Counter(tuple(sorted(map(repr, r))) for r in rows)
        if urows and bag(urows) == bag(erows):
            problems.append("Giá trị đúng nhưng SAI THỨ TỰ CỘT — đổi lại theo thứ tự cột đề yêu cầu.")
        elif len(urows) == len(erows):
            problems.append("Số dòng bằng nhau nhưng nội dung khác — kiểm tra giá trị, thứ tự cột, NULL, khoảng trắng.")
        if any(n > 1 for n in got.values()) and not any(n > 1 for n in exp.values()):
            problems.append("Kết quả của bạn có dòng lặp lại — có cần DISTINCT hoặc JOIN đang nhân dòng?")
    print(f"❌ Q{qid}  Sai")
    for p in problems:
        print(f"     • {p}")
    if hint:
        print(f"     💡 Gợi ý: {hint}")
    if show_diff and len(ucols) == len(ecols):
        if missing:
            print("     ▼ Dòng THIẾU (có trong đáp án, không có trong bài làm):")
            print(_indent(format_table(ecols, list(missing.elements()), 10, more_hint=False)))
        if extra:
            print("     ▲ Dòng THỪA (có trong bài làm, không có trong đáp án):")
            print(_indent(format_table(ucols, list(extra.elements()), 10, more_hint=False)))
    return False


def _indent(s):
    return "\n".join("       " + line for line in s.splitlines())


def main():
    setup_stdout()
    ap = argparse.ArgumentParser(description="Tự chấm bài SQL data testing")
    ap.add_argument("target", nargs="?", help="Level (vd: 2) hoặc câu (vd: 2.3). Bỏ trống = tất cả")
    ap.add_argument("--diff", action="store_true", help="In dòng thiếu/thừa khi sai (lộ một phần đáp án)")
    ap.add_argument("--file", help="Chấm file bài làm khác thay cho exercises/levelN_*.sql (cần chỉ định level)")
    args = ap.parse_args()

    if args.target:
        level = int(args.target.split(".")[0])
        if level not in LEVEL_FILES:
            sys.exit(f"Level không hợp lệ: {level} (chỉ có 1–6)")
        levels = [level]
        only_q = args.target if "." in args.target else None
    else:
        if args.file:
            sys.exit("Dùng --file thì phải chỉ định level, vd: check.py 2 --file bai_lam.sql")
        levels, only_q = list(LEVEL_FILES), None

    hints = load_hints()
    conn = connect(readonly=True)
    total = passed = 0
    try:
        for lv in levels:
            ex_file = Path(args.file) if args.file else EXERCISE_DIR / LEVEL_FILES[lv]
            ans_file = ANSWER_DIR / f"level{lv}.sql"
            user = parse_blocks(ex_file.read_text(encoding="utf-8"))
            answers = parse_blocks(ans_file.read_text(encoding="utf-8")) if ans_file.exists() else {}
            qids = sorted(set(user) | set(answers), key=qkey)
            if only_q:
                if only_q not in qids:
                    sys.exit(f"Không có câu {only_q}")
                qids = [only_q]
            print(f"\n===== Level {lv}: {ex_file.name} =====")
            for q in qids:
                r = check_one(conn, q, user.get(q), answers.get(q), hints.get(q), args.diff)
                total += 1
                passed += r is True
    finally:
        conn.close()
    print(f"\nKết quả: {passed}/{total} câu đúng")


if __name__ == "__main__":
    main()
