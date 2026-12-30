# 2026-12-30 補充(見回りの清書分): 機械検証できる項目の確認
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

# A139(非常口): 答え・標識の言葉がない
no_words("A139", VISIBLE, ("非常", "標識", "マーク", "緑", "ピクト", "逃げ", "避難"))
# A140(しおり): 答え・本の言葉がない
no_words("A140", VISIBLE, ("しおり", "栞", "本", "ページ", "読", "はさ"))
# A141(歩行者用信号): 答え・道路・色の言葉がない
no_words("A141", VISIBLE, ("信号", "横断", "歩行", "赤", "青", "渡", "道路"))

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
