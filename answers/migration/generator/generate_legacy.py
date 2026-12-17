"""Sinh migration/db/legacy_seed.sql — dữ liệu hệ thống cũ (seed cố định).

    python answers/migration/generator/generate_legacy.py
"""
import datetime as dt
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "migration" / "db" / "legacy_seed.sql"
rng = random.Random(20250101)

PREFS = ["北海道", "青森県", "岩手県", "宮城県", "秋田県", "山形県", "福島県", "茨城県", "栃木県", "群馬県",
         "埼玉県", "千葉県", "東京都", "神奈川県", "新潟県", "富山県", "石川県", "福井県", "山梨県", "長野県",
         "岐阜県", "静岡県", "愛知県", "三重県", "滋賀県", "京都府", "大阪府", "兵庫県", "奈良県", "和歌山県",
         "鳥取県", "島根県", "岡山県", "広島県", "山口県", "徳島県", "香川県", "愛媛県", "高知県", "福岡県",
         "佐賀県", "長崎県", "熊本県", "大分県", "宮崎県", "鹿児島県", "沖縄県"]
CITIES = {
    "13": ["新宿区", "渋谷区", "世田谷区", "品川区", "練馬区"], "11": ["さいたま市浦和区", "川口市", "所沢市"],
    "12": ["千葉市中央区", "船橋市", "柏市"], "14": ["横浜市港北区", "川崎市中原区", "相模原市中央区"],
    "27": ["大阪市北区", "堺市堺区", "豊中市", "吹田市"], "26": ["京都市中京区", "宇治市"],
    "28": ["神戸市中央区", "西宮市", "尼崎市"], "29": ["奈良市", "橿原市"],
    "40": ["福岡市博多区", "北九州市小倉北区", "久留米市"], "41": ["佐賀市", "唐津市"],
    "43": ["熊本市中央区", "八代市"], "44": ["大分市", "別府市"],
}
BRANCH_PREFS = {"01": ["13"] * 5 + ["11", "12", "14", "14"], "02": ["27"] * 5 + ["26", "28", "28", "29"],
                "03": ["40"] * 6 + ["41", "43", "44"]}
TOWNS = ["本町", "栄町", "中央", "緑町", "旭町", "桜木町", "若葉", "日吉町", "青葉台", "東町", "西町", "南町"]

SURNAMES = [("佐藤", "サトウ"), ("鈴木", "スズキ"), ("高橋", "タカハシ"), ("田中", "タナカ"), ("伊藤", "イトウ"),
            ("渡辺", "ワタナベ"), ("山本", "ヤマモト"), ("中村", "ナカムラ"), ("小林", "コバヤシ"), ("加藤", "カトウ"),
            ("吉田", "ヨシダ"), ("山田", "ヤマダ"), ("佐々木", "ササキ"), ("山口", "ヤマグチ"), ("松本", "マツモト"),
            ("井上", "イノウエ"), ("木村", "キムラ"), ("林", "ハヤシ"), ("斎藤", "サイトウ"), ("清水", "シミズ"),
            ("森", "モリ"), ("池田", "イケダ"), ("橋本", "ハシモト"), ("石川", "イシカワ"), ("前田", "マエダ"),
            ("藤田", "フジタ"), ("岡田", "オカダ"), ("後藤", "ゴトウ")]
GIVEN = [("太郎", "タロウ"), ("花子", "ハナコ"), ("健太", "ケンタ"), ("美咲", "ミサキ"), ("翔太", "ショウタ"),
         ("陽子", "ヨウコ"), ("大輔", "ダイスケ"), ("由美", "ユミ"), ("拓也", "タクヤ"), ("さくら", "サクラ"),
         ("直樹", "ナオキ"), ("恵子", "ケイコ"), ("誠", "マコト"), ("愛", "アイ"), ("浩二", "コウジ"),
         ("真由美", "マユミ"), ("亮", "リョウ"), ("彩", "アヤ"), ("修", "オサム"), ("優子", "ユウコ"),
         ("蓮", "レン"), ("結衣", "ユイ"), ("隆", "タカシ"), ("明美", "アケミ")]
