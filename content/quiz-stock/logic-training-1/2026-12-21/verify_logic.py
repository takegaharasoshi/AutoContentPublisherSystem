# 2026-12-21 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞ・水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、問題文・ヒント・つかみ・情景文に答えの言葉が入っていないことを確かめる。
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
        print(f"NG  stock_items.py に {no} がない")
        failures.append(f"missing: {no}")
        return
    it = BY_NO[no]
    for field in fields:
        hit = [w for w in words if w in it[field]]
        check(not hit, f"{no} {field} に答えの言葉がない: {'なし' if not hit else hit}")


# C123(答えない農夫): 答えの言葉(速さ)が問題文・つかみ・情景文にない。ヒントは「足を見ていた」までで、速さとは言わない
no_words("C123", ("question", "hook", "illustration_scene", "hint"), ("速さ", "速い", "おそい", "遅い", "スピード", "ペース"))
it = BY_NO.get("C123")
if it:
    check("30分" in it["question"] and "30分" in it["explanation"], "C123 問題文と解説の時間(30分)がそろっている")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
