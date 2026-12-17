"""Sinh db/seed.sql và answers/bug_catalog.md (seed cố định => kết quả luôn giống nhau).

⚠️ File này chứa logic cài lỗi — là "đáp án". Chỉ chạy lại khi muốn sinh lại dữ liệu:
    python answers/generator/generate_data.py
"""
import random
import datetime as dt
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SEED_FILE = ROOT / "db" / "seed.sql"
CATALOG_FILE = ROOT / "answers" / "bug_catalog.md"

rng = random.Random(20241217)

SURNAMES = [
    ("佐藤", "サトウ", "sato"), ("鈴木", "スズキ", "suzuki"), ("高橋", "タカハシ", "takahashi"),
    ("田中", "タナカ", "tanaka"), ("伊藤", "イトウ", "ito"), ("渡辺", "ワタナベ", "watanabe"),
    ("山本", "ヤマモト", "yamamoto"), ("中村", "ナカムラ", "nakamura"), ("小林", "コバヤシ", "kobayashi"),
    ("加藤", "カトウ", "kato"), ("吉田", "ヨシダ", "yoshida"), ("山田", "ヤマダ", "yamada"),
    ("佐々木", "ササキ", "sasaki"), ("山口", "ヤマグチ", "yamaguchi"), ("松本", "マツモト", "matsumoto"),
    ("井上", "イノウエ", "inoue"), ("木村", "キムラ", "kimura"), ("林", "ハヤシ", "hayashi"),
    ("斎藤", "サイトウ", "saito"), ("清水", "シミズ", "shimizu"), ("森", "モリ", "mori"),
    ("池田", "イケダ", "ikeda"), ("橋本", "ハシモト", "hashimoto"), ("石川", "イシカワ", "ishikawa"),
]
GIVEN = [
    ("太郎", "タロウ", "taro"), ("花子", "ハナコ", "hanako"), ("健太", "ケンタ", "kenta"),
    ("美咲", "ミサキ", "misaki"), ("翔太", "ショウタ", "shota"), ("陽子", "ヨウコ", "yoko"),
    ("大輔", "ダイスケ", "daisuke"), ("由美", "ユミ", "yumi"), ("拓也", "タクヤ", "takuya"),
    ("さくら", "サクラ", "sakura"), ("直樹", "ナオキ", "naoki"), ("恵子", "ケイコ", "keiko"),
    ("誠", "マコト", "makoto"), ("愛", "アイ", "ai"), ("浩二", "コウジ", "koji"),
    ("真由美", "マユミ", "mayumi"), ("亮", "リョウ", "ryo"), ("彩", "アヤ", "aya"),
    ("修", "オサム", "osamu"), ("優子", "ユウコ", "yuko"), ("蓮", "レン", "ren"), ("結衣", "ユイ", "yui"),
]
AREAS = [
    ("東京都", "渋谷区", "150"), ("東京都", "新宿区", "160"), ("東京都", "世田谷区", "154"),
    ("東京都", "品川区", "141"), ("大阪府", "大阪市北区", "530"), ("大阪府", "堺市堺区", "590"),
    ("神奈川県", "横浜市西区", "220"), ("神奈川県", "川崎市中原区", "211"), ("愛知県", "名古屋市中区", "460"),
    ("福岡県", "福岡市博多区", "812"), ("北海道", "札幌市中央区", "060"), ("京都府", "京都市下京区", "600"),
    ("兵庫県", "神戸市中央区", "650"), ("宮城県", "仙台市青葉区", "980"), ("埼玉県", "さいたま市大宮区", "330"),
    ("千葉県", "千葉市中央区", "260"), ("広島県", "広島市中区", "730"),
]
TOWNS = ["本町", "栄町", "中央", "緑町", "旭町", "桜木町", "若葉", "日吉町", "青葉台", "東町", "西町", "南町"]
BUILDINGS = [None, None, None, "グランドハイツ", "サンシャインマンション", "コーポ桜", "メゾン緑"]