MALE = {"太郎", "健太", "翔太", "大輔", "拓也", "直樹", "誠", "浩二", "亮", "修", "蓮", "隆"}

CAT_L = [("1", "食品"), ("2", "飲料"), ("3", "日用品"), ("4", "文具"), ("5", "家電"), ("6", "衣料")]
CAT_M = [("1", "01", "米・穀物"), ("1", "02", "調味料"), ("1", "03", "菓子"),
         ("2", "01", "茶"), ("2", "02", "水・炭酸"), ("2", "03", "ジュース"),
         ("3", "01", "洗剤"), ("3", "02", "紙製品"), ("3", "03", "衛生用品"),
         ("4", "01", "筆記具"), ("4", "02", "紙製品"), ("4", "03", "事務用品"),
         ("5", "01", "生活家電"), ("5", "02", "AV機器"),
         ("6", "01", "トップス"), ("6", "02", "小物")]
ITEMS = [  # (name, L, M, price)
    ("玄米 5kg", "1", "01", 2980), ("無洗米 2kg", "1", "01", 1280), ("もち麦 800g", "1", "01", 698),
    ("天然だしパック", "1", "02", 798), ("本醸造醤油 1L", "1", "02", 398), ("米味噌 750g", "1", "02", 458),
    ("煎餅詰め合わせ", "1", "03", 980), ("抹茶クッキー", "1", "03", 580), ("ミックスナッツ 500g", "1", "03", 1180),
    ("有機緑茶ティーバッグ", "2", "01", 498), ("ほうじ茶 600ml×24本", "2", "01", 2280), ("麦茶 2L×6本", "2", "01", 980),
    ("ミネラルウォーター 2L×6本", "2", "02", 780), ("炭酸水 500ml×24本", "2", "02", 1980),
    ("野菜ジュース 200ml×12本", "2", "03", 1180), ("りんごジュース 1L", "2", "03", 398),
    ("洗濯洗剤 詰替 1.5kg", "3", "01", 698), ("食器用洗剤 600ml", "3", "01", 298), ("柔軟剤 詰替", "3", "01", 548),
    ("トイレットペーパー 12ロール", "3", "02", 598), ("ティッシュ 5箱", "3", "02", 448), ("キッチンペーパー 4ロール", "3", "02", 358),
    ("不織布マスク 50枚", "3", "03", 598), ("ハンドソープ 詰替", "3", "03", 398), ("歯ブラシ 3本組", "3", "03", 328),
    ("ボールペン 黒 10本", "4", "01", 880), ("万年筆 入門用", "4", "01", 3300), ("筆ペン", "4", "01", 495),
    ("大学ノート A5 5冊", "4", "02", 550), ("付箋 75mm 6色", "4", "02", 420), ("コピー用紙 A4 500枚", "4", "02", 690),
    ("クリアファイル A4 10枚", "4", "03", 480), ("ホッチキス", "4", "03", 780), ("電卓 12桁", "4", "03", 1980),
    ("電気ケトル 0.8L", "5", "01", 3480), ("卓上加湿器", "5", "01", 3980), ("ヘアドライヤー", "5", "01", 4580),
    ("電動歯ブラシ", "5", "01", 5980), ("ワイヤレスイヤホン", "5", "02", 4980), ("Bluetoothスピーカー", "5", "02", 6980),
    ("USB充電器 2ポート", "5", "02", 1980), ("モバイルバッテリー", "5", "02", 2980),
    ("綿Tシャツ 白 M", "6", "01", 1490), ("撥水パーカー", "6", "01", 4990), ("フリースジャケット", "6", "01", 3990),
    ("靴下 3足組", "6", "02", 980), ("ウールマフラー", "6", "02", 2980), ("エコバッグ", "6", "02", 690),
    ("防寒手袋", "6", "02", 1280), ("ハンカチ 2枚組", "6", "02", 880),
]


def ymd(d):
    return int(d.strftime("%Y%m%d"))


