# 2026-12-29 補充(見回りの清書分): 機械検証できる項目の確認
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

# A135(鉛筆けずり): 答え・道具の動きの言葉がない(「ぐるぐる回る」「つっこむ」は注文で外した)
no_words("A135", VISIBLE, ("鉛筆", "えんぴつ", "けず", "削", "芯", "回る", "つっこ", "文具", "筆箱"))
# A136(ビンゴ): 答え・カードの言葉がない。真ん中の穴の文は注文で外した
no_words("A136", VISIBLE, ("ビンゴ", "カード", "真ん中", "数字のます", "そろ", "大声"))
# A137(クレーンゲーム): 答え・機械の言葉がない。「1本だけ」は注文で外した
no_words("A137", VISIBLE, ("クレーン", "UFO", "キャッチャー", "景品", "アーム", "ゲーム", "1本"))
# A138(靴下): 答え・はく物の言葉がない(絵の靴は 2026-12-30 の作り直しで外した)
no_words("A138", VISIBLE, ("靴", "くつ", "ソックス", "手袋", "はき口", "足", "玄関"))

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
