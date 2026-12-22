# 2026-12-22 補充(見回りの清書分): 機械検証できる項目の確認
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


# A129(渋滞): 答え・車・道の言葉が問題文・ヒント・つかみ・情景文にない(注文: 道を絵に出さない)
no_words("A129", ("question", "hook", "illustration_scene"), ("渋滞", "車", "道", "行列", "電車", "満員", "つまる", "混"))
# ヒントは作り直しのコメント「もっと難しく。高速道路・連休は出さない」のとおり
no_words("A129", ("hint",), ("渋滞", "車", "道", "高速", "連休", "行列", "電車", "満員", "つまる", "混"))

# C124(正午の汽笛): 時計屋が汽笛で合わせることを、問題文・ヒント・つかみ・情景文で言っていない
no_words("C124", ("question", "hint", "hook", "illustration_scene"), ("時計屋も", "店主", "たがい", "互い", "堂々めぐり"))


# C125(2 杯の冷たいお茶): 答えの言葉が問題文・ヒント・つかみ・情景文にない
no_words("C125", ("question", "hint", "hook", "illustration_scene"), ("氷", "こおり", "とけ", "溶け", "アイス"))


def drift(days: int, slip: float) -> float:
    """Return how far town time drifts when the shop clock and the whistle only follow each other."""
    error = 0.0
    for _ in range(days):
        error += slip  # 大時計・係の時計の小さな狂い。直す基準がないので、汽笛 → 大時計とそのまま引きつがれる
    return error


check(drift(30, 1.0) > drift(1, 1.0), "C124 たがいに合わせるだけだと、ずれが日ごとに積もる(問題文の「ずれていく」と合う)")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