def wareki(d):
    if d >= dt.date(2019, 5, 1):
        e, y = "R", d.year - 2018
    elif d >= dt.date(1989, 1, 8):
        e, y = "H", d.year - 1988
    else:
        e, y = "S", d.year - 1925
    return f"{e}{y:02d}.{d.month:02d}.{d.day:02d}"


def rand_date(a, b):
    return a + dt.timedelta(days=rng.randint(0, (b - a).days))


def yen(v):
    return f"{v:,}"


def pad(s, n):  # CHAR(n): đệm khoảng trắng ASCII bên phải (tính theo số ký tự)
    return s + " " * max(0, n - len(s))


def mobile():
    return f"0{rng.choice([70, 80, 90])}{rng.randint(10000000, 99999999)}"


tables = {}

# ---------------------------------------------------------------- branch
tables["old_m_branch"] = (["br_cd", "br_name", "br_kbn", "open_ymd", "tel", "del_flg"], [
    ("01", pad("東京本店", 20), "1", 19980401, "03-3211-4501", "0"),
    ("02", pad("大阪支店", 20), "2", 20030701, "06-6341-2280", "0"),
    ("03", pad("福岡支店", 20), "2", 20120401, "092-471-3390", "0"),
    ("04", pad("名古屋営業所", 20), "2", 20050401, "052-231-7710", "1"),
])
BR_CODES = ["01", "02", "03"]

tables["old_m_section"] = (["sec_cd", "sec_name"], [
    ("10", "営業部"), ("20", "業務部"), ("30", "管理部"), ("40", "企画室")])

# ---------------------------------------------------------------- staff
staff_rows, staff_by_br = [], {b: [] for b in BR_CODES}
names = [(s, g) for s in SURNAMES for g in GIVEN]
rng.shuffle(names)
hire_special = {3: dt.date(2019, 4, 1), 11: dt.date(2019, 5, 7), 17: dt.date(1989, 4, 1)}
n = 0
for br in BR_CODES:
    for k in range(8):
        n += 1
        (sk, skn), (gk, gkn) = names.pop()
        cd = f"{n:04d}"
        sec = "10" if k < 6 else rng.choice(["20", "30"])
        post = "4" if k == 0 else ("3" if k == 1 else rng.choice(["1", "1", "1", "2"]))
        hire = hire_special.get(n) or dt.date(rng.randint(1992, 2024), 4, 1)
        retired = "1" if n in (5, 13, 22) else "0"
        staff_rows.append((cd, f"{sk}　{gk}", f"{skn}　{gkn}", br, sec, post, wareki(hire), retired))
        if sec == "10":
            staff_by_br[br].append((cd, hire, retired))
tables["old_staff"] = (["staff_cd", "staff_name", "staff_kana", "br_cd", "sec_cd", "post_kbn",
                        "hire_wareki", "retire_flg"], staff_rows)

# ---------------------------------------------------------------- pref / rank
tables["old_m_pref"] = (["pref_cd", "pref_name"], [(f"{i:02d}", p) for i, p in enumerate(PREFS, 1)])
tables["old_m_rank"] = (["rank_cd", "rank_name"], [("A", "ゴールド"), ("B", "シルバー"), ("C", "一般"), ("Z", "休眠")])

# ---------------------------------------------------------------- customers
CUST_COLS = ["cust_cd", "cust_name", "cust_kana", "sex_kbn", "birth_wareki", "pref_cd", "addr", "tel",
             "rank_cd", "entry_ymd", "del_flg"]
