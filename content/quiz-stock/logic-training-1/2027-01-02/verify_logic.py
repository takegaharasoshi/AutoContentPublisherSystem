# 2027-01-02 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞの「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、問題文・ヒント・つかみ・情景文に答えの言葉がないことを確かめる。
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


def no_words(no: str, fields: tuple[str, ...], words: tuple[str, ...]) -> None:
    """Check that none of the answer words appear in the given fields."""
    if no not in BY_NO:
        check(False, f"stock_items.py に {no} がある")
        return
    for field in fields:
        hit = [w for w in words if w in BY_NO[no][field]]
        check(not hit, f"{no} {field} に答えの言葉がない: {hit or 'なし'}")


VISIBLE = ("question", "hint", "hook", "illustration_scene")

# A142(本の数え方): 一本〜六本の読みから並びを作り、情景文の 1 行と答えに合わせる
reading = ["いっぽん", "にほん", "さんぼん", "よんほん", "ごほん", "ろっぽん"]
ends = [r[-2:] for r in reading]
check("・".join(ends[:5] + ["?"]) in BY_NO["A142"]["illustration_scene"], f"A142 黒板の 1 行が数え方と合う: {ends}")
check(BY_NO["A142"]["answer"].startswith(ends[5]), "A142 6 番目は「ぽん」")
no_words("A142", VISIBLE, ("一本", "六本", "本", "鉛筆", "えんぴつ", "数え方"))

# A143(鍵盤): ド〜シの 12 鍵の色。6 番目(ファ)が「?」
keys = "".join("黒" if n in (1, 3, 6, 8, 10) else "白" for n in range(12))
scene = BY_NO["A143"]["illustration_scene"]
check("・".join(keys[:5]) in scene and "・".join(keys[6:]) in scene, f"A143 情景文の並びが鍵盤と合う: {keys}")
check(keys[5] == "白" and BY_NO["A143"]["answer"].startswith("白"), "A143 6 番目は白")
no_words("A143", VISIBLE, ("ピアノ", "鍵盤", "けんばん", "オルガン", "楽器"))

# A144(税率): 足し算の続き(13)と答え(10)がちがう
check(3 + 5 == 8 and 5 + 8 == 13 and BY_NO["A144"]["answer"].startswith("10"), "A144 足し算なら 13・答えは 10")
no_words("A144", VISIBLE, ("税", "%", "10", "お金"))

# C134(はかりと指): ヒント・つかみに答えの言葉がない(問題文の「増える」は 3 択)
no_words("C134", ("hint", "hook", "illustration_scene"), ("増え", "重く", "押", "浮"))

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