PRODUCTS = [
    ("有機緑茶ティーバッグ 20袋", "食品", 498), ("コーヒー豆 ブレンド 200g", "食品", 1280),
    ("玄米 5kg", "食品", 2980), ("北海道産はちみつ 300g", "食品", 1580), ("煎餅詰め合わせ", "食品", 980),
    ("抹茶ラテの素", "食品", 680), ("天然だしパック", "食品", 798), ("紀州梅干し 500g", "食品", 1980),
    ("沖縄産黒糖", "食品", 350), ("インスタント味噌汁 10食", "食品", 598), ("わさび漬け", "食品", 520),
    ("ミネラルウォーター 2L×6本", "飲料", 780), ("炭酸水 500ml×24本", "飲料", 1980),
    ("緑茶 525ml×24本", "飲料", 2380), ("野菜ジュース 200ml×12本", "飲料", 1180), ("甘酒 1L", "飲料", 548),
    ("麦茶 2L×6本", "飲料", 980), ("ほうじ茶 600ml×24本", "飲料", 2280),
    ("洗濯洗剤 詰替 1.5kg", "日用品", 698), ("食器用洗剤 600ml", "日用品", 298),
    ("ハンドソープ 詰替", "日用品", 398), ("トイレットペーパー 12ロール", "日用品", 598),
    ("ティッシュ 5箱", "日用品", 448), ("歯ブラシ 3本組", "日用品", 328), ("シャンプー 詰替", "日用品", 880),
    ("不織布マスク 50枚", "日用品", 598),
    ("ボールペン 黒 10本", "文具", 880), ("大学ノート A5 5冊", "文具", 550), ("付箋 75mm 6色", "文具", 420),
    ("消しゴム 3個", "文具", 198), ("クリアファイル A4 10枚", "文具", 480), ("修正テープ 2個", "文具", 396),
    ("万年筆 入門用", "文具", 3300), ("筆ペン", "文具", 495),
    ("USB充電器 2ポート", "家電", 1980), ("ワイヤレスイヤホン", "家電", 4980), ("電気ケトル 0.8L", "家電", 3480),
    ("LEDデスクライト", "家電", 4280), ("モバイルバッテリー 10000mAh", "家電", 2980),
    ("電動歯ブラシ", "家電", 5980), ("卓上加湿器", "家電", 3980), ("ヘアドライヤー", "家電", 4580),
    ("綿Tシャツ 白 M", "衣料", 1490), ("靴下 3足組", "衣料", 980), ("防寒手袋", "衣料", 1280),
    ("ウールマフラー", "衣料", 2980), ("ルームソックス", "衣料", 790), ("撥水パーカー", "衣料", 4990),
    ("エコバッグ", "衣料", 690), ("ハンカチ 2枚組", "衣料", 880),
]
PAYMENTS = ["クレジットカード", "クレジットカード", "銀行振込", "代金引換", "コンビニ払い"]
PRICE_REVISION_DATE = dt.date(2024, 4, 1)

catalog = []  # (table, key, loại lỗi, mô tả)


def bug(table, key, kind, desc):
    catalog.append((table, key, kind, desc))


# ---------------------------------------------------------------- products
products = []
for i, (name, cat, price) in enumerate(PRODUCTS, 1):
    products.append(dict(product_code=f"P{i:04d}", product_name=name, category=cat,
                         unit_price=price, is_active=1))
for p in rng.sample(products, 4):
    p["is_active"] = 0
old_price = {}
for p in rng.sample(products, 6):
    old_price[p["product_code"]] = p["unit_price"] - rng.choice([20, 50, 100, 200])
prod_by_code = {p["product_code"]: p for p in products}


# --------------------------------------------------------------- customers
def make_address():
    pref, city, p3 = rng.choice(AREAS)
    postal = f"{p3}-{rng.randint(1, 99):04d}"
    addr = f"{city}{rng.choice(TOWNS)}{rng.randint(1, 5)}丁目{rng.randint(1, 30)}-{rng.randint(1, 20)}"
    b = rng.choice(BUILDINGS)
    if b:
        addr += f" {b}{rng.randint(1, 9)}0{rng.randint(1, 5)}"
    return dict(postal_code=postal, prefecture=pref, address=addr)


