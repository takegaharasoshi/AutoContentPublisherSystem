# 2026-12-24 補充(見回りの清書分): 機械検証できる項目の確認
#
# 直感の問題の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、問題文・ヒント・つかみ・情景文に答えの言葉がないことと、ほうきの重さ・カードの選び方の答えを計算と全列挙で確かめる。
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

# C126(ほうき): 遠さ・重さの答えに当たる言葉を、ヒント・つかみ・情景文で言っていない
no_words("C126", ("hint", "hook", "illustration_scene"), ("短い", "ブラシの方が重い", "てこ", "遠"))
# C127(カード): めくるカードの答えを、ヒント・つかみで言っていない
no_words("C127", ("hint", "hook"), ("8", "青", "赤", "偶数", "奇数"))
# C128(風船): 向きの答えを、ヒント・つかみ・情景文で言っていない
no_words("C128", ("hint", "hook", "illustration_scene"), ("前へ", "後ろ", "逆", "軽い"))

# C126: 柄(細い棒)とブラシ(先の短い塊)のほうきを、つり合う所で切ると、ブラシの側が重い
parts = [(1.2 * i / 1000, 0.4 / 1000) for i in range(1000)] + [(1.2 + 0.2 * i / 1000, 0.5 / 1000) for i in range(1000)]
center = sum(x * m for x, m in parts) / sum(m for _, m in parts)
handle = sum(m for x, m in parts if x < center)
brush = sum(m for x, m in parts if x >= center)
check(brush > handle and center > 1.4 - center, f"C126 ブラシの側が短くて重い(柄の側 {handle:.2f} < ブラシの側 {brush:.2f})")

# C127: 裏が何かで決まりが破れうるカードを全列挙する(数字の裏は赤か青、色の裏は偶数か奇数)
def can_break(card: str) -> bool:
    """Return whether some hidden side makes the rule 'even implies red' false."""
    if card in ("3", "8"):
        return any(int(card) % 2 == 0 and color != "赤" for color in ("赤", "青"))
    return any(number % 2 == 0 and card != "赤" for number in (3, 8))


need = [c for c in ("3", "8", "赤", "青") if can_break(c)]
check(need == ["8", "青"], f"C127 めくる必要があるカードは 8 と青だけ: {need}")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
