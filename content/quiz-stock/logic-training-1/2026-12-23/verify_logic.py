# 2026-12-23 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞの「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、問題文・ヒント・つかみ・情景文に答えの言葉がないことと、硬貨 4 枚の配置が条件を満たすことを確かめる。
from __future__ import annotations

import math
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

# A130(ホチキス): 答え・針・とじるの言葉がない。紙は情景文だけ(OK が付いた図の内容のとおり)
no_words("A130", VISIBLE, ("ホチキス", "ホッチキス", "ステープラ", "針", "とじ", "綴", "文具"))
no_words("A130", ("question", "hint", "hook"), ("紙",))

# A131(あみだくじ): 答えの言葉がない。注文「『横棒』と『曲がる』を書かない」は、解説・一言・要旨まで見る
no_words("A131", VISIBLE, ("あみだ", "くじ", "抽選", "線", "当たり"))
no_words("A131", VISIBLE + ("explanation", "coach_comment", "summary"), ("横棒", "曲が", "まがる"))

# A132(硬貨 4 枚): 重ねる・のせるの言葉がない
no_words("A132", VISIBLE, ("重ね", "のせ", "乗せ", "三角", "立体"))

# A132: 半径 1 の硬貨 3 枚を互いに接して置き、4 枚目を重心の真上にのせると、下の 3 枚すべてと面で重なる
R = 1.0
base = [(0.0, 0.0), (2 * R, 0.0), (R, math.sqrt(3) * R)]
for i in range(3):
    for j in range(i + 1, 3):
        check(math.isclose(math.dist(base[i], base[j]), 2 * R), f"A132 下の {i + 1} 枚目と {j + 1} 枚目が接する")
center = (sum(p[0] for p in base) / 3, sum(p[1] for p in base) / 3)
for i, p in enumerate(base, 1):
    check(math.dist(center, p) < 2 * R, f"A132 上の 1 枚が下の {i} 枚目に重なる(中心の間 {math.dist(center, p):.3f} < 2)")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