N_CUST = 80
combos = [(s, g) for s in SURNAMES for g in GIVEN]
rng.shuffle(combos)
# đảm bảo có ít nhất 1 khách họ 高橋 (dùng cho lỗi dị thể tự 髙橋)
takahashi = next(c for c in combos if c[0][0] == "高橋")
combos.remove(takahashi)
combos.insert(6, takahashi)

customers = {}
for i in range(1, N_CUST + 1):
    (sk, skana, sr), (gk, gkana, gr) = combos[i - 1]
    code = f"C{i:04d}"
    email = None if rng.random() < 0.12 else f"{gr}.{sr}{rng.randint(1, 99)}@example.jp"
    customers[code] = dict(
        customer_code=code, customer_name=f"{sk}　{gk}", customer_kana=f"{skana}　{gkana}",
        email=email, phone=f"0{rng.choice([80, 90, 70])}-{rng.randint(1000, 9999)}-{rng.randint(1000, 9999)}",
        addr=make_address(),
    )

# ------------------------------------------------------------------ orders
N_ORD = 220
start = dt.date(2024, 1, 1)
dates = sorted(start + dt.timedelta(days=rng.randint(0, 354)) for _ in range(N_ORD))
codes = list(customers) + [rng.choice(list(customers)) for _ in range(N_ORD - N_CUST)]
rng.shuffle(codes)

orders = []
for n, (d, c) in enumerate(zip(dates, codes), 1):
    status = "SHIPPED" if d >= dt.date(2024, 12, 10) else "COMPLETED"
    orders.append(dict(order_no=f"ORD{n:05d}", date=d, customer_code=c,
                       status=status, payment=rng.choice(PAYMENTS)))

orders_by_cust = {}
for o in orders:
    orders_by_cust.setdefault(o["customer_code"], []).append(o)

# khách chỉ có 1 đơn và đơn đó bị hủy
single = [c for c, os_ in orders_by_cust.items() if len(os_) == 1]
cancel_only = rng.sample(single, 3)
for c in cancel_only:
    orders_by_cust[c][0]["status"] = "CANCELLED"
multi_orders = [o for o in orders if len(orders_by_cust[o["customer_code"]]) >= 2]
for o in rng.sample(multi_orders, 12):
    o["status"] = "CANCELLED"

# khách đổi địa chỉ: đơn đầu tiên dùng địa chỉ cũ, các đơn sau dùng địa chỉ mới
moved_pool = [c for c, os_ in orders_by_cust.items()
              if sum(o["status"] != "CANCELLED" for o in os_) >= 3]
moved = rng.sample(sorted(moved_pool), 5)
old_addr = {}
for c in moved:
    old_addr[c] = customers[c]["addr"]
    customers[c]["addr"] = make_address()  # địa chỉ mới (hiện tại)

# ------------------------------------------------------------------- lines
lines = []
for o in orders:
    k = rng.choices([1, 2, 3, 4], weights=[35, 35, 20, 10])[0]
    for ln, p in enumerate(rng.sample(products, k), 1):
        code = p["product_code"]
        price = old_price[code] if code in old_price and o["date"] < PRICE_REVISION_DATE else p["unit_price"]
        qty = rng.choice([1, 1, 1, 2, 2, 3, 4, 5])
        disc = rng.choice(["0", "0", "0", "0", "0", "0.05", "0.1", "0.15", "0.2"])
        exact = Decimal(price) * qty * (1 - Decimal(disc))
        if exact % 1 == Decimal("0.5"):
            disc, exact = "0", Decimal(price) * qty
        amount = int(exact.quantize(Decimal(1), rounding=ROUND_HALF_UP))
        c = customers[o["customer_code"]]
        cust_orders = orders_by_cust[o["customer_code"]]
        addr = old_addr[c["customer_code"]] if (c["customer_code"] in old_addr and o is cust_orders[0]) else c["addr"]
        lines.append(dict(order=o, order_no=o["order_no"], line_no=ln, product_code=code,
                          unit_price=price, quantity=qty, discount_rate=float(disc),
                          exact=exact, line_amount=amount, addr=addr))

