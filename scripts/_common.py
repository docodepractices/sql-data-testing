"""Hàm dùng chung cho run_sql.py và check.py."""
import re
import sqlite3
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "db" / "practice.db"
EXERCISE_DIR = ROOT / "exercises"
ANSWER_DIR = ROOT / "answers"

LEVEL_FILES = {
    1: "level1_count_and_sum.sql",
    2: "level2_missing_extra_rows.sql",
    3: "level3_duplicates_and_nulls.sql",
    4: "level4_fk_integrity.sql",
    5: "level5_column_compare.sql",
    6: "level6_advanced.sql",
}

_MARK = re.compile(r"^--\s*@Q(\d+\.\d+)\b.*$", re.M)


def setup_stdout():
    for s in (sys.stdout, sys.stderr):
        if hasattr(s, "reconfigure"):
            s.reconfigure(encoding="utf-8")


MIGRATION_DB_PATH = ROOT / "migration" / "db" / "migration.db"


def connect(readonly=False, db=None):
    """db: None/'practice' = db/practice.db, 'migration' = migration/db/migration.db, hoặc đường dẫn file."""
    if db in (None, "practice"):
        path, init = DB_PATH, "python scripts/init_db.py"
    elif db == "migration":
        path, init = MIGRATION_DB_PATH, "python migration/scripts/init_migration_db.py"
    else:
        path, init = Path(db), None
    if not path.exists():
        sys.exit(f"Chưa có database {path}." + (f" Hãy chạy trước:  {init}" if init else ""))
    if readonly:
        return sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)
    return sqlite3.connect(path)


def _strip_sql(sql):
    """Bỏ dòng trống/comment ở cuối và dấu ; kết thúc."""
    lines = sql.strip().splitlines()
    while lines and (not lines[-1].strip() or lines[-1].strip().startswith("--")):
        lines.pop()
    sql = "\n".join(lines).strip()
    while sql.endswith(";"):
        sql = sql[:-1].rstrip()
    return sql


def is_empty_sql(sql):
    return not re.sub(r"--[^\n]*", "", sql).strip()


def parse_blocks(text):
    """Tách file .sql thành {qid: sql}.

    - Khối bắt đầu bằng dòng '-- @Q<level>.<số>'.
    - Nếu khối có '-- >>>' ... '-- <<<' thì chỉ lấy phần ở giữa (file bài làm).
    - Nếu không, lấy toàn bộ khối (file đáp án).
    """
    marks = list(_MARK.finditer(text))
    blocks = {}
    for i, m in enumerate(marks):
        end = marks[i + 1].start() if i + 1 < len(marks) else len(text)
        seg = text[m.end():end]
        if "-- >>>" in seg:
            after = seg.split("-- >>>", 1)[1]
            after = after.split("\n", 1)[1] if "\n" in after else ""
            seg = after.split("-- <<<", 1)[0]
        blocks[m.group(1)] = _strip_sql(seg)
    return blocks


def _width(s):
    return sum(2 if unicodedata.east_asian_width(ch) in ("F", "W") else 1 for ch in s)


def _cell(v):
    if v is None:
        return "NULL"
    if isinstance(v, str):
        return repr(v) if (v != v.strip() or v == "" or "　" in v[:1] + v[-1:]) else v
    return str(v)


def format_table(columns, rows, max_rows=50, more_hint=True):
    shown = rows[:max_rows]
    cells = [[_cell(v) for v in r] for r in shown]
    widths = [_width(c) for c in columns]
    for r in cells:
        widths = [max(w, _width(v)) for w, v in zip(widths, r)]

    def line(vals):
        return " | ".join(v + " " * (w - _width(v)) for v, w in zip(vals, widths))

    out = [line(columns), "-+-".join("-" * w for w in widths)]
    out += [line(r) for r in cells]
    more = ""
    if len(rows) > max_rows:
        more = f"  ... (chỉ hiện {max_rows} dòng đầu" + (", dùng --max để xem thêm)" if more_hint else ")")
    out.append(f"({len(rows)} dòng){more}")
    return "\n".join(out)