cust_alive = {}
for br, tname in zip(BR_CODES, ["old_cust_tky", "old_cust_osk", "old_cust_fko"]):
    rows = []
    n_cust = {"01": 80, "02": 70, "03": 60}[br]
    deleted = set(rng.sample(range(1, n_cust + 1), 4))
    for i in range(1, n_cust + 1):
        (sk, skn), (gk, gkn) = rng.choice(SURNAMES), rng.choice(GIVEN)
        sex = "0" if rng.random() < 0.05 else ("1" if gk in MALE else "2")
        birth = "" if rng.random() < 0.08 else wareki(rand_date(dt.date(1950, 1, 1), dt.date(2004, 12, 31)))
        if br == "01" and i == 7:
            birth = "S64.01.05"
        if br == "02" and i == 9:
            birth = "H01.01.08"
        pref = rng.choice(BRANCH_PREFS[br])
        addr = f"{rng.choice(CITIES[pref])}{rng.choice(TOWNS)}{rng.randint(1, 5)}-{rng.randint(1, 30)}-{rng.randint(1, 20)}"
        tel = "" if rng.random() < 0.07 else mobile()
        rank = rng.choices(["A", "B", "C", "Z"], weights=[10, 25, 55, 10])[0]
        entry = ymd(rand_date(dt.date(2010, 1, 1), dt.date(2024, 6, 30)))
        cd = f"{i:05d}"
        rows.append((cd, pad(f"{sk}　{gk}", 20), pad(f"{skn}　{gkn}", 20), sex, birth, pref, addr, tel, rank,
                     entry, "1" if i in deleted else "0"))
        if i not in deleted:
            cust_alive.setdefault(br, []).append(cd)
    tables[tname] = (CUST_COLS, rows)

# ---------------------------------------------------------------- items
tables["old_m_category_l"] = (["cat_l_cd", "cat_l_name"], CAT_L)
tables["old_m_category_m"] = (["cat_l_cd", "cat_m_cd", "cat_m_name"], CAT_M)
item_rows, items = [], []
deleted_items = set(rng.sample(range(len(ITEMS)), 4))
disc_items = set(rng.sample([i for i in range(len(ITEMS)) if i not in deleted_items], 6))
price_up = set(rng.sample([i for i in range(len(ITEMS)) if i not in deleted_items], 8))
for i, (name, l, m, price) in enumerate(ITEMS):
    cd = f"K{1001 + i}"
    end = ymd(rand_date(dt.date(2023, 3, 1), dt.date(2024, 9, 30))) if i in disc_items else 0
    old_price = price - rng.choice([30, 50, 100, 200]) if i in price_up else price
    tax = "2" if l in ("1", "2") else "1"
    item_rows.append((pad(cd, 8), pad(name, 40), l, m, yen(price), tax, end, "1" if i in deleted_items else "0"))
    if i not in deleted_items:
        items.append(dict(cd=pad(cd, 8), price=price, old_price=old_price, end=end))
tables["old_item"] = (["item_cd", "item_name", "cat_l_cd", "cat_m_cd", "price", "tax_kbn", "sale_end_ymd", "del_flg"],
                      item_rows)
bak_rows = [(r[0], r[1], r[2], r[3], yen(int(r[4].replace(",", "")) - 20), r[5], 0, "0") for r in item_rows[:46]]
tables["old_bak_item_2020"] = (tables["old_item"][0], bak_rows)

# ---------------------------------------------------------------- sales
SALES_COLS = ["den_no", "gyo_no", "den_ymd", "br_cd", "cust_cd", "staff_cd", "pay_kbn", "item_cd", "qty",
              "tanka", "kingaku", "cancel_flg"]
PRICE_UP_DATE = dt.date(2024, 4, 1)
for year, n_slip in [(2022, 120), (2023, 130), (2024, 140)]:
    dates = sorted(rand_date(dt.date(year, 1, 4), dt.date(year, 12, 28)) for _ in range(n_slip))
    rows = []
    for den_no, d in enumerate(dates, 1):
        br = rng.choice(["01", "01", "02", "02", "03"])
        staff = [s for s in staff_by_br[br] if s[1] <= d] or staff_by_br[br]
        st = rng.choice(staff)[0]
        cust = rng.choice(cust_alive[br])
        pay = rng.choice(["1", "2", "2", "2", "3"])
        cancel = "1" if rng.random() < 0.04 else "0"
        avail = [it for it in items if it["end"] == 0 or d < dt.datetime.strptime(str(it["end"]), "%Y%m%d").date()]
        k = rng.choices([1, 2, 3, 4], weights=[35, 35, 20, 10])[0]
        gyo = 0
        for it in rng.sample(avail, k):
            gyo += 10 if rng.random() > 0.1 else 20  # thỉnh thoảng nhảy số (dòng đã bị xóa)
            price = it["old_price"] if d < PRICE_UP_DATE else it["price"]
            qty = rng.choice([1, 1, 1, 2, 2, 3, 5, 10])
            rows.append((den_no, gyo, ymd(d), br, cust, st, pay, it["cd"], qty, yen(price), yen(price * qty), cancel))
    rng.shuffle(rows)  # hệ thống cũ không đảm bảo thứ tự lưu
    tables[f"old_sales_{year}"] = (SALES_COLS, rows)