lines_by_order = {}
for l in lines:
    lines_by_order.setdefault(l["order_no"], []).append(l)

# ================================================================ TARGET
# ---- customers: thông tin lấy từ đơn mới nhất (đúng đặc tả)
tgt_customers = []
for code, c in customers.items():
    row = {k: c[k] for k in ("customer_code", "customer_name", "customer_kana", "email", "phone")}
    row.update(c["addr"])  # địa chỉ mới nhất
    tgt_customers.append(row)
tc = {r["customer_code"]: r for r in tgt_customers}

valid_orders = [o for o in orders if o["status"] != "CANCELLED"]
n_valid = {c: sum(o["status"] != "CANCELLED" for o in os_) for c, os_ in orders_by_cust.items()}

used_c = set(moved) | set(cancel_only)


def pick_c(pred=lambda c: True):
    pool = sorted(c for c in customers if c not in used_c and pred(c))
    c = rng.choice(pool)
    used_c.add(c)
    return c


# C1: thiếu khách (bù trừ với C2 -> số dòng customers vẫn = nguồn)
c_missing = pick_c(lambda c: n_valid[c] >= 2)
tgt_customers = [r for r in tgt_customers if r["customer_code"] != c_missing]
bug("customers", c_missing, "Thiếu dòng", "Khách bị mất khi migrate; các đơn của khách thành FK mồ côi")

# Khách đổi địa chỉ: A,B lấy địa chỉ cũ; C bị trùng (mới + cũ)
mA, mB, mC = moved[0], moved[1], moved[2]
for m in (mA, mB):
    tc[m].update(old_addr[m])
    bug("customers", m, "Sai giá trị", "Lấy địa chỉ từ đơn CŨ NHẤT thay vì mới nhất (khách đã chuyển nhà)")
dup_row = dict(tc[mC])
dup_row.update(old_addr[mC])
tgt_customers.append(dup_row)
bug("customers", mC, "Trùng khóa", "2 dòng cùng customer_code: 1 dòng địa chỉ mới, 1 dòng địa chỉ cũ "
    "(bù trừ với khách bị thiếu => tổng số dòng vẫn bằng nguồn)")

for sp, desc in [(" ", "Thừa khoảng trắng ASCII ở CUỐI customer_name"),
                 (" ", "Thừa khoảng trắng ASCII ở CUỐI customer_name"),
                 ("L ", "Thừa khoảng trắng ASCII ở ĐẦU customer_name"),
                 ("　", "Thừa khoảng trắng TOÀN GÓC (全角スペース) ở cuối customer_name — TRIM() mặc định không xóa")]:
    c = pick_c()
    if sp.startswith("L"):
        tc[c]["customer_name"] = " " + tc[c]["customer_name"]
    else:
        tc[c]["customer_name"] += sp
    bug("customers", c, "Khoảng trắng thừa", desc)

c = pick_c()
tc[c]["customer_name"] = None
bug("customers", c, "NULL cột bắt buộc", "customer_name = NULL")

c = "C0007"  # khách họ 高橋
used_c.add(c)
tc[c]["customer_name"] = tc[c]["customer_name"].replace("高橋", "髙橋")
bug("customers", c, "Sai giá trị", "Dị thể tự: 高橋 bị đổi thành 髙橋 (lỗi chuyển mã ký tự)")

c = pick_c()
tc[c]["prefecture"] = None
bug("customers", c, "NULL cột bắt buộc", "prefecture = NULL")

for _ in range(2):
    c = pick_c(lambda c: customers[c]["email"] is None)
    tc[c]["email"] = ""
    bug("customers", c, "Sai giá trị (NULL→'')", "email nguồn là NULL nhưng đích lưu chuỗi rỗng ''")

