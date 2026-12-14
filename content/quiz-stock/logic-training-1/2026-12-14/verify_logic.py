# 2026-12-14 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞ・水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、情景文に書いたカードの行がそろっていることと、
# 情景文・問題文に答えの物・答えを連想させる言葉が入っていないことを確かめる。
from __future__ import annotations

import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from stock_items import ITEMS

BY_NO = {it["no"]: it for it in ITEMS}
failures: list[str] = []


def check(ok: bool, label: str) -> None:
    print(f"{'OK ' if ok else 'NG '}{label}")
    if not ok:
        failures.append(label)


def scene_of(no: str) -> str | None:
    if no not in BY_NO:
        print(f"NG  stock_items.py に {no} がない")
        failures.append(f"missing: {no}")
        return None
    return BY_NO[no]["illustration_scene"]


# A122: カードの 4 行と語呂合わせの数。答えの数・言いかえの言葉が情景文・問題文・ヒントにないこと
scene = scene_of("A122")
if scene is not None:
    GORO = {"肉": ("に", "く"), "花": ("は", "な"), "良い": ("よ", "い")}
    DIGIT = {"に": "2", "く": "9", "は": "8", "な": "7", "よ": "4", "い": "1", "さん": "3", "きゅー": "9"}
    for word, n in (("肉", "29"), ("花", "87"), ("良い", "41")):
        check("".join(DIGIT[k] for k in GORO[word]) == n, f"A122 {word} の読みは {n}")
        check(f"「{word}={n}」" in scene, f"A122 情景文にカードの行「{word}={n}」がある")
    check(DIGIT["さん"] + DIGIT["きゅー"] == "39" and "「ありがとう=?」" in scene, "A122 サンキューは 39・情景文に「ありがとう=?」がある")
    it = BY_NO["A122"]
    for field in ("illustration_scene", "question", "hint", "hook"):
        hit = [w for w in ("39", "サンキュー", "語呂", "英語") if w in it[field]]
        check(not hit, f"A122 {field} に答え・解き方の言葉がない: {'なし' if not hit else hit}")
    check(it["answer"].startswith("39"), "A122 答えが 39 で始まる")
    check(it["question"] == "カードの言葉と数はある法則で繋がっている。「?」に入る数はいくつだ?", "A122 問題文がコメントの文のまま(作り直し)")

# A123: 絵の 4 匹(作り直しでカードの 4 字から動物の絵に替えた)。4 県の名前に 4 字が 1 つずつ入ること。答えの言葉が情景文・問題文・ヒントにないこと
scene = scene_of("A123")
if scene is not None:
    for animal in ("クマ", "ウマ", "小鳥", "シカ"):
        check(animal in scene, f"A123 情景文に {animal} がいる")
    check(not [c for c in "熊馬鹿" if c in scene], "A123 情景文に動物の漢字がない(絵で見せる)")
    check(BY_NO["A123"]["question"] == "この4つの動物に共通している日本の「あるもの」がある。それは何? 犬や猫にはそれがないぞ!", "A123 問題文がコメントの文のまま(作り直し)")
    PREFS = ("北海道 青森 岩手 宮城 秋田 山形 福島 茨城 栃木 群馬 埼玉 千葉 東京 神奈川 新潟 富山 石川 福井 山梨 長野 "
             "岐阜 静岡 愛知 三重 滋賀 京都 大阪 兵庫 奈良 和歌山 鳥取 島根 岡山 広島 山口 徳島 香川 愛媛 高知 福岡 "
             "佐賀 長崎 熊本 大分 宮崎 鹿児島 沖縄").split()
    check(len(PREFS) == 47, "A123 都道府県の一覧が 47 件")
    ANIMALS = "熊馬鳥鹿犬猫牛豚羊猿虎兎鼠蛇竜龍亀鶴鷹鷲鯨魚虫蜂蝶狐狸狼象猪鶏鴨蛙"
    found = {p: [c for c in p if c in ANIMALS] for p in PREFS}
    found = {p: cs for p, cs in found.items() if cs}
    check(found == {"群馬": ["馬"], "鳥取": ["鳥"], "熊本": ["熊"], "鹿児島": ["鹿"]},
          f"A123 動物の漢字が入る県は 4 つだけ: {found}")
    it = BY_NO["A123"]
    for field in ("illustration_scene", "question", "hint", "hook"):
        hit = [w for w in ("都道府県", "県", "地図", "熊本", "群馬", "鳥取", "鹿児島", "日本列島") if w in it[field]]
        check(not hit, f"A123 {field} に答えの言葉がない: {'なし' if not hit else hit}")
    check("都道府県" in it["answer"], "A123 答えに都道府県が入る")

# C117: 問題文が注文どおり「なぜ、はきかえた?」で終わること。答えの言葉が問題文・情景文にないこと
scene = scene_of("C117")
if scene is not None:
    it = BY_NO["C117"]
    check(it["question"].endswith("なぜ、はきかえた?"), "C117 問題文が「なぜ、はきかえた?」で終わる(注文)")
    check("何と言った" not in it["question"], "C117 問題文に「何と言った」がない(注文)")
    for field in ("question", "illustration_scene", "hook"):
        hit = [w for w in ("仲間", "君より", "相手") if w in it[field]]
        check(not hit, f"C117 {field} に答えの言葉がない: {'なし' if not hit else hit}")
    check("後ろ姿" in scene and "顔と、" in scene, "C117 情景文に後ろ姿・顔を描かない指定がある")
    check("アスファルト" in scene and "峠道" in scene and scene.count("ごつごつした") == 2, "C117 情景文が峠道・ごつごつした登山靴 2 足(作り直し)")
    check("大きなクマがはっきり見える" in scene and "小さく" not in scene, "C117 情景文のクマが大きくはっきり見える(作り直し 2 回目)")

# C118: 情景文に札の 4 字があること。答えの言葉が問題文・情景文にないこと
scene = scene_of("C118")
if scene is not None:
    it = BY_NO["C118"]
    check("「犬に注意」" in scene and "顔は描かない" in scene, "C118 情景文に札の 4 字・顔を描かない指定がある")
    for field in ("question", "illustration_scene", "hook"):
        hit = [w for w in ("踏", "ふま") if w in it[field]]
        check(not hit, f"C118 {field} に答えの言葉がない: {'なし' if not hit else hit}")

# C119: 注文どおり情景文に斧があること。答え(とぐ・とぐ道具)が問題文・情景文・ヒントにないこと
scene = scene_of("C119")
if scene is not None:
    it = BY_NO["C119"]
    check(scene.count("斧") >= 2, "C119 情景文に斧が出る(注文)")
    for field in ("question", "illustration_scene", "hint", "hook"):
        hit = [w for w in ("とい", "とぐ", "研", "砥石", "切れ味") if w in it[field]]
        check(not hit, f"C119 {field} に答えの言葉がない: {'なし' if not hit else hit}")
    check("斧" not in it["question"], "C119 問題文に斧が出ない(絵で見せる)")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