# ---------------------------------------------------------------- targets (千円, 年度 bắt đầu từ tháng 4)
tgt_rows = []
for br in BR_CODES:
    for cd, hire, retired in staff_by_br[br]:
        for nendo in (2023, 2024):
            vals = []
            base = rng.randint(15, 40) * 100
            for m in range(1, 13):
                month_date = dt.date(nendo + (1 if m >= 10 else 0), (m + 2) % 12 + 1, 1)
                if month_date < dt.date(hire.year, hire.month, 1):
                    vals.append(None)
                elif retired == "1" and nendo == 2024 and m > 6:
                    vals.append(None)
                elif rng.random() < 0.04:
                    vals.append(0)
                else:
                    vals.append(base + rng.randint(-5, 5) * 100)
            if any(v is not None for v in vals):
                tgt_rows.append((cd, nendo, *vals))
tables["old_target_monthly"] = (["staff_cd", "nendo"] + [f"tgt_m{m:02d}" for m in range(1, 13)], tgt_rows)

# ---------------------------------------------------------------- stock
stock_rows = []
for r in item_rows:
    q = [None if rng.random() < 0.15 else rng.choice([0] + list(range(1, 200))) for _ in range(3)]
    stock_rows.append((r[0], *q, ymd(rand_date(dt.date(2024, 12, 20), dt.date(2024, 12, 31)))))
tables["old_stock"] = (["item_cd", "qty_tky", "qty_osk", "qty_fko", "upd_ymd"], stock_rows)

# ---------------------------------------------------------------- không dùng
tables["old_tmp_import_20190401"] = (["cust_cd", "cust_name", "tel", "imp_ymd"], [
    (f"{i:05d}", f"{rng.choice(SURNAMES)[0]}　{rng.choice(GIVEN)[0]}", mobile(), 20190401) for i in range(1, 41)])
log_rows = []
t = dt.datetime(2019, 3, 1, 9, 0)
for i in range(1, 151):
    t += dt.timedelta(minutes=rng.randint(5, 600))
    log_rows.append((i, t.strftime("%Y-%m-%d %H:%M:%S"), f"U{rng.randint(1, 24):03d}",
                     rng.choice(["SAL010", "SAL020", "CST010", "ITM010", "BAT900"]),
                     rng.choice(["LOGIN", "UPDATE OK", "INSERT OK", "BATCH START", "BATCH END", "ERROR: timeout"])))
tables["old_sys_log"] = (["log_id", "log_dt", "user_id", "func_id", "msg"], log_rows)


# ---------------------------------------------------------------- output
def lit(v):
    if v is None:
        return "NULL"
    if isinstance(v, (int, float)):
        return repr(v)
    return "'" + str(v).replace("'", "''") + "'"


out = ["-- Dữ liệu hệ thống cũ (sinh tự động). Nạp bằng migration/scripts/init_migration_db.py", "BEGIN;"]
for name, (cols, rows) in tables.items():
    for r in rows:
        out.append(f"INSERT INTO {name} ({', '.join(cols)}) VALUES ({', '.join(lit(v) for v in r)});")
out.append("COMMIT;")
OUT.write_text("\n".join(out) + "\n", encoding="utf-8")
print(f"OK: {OUT} — {len(tables)} bảng, {len(out) - 3} dòng INSERT")