for _ in range(2):
    c = pick_c()
    tc[c]["postal_code"] = tc[c]["postal_code"].replace("-", "")
    bug("customers", c, "Sai định dạng", "postal_code mất dấu gạch: 'NNNNNNN'")
c = pick_c()
tc[c]["postal_code"] = tc[c]["postal_code"].translate(str.maketrans("0123456789-", "０１２３４５６７８９－"))
bug("customers", c, "Sai định dạng", "postal_code dùng chữ số toàn góc (全角)")

tgt_customers.sort(key=lambda r: r["customer_code"])

# ---- products
tgt_products = [dict(p) for p in products]
tp = {p["product_code"]: p for p in tgt_products}
p_bugs = rng.sample([p for p in products if p["product_code"] not in old_price], 3)
p = tp[p_bugs[0]["product_code"]]
s = str(p["unit_price"])
p["unit_price"] = int(s[0] + s[2] + s[1] + s[3:]) if len(s) >= 3 and s[1] != s[2] else p["unit_price"] + 100
bug("products", p["product_code"], "Sai giá trị", f"unit_price sai (gõ nhầm chữ số): {p_bugs[0]['unit_price']} → {p['unit_price']}")
p = tp[p_bugs[1]["product_code"]]
p["category"] = None
bug("products", p["product_code"], "NULL cột bắt buộc", "category = NULL")
p = tp[p_bugs[2]["product_code"]]
p["product_name"] += " "
bug("products", p["product_code"], "Khoảng trắng thừa", "product_name thừa khoảng trắng cuối")
tgt_products.append(dict(product_code="P9001", product_name="テスト商品（削除予定）", category="テスト",
                         unit_price=1, is_active=1))
bug("products", "P9001", "Thừa dòng", "Dữ liệu test còn sót lại, không có trong master")

# ---- orders
def order_total(o):
    return sum(l["line_amount"] for l in lines_by_order[o["order_no"]])


tgt_orders = []
for o in valid_orders:
    tgt_orders.append(dict(order_no=o["order_no"], order_date=o["date"].isoformat(),
                           customer_code=o["customer_code"], order_status=o["status"],
                           payment_method=o["payment"], total_amount=order_total(o)))
to = {r["order_no"]: r for r in tgt_orders}
used_o = {o["order_no"] for o in valid_orders if o["customer_code"] == c_missing}
for o_no in sorted(used_o):
    bug("orders", o_no, "FK không tồn tại", f"customer_code {c_missing} không có trong customers (do khách bị thiếu)")


def pick_o(pred=lambda o: True):
    pool = [o for o in valid_orders if o["order_no"] not in used_o and pred(o)]
    o = rng.choice(pool)
    used_o.add(o["order_no"])
    return o


o_missing = pick_o(lambda o: len(lines_by_order[o["order_no"]]) == 2)
tgt_orders.remove(to[o_missing["order_no"]])
bug("orders", o_missing["order_no"], "Thiếu dòng", "Header đơn bị mất, nhưng 2 dòng chi tiết vẫn được load → "
    "order_items mồ côi. Bù trừ với đơn hủy bị migrate nhầm => số dòng orders vẫn bằng nguồn")

cx = rng.choice([o for o in orders if o["status"] == "CANCELLED" and o["customer_code"] not in cancel_only
                 and o["customer_code"] != c_missing])
tgt_orders.append(dict(order_no=cx["order_no"], order_date=cx["date"].isoformat(),
                       customer_code=cx["customer_code"], order_status=cx["status"],
                       payment_method=cx["payment"], total_amount=order_total(cx)))
bug("orders", cx["order_no"], "Thừa dòng", "Đơn CANCELLED bị migrate nhầm (đặc tả: loại bỏ đơn hủy); không có dòng chi tiết")

for _ in range(2):
    o = pick_o()
    to[o["order_no"]]["order_date"] = o["date"].strftime("%Y/%m/%d")
    bug("orders", o["order_no"], "Sai định dạng ngày", "order_date còn dạng 'YYYY/MM/DD' (chưa chuyển đổi)")
