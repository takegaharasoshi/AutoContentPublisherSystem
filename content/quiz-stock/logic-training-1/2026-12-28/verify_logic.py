# 2026-12-28 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞの「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、問題文・ヒント・つかみ・情景文に答えの言葉がないことと、札の裏の色の割合を全列挙で確かめる。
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

# A133(そろばん): 答え・玉・けた・計算の言葉がない
no_words("A133", VISIBLE, ("そろばん", "玉", "けた", "桁", "計算", "数え", "はじ"))
# A134(磁石): 答え・極・金属の言葉がない
no_words("A134", VISIBLE, ("磁", "マグネット", "極", "鉄", "金属", "引き合", "反発"))
# C129(札): 答えの数え方を、ヒント・つかみ・情景文で言っていない
no_words("C129", ("hint", "hook", "illustration_scene"), ("面が3", "2倍", "得", "両面"))

# C129: 札 3 枚 × 置き方 2 通りの 6 通りを全列挙し、赤い面が見えた場合に裏が赤の割合を数える
seen_red = [back for front_back in (("赤", "赤"), ("白", "白"), ("赤", "白"))
            for front, back in (front_back, front_back[::-1]) if front == "赤"]
check(len(seen_red) == 3 and seen_red.count("赤") == 2, f"C129 赤が見える 3 通りのうち、裏も赤は {seen_red.count('赤')} 通り")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
