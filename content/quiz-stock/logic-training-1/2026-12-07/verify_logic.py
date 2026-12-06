# 2026-12-07 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞ・水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、情景文に書いたカード・黒板の行がそろっていることと、
# 情景文に答えの物・答えを連想させる言葉が入っていないことを確かめる。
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


# A118: カードの 3 行と、答え・ことわざの言葉が情景文にないこと
scene = scene_of("A118")
if scene is not None:
    for part in ("「1=」", "「2=」", "「3=」", "「?」"):
        check(part in scene, f"A118 情景文にカードの部品 {part} がある")
    hit = [w for w in ("なす", "茄子", "ナス", "富士", "鷹", "タカ", "初夢", "正月") if w in scene]
    check(not hit, f"A118 情景文に答え・ことわざの言葉がない: {'なし' if not hit else hit}")
    check(BY_NO["A118"]["answer"].startswith("なす"), "A118 答えが「なす」で始まる")

# A119: 黒板の 2 行と、答えの字が情景文にないこと。式の部品が実際の字の組み立てと合うこと
scene = scene_of("A119")
if scene is not None:
    for line in ("「虫+文=蚊」", "「?+鳥=クークー」"):
        check(line in scene, f"A119 情景文に黒板の行 {line} がある")
    hit = [w for w in ("九", "鳩", "ハト", "はと") if w in scene]
    check(not hit, f"A119 情景文に答えの字がない: {'なし' if not hit else hit}")
    check(BY_NO["A119"]["answer"].startswith("九"), "A119 答えが「九」で始まる")
    q = BY_NO["A119"]["question"]
    check("九" not in q and "鳩" not in q, "A119 問題文に答えの字がない")

# C116: 情景文に答えの物がないこと
scene = scene_of("C116")
if scene is not None:
    hit = [w for w in ("霊柩", "葬", "ひつぎ", "棺") if w in scene]
    check(not hit, f"C116 情景文に答えの物がない: {'なし' if not hit else hit}")
    q = BY_NO["C116"]["question"]
    check("霊柩" not in q, "C116 問題文に答えの言葉がない")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