o = pick_o()
to[o["order_no"]]["order_date"] = o["date"].strftime("%Y%m%d")
bug("orders", o["order_no"], "Sai định dạng ngày", "order_date dạng 'YYYYMMDD'")
o = pick_o(lambda o: o["date"].month in (4, 6, 9, 11) and o["date"].day == 30)
to[o["order_no"]]["order_date"] = o["date"].strftime("%Y-%m-31")
bug("orders", o["order_no"], "Ngày không hợp lệ", "order_date là ngày 31 của tháng chỉ có 30 ngày")
o = pick_o(lambda o: o["date"].day == 1 and o["date"].month > 1)
to[o["order_no"]]["order_date"] = (o["date"] - dt.timedelta(days=1)).isoformat()
bug("orders", o["order_no"], "Sai giá trị", "order_date lệch -1 ngày (lỗi múi giờ UTC) → nhảy sang tháng trước")
o = pick_o(lambda o: o["date"].day > 1)
to[o["order_no"]]["order_date"] = (o["date"] - dt.timedelta(days=1)).isoformat()
bug("orders", o["order_no"], "Sai giá trị", "order_date lệch -1 ngày (lỗi múi giờ UTC)")

o = pick_o(lambda o: "0" in o["customer_code"][1:])
bad = o["customer_code"][0] + o["customer_code"][1:].replace("0", "O", 1)
to[o["order_no"]]["customer_code"] = bad
bug("orders", o["order_no"], "FK không tồn tại", f"customer_code gõ nhầm số 0 thành chữ O: {bad}")

o = pick_o(lambda o: order_total(o) >= 1000)
to[o["order_no"]]["total_amount"] = f"{order_total(o):,}"
bug("orders", o["order_no"], "Sai kiểu dữ liệu", f"total_amount lưu dạng TEXT có dấu phẩy: '{order_total(o):,}'")

o = pick_o()
to[o["order_no"]]["total_amount"] = order_total(o) + 1000
bug("orders", o["order_no"], "Sai giá trị", "total_amount lớn hơn tổng chi tiết 1000 yên (lỗi ở header)")

o = pick_o()
to[o["order_no"]]["order_status"] = None
bug("orders", o["order_no"], "NULL cột bắt buộc", "order_status = NULL")

tgt_orders.sort(key=lambda r: r["order_no"])

# ---- order_items
valid_lines = [l for l in lines if l["order"]["status"] != "CANCELLED"]
tgt_items = [dict(order_no=l["order_no"], line_no=l["line_no"], product_code=l["product_code"],
                  quantity=l["quantity"], unit_price=l["unit_price"], discount_rate=l["discount_rate"],
                  line_amount=l["line_amount"]) for l in valid_lines]
ti = {(r["order_no"], r["line_no"]): r for r in tgt_items}
for l in lines_by_order[o_missing["order_no"]]:
    bug("order_items", f"{l['order_no']}#{l['line_no']}", "FK không tồn tại", "order_no không có trong orders (header bị thiếu)")

used_l = {o_missing["order_no"]}  # theo order_no


def pick_l(pred):
    pool = [l for l in valid_lines if l["order_no"] not in used_l and pred(l)]
    l = rng.choice(pool)
    used_l.add(l["order_no"])
    return l


def nlines(l):
    return len(lines_by_order[l["order_no"]])


for pred, desc in [(lambda l: l["line_no"] == 1 and nlines(l) >= 2, "Thiếu dòng chi tiết số 1 (tạo lỗ hổng line_no)"),
                   (lambda l: l["line_no"] == 2 and nlines(l) >= 3, "Thiếu dòng chi tiết ở giữa (tạo lỗ hổng line_no)"),
                   (lambda l: l["line_no"] == nlines(l) and nlines(l) >= 2, "Thiếu dòng chi tiết cuối cùng (không tạo lỗ hổng)")]:
    l = pick_l(pred)
    tgt_items.remove(ti[(l["order_no"], l["line_no"])])
    bug("order_items", f"{l['order_no']}#{l['line_no']}", "Thiếu dòng", desc)

l = pick_l(lambda l: nlines(l) >= 2)
tgt_items.append(dict(ti[(l["order_no"], l["line_no"])]))
bug("order_items", f"{l['order_no']}#{l['line_no']}", "Trùng khóa", "Dòng bị load 2 lần (trùng hoàn toàn)")

l = pick_l(lambda l: True)
n = nlines(l) + 1
p = rng.choice(products)
tgt_items.append(dict(order_no=l["order_no"], line_no=n, product_code=p["product_code"], quantity=1,
                      unit_price=p["unit_price"], discount_rate=0.0, line_amount=p["unit_price"]))
bug("order_items", f"{l['order_no']}#{n}", "Thừa dòng", "Dòng không có ở nguồn (line_no nối tiếp nên không tạo lỗ hổng)")

l = pick_l(lambda l: True)
ti[(l["order_no"], l["line_no"])]["product_code"] = "P0999"
bug("order_items", f"{l['order_no']}#{l['line_no']}", "FK không tồn tại", "product_code P0999 không có trong products")

for _ in range(4):
    l = pick_l(lambda l: Decimal("0.55") <= l["exact"] % 1 <= Decimal("0.95"))
    ti[(l["order_no"], l["line_no"])]["line_amount"] = int(l["exact"])
    bug("order_items", f"{l['order_no']}#{l['line_no']}", "Lỗi làm tròn",
        f"line_amount bị cắt bỏ phần thập phân ({l['exact']} → {int(l['exact'])}, đúng là {l['line_amount']})")

for _ in range(2):
    l = pick_l(lambda l: l["unit_price"] != prod_by_code[l["product_code"]]["unit_price"])
    mp = prod_by_code[l["product_code"]]["unit_price"]
    r = ti[(l["order_no"], l["line_no"])]
    r["unit_price"] = mp
    r["line_amount"] = int((Decimal(mp) * l["quantity"] * (1 - Decimal(str(l["discount_rate"])))).quantize(1, ROUND_HALF_UP))
    bug("order_items", f"{l['order_no']}#{l['line_no']}", "Sai giá trị",
        f"unit_price lấy giá master hiện hành ({mp}) thay vì giá lúc đặt hàng ({l['unit_price']}); line_amount tính lại theo giá sai")

l = pick_l(lambda l: True)
ti[(l["order_no"], l["line_no"])]["quantity"] = None
bug("order_items", f"{l['order_no']}#{l['line_no']}", "NULL cột bắt buộc", "quantity = NULL (line_amount vẫn giữ giá trị)")

l = pick_l(lambda l: l["discount_rate"] == 0.1)
ti[(l["order_no"], l["line_no"])]["discount_rate"] = "10%"
bug("order_items", f"{l['order_no']}#{l['line_no']}", "Sai kiểu dữ liệu", "discount_rate lưu TEXT '10%' thay vì số 0.1")

tgt_items.sort(key=lambda r: (r["order_no"], r["line_no"]))
# đưa dòng trùng xuống cuối, giống như bị load lại lần 2
seen, dups = set(), []
for r in list(tgt_items):
    k = (r["order_no"], r["line_no"])
    if k in seen:
        tgt_items.remove(r)
        dups.append(r)
    seen.add(k)
tgt_items.extend(dups)


# ================================================================ OUTPUT
def lit(v):
    if v is None:
        return "NULL"
    if isinstance(v, (int, float)):
        return repr(v)
    return "'" + str(v).replace("'", "''") + "'"


def inserts(table, cols, rows):
    out = []
    for r in rows:
        out.append(f"INSERT INTO {table} ({', '.join(cols)}) VALUES ({', '.join(lit(r[c]) for c in cols)});")
    return out


src_rows = []
for l in lines:
    o = l["order"]
    c = customers[o["customer_code"]]
    p = prod_by_code[l["product_code"]]
    src_rows.append(dict(
        order_no=l["order_no"], line_no=l["line_no"], order_date=o["date"].strftime("%Y/%m/%d"),
        order_status=o["status"], payment_method=o["payment"], customer_code=c["customer_code"],
        customer_name=c["customer_name"], customer_kana=c["customer_kana"], email=c["email"], phone=c["phone"],
        postal_code=l["addr"]["postal_code"], prefecture=l["addr"]["prefecture"], address=l["addr"]["address"],
        product_code=p["product_code"], product_name=p["product_name"], category=p["category"],
        unit_price=l["unit_price"], quantity=l["quantity"], discount_rate=l["discount_rate"],
        line_amount=l["line_amount"]))

SRC_COLS = ["order_no", "line_no", "order_date", "order_status", "payment_method", "customer_code",
            "customer_name", "customer_kana", "email", "phone", "postal_code", "prefecture", "address",
            "product_code", "product_name", "category", "unit_price", "quantity", "discount_rate", "line_amount"]
PROD_COLS = ["product_code", "product_name", "category", "unit_price", "is_active"]
CUST_COLS = ["customer_code", "customer_name", "customer_kana", "email", "phone", "postal_code", "prefecture", "address"]
ORD_COLS = ["order_no", "order_date", "customer_code", "order_status", "payment_method", "total_amount"]
ITEM_COLS = ["order_no", "line_no", "product_code", "quantity", "unit_price", "discount_rate", "line_amount"]

sql = ["-- Dữ liệu sinh tự động. Không sửa tay — chạy scripts/init_db.py để nạp.", "BEGIN;"]
sql += inserts("src_product_master", PROD_COLS, products)
sql += inserts("src_order_lines", SRC_COLS, src_rows)
sql += inserts("customers", CUST_COLS, tgt_customers)
sql += inserts("products", PROD_COLS, tgt_products)
sql += inserts("orders", ORD_COLS, tgt_orders)
sql += inserts("order_items", ITEM_COLS, tgt_items)
sql.append("COMMIT;")
SEED_FILE.write_text("\n".join(sql) + "\n", encoding="utf-8")

md = ["# Danh sách lỗi đã cài (バグ一覧) — ⚠️ SPOILER", "",
      "File này được sinh tự động bởi `answers/generator/generate_data.py`.", "",
      f"- Số dòng nguồn: {len(src_rows)} dòng đơn hàng / {len(orders)} đơn / {len(customers)} khách / {len(products)} sản phẩm",
      f"- Đơn CANCELLED ở nguồn: {len(orders) - len(valid_orders)} (trong đó 3 khách chỉ có đơn hủy: {', '.join(sorted(cancel_only))})",
      f"- Khách đổi địa chỉ (hợp lệ, không phải lỗi): {', '.join(sorted(moved))}",
      f"- Sản phẩm đổi giá từ {PRICE_REVISION_DATE} (đơn trước ngày này dùng giá cũ — hợp lệ): {', '.join(sorted(old_price))}",
      "", "| # | Bảng | Khóa | Loại lỗi | Mô tả |", "|---|---|---|---|---|"]
for i, (t, k, kind, desc) in enumerate(catalog, 1):
    md.append(f"| {i} | {t} | {k} | {kind} | {desc} |")
md += ["", "## Các trường hợp lỗi bù trừ (số dòng vẫn khớp)", "",
       f"- **customers**: thiếu `{c_missing}` + trùng `{mC}` → COUNT(*) = số khách nguồn.",
       f"- **orders**: thiếu `{o_missing['order_no']}` + thừa đơn hủy `{cx['order_no']}` → COUNT(*) = số đơn hợp lệ ở nguồn.",
       "- **order_items**: thiếu 3, trùng 1, thừa 1 → chỉ lệch -1, che giấu 5 lỗi.", ""]
CATALOG_FILE.write_text("\n".join(md), encoding="utf-8")
print(f"OK: {SEED_FILE} ({len(sql)} dòng SQL), {len(catalog)} lỗi -> {CATALOG_FILE}")
