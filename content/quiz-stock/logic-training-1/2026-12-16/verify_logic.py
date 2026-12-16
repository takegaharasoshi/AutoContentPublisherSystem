# 2026-12-16 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞ・水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、OK のときの注文が文面に入っていることと、
# 情景文・問題文・つかみに答えの物・答えを連想させる言葉が入っていないことを確かめる。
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


# A124(綱引き): 注文 = 「運動会」を外す・絵はリングで後ろへ下がるほうが勝ち
no_words("A124", ("question", "illustration_scene", "hint", "hook"), ("綱", "つな", "ロープ", "引"))
it = BY_NO.get("A124")
if it:
    check("運動会" not in it["question"] and "だれもがやったことのある勝負" in it["question"], "A124 問題文から「運動会」を外し、注文の言い回しにした")
    check("リング" in it["illustration_scene"] and "後ろへ下が" in it["illustration_scene"] and "前へ進" in it["illustration_scene"], "A124 情景文にリングと、後ろへ下がる・前へ進む選手がある(注文)")

# A125(ズボン): 注文 = 食事の別解をふさぐ
no_words("A125", ("question", "illustration_scene", "hint", "hook"), ("ズボン", "パンツ", "足", "脚", "はく", "はき"))
it = BY_NO.get("A125")
if it:
    check("体の中の話ではない" in it["question"] and "そのままの姿で" in it["question"], "A125 問題文で食事の別解をふさいだ(注文)")

# A126(かくれんぼ): 注文 = 最後の一文を外す
no_words("A126", ("question", "illustration_scene", "hook"), ("かくれ", "隠", "鬼", "見つ"))
it = BY_NO.get("A126")
if it:
    check("さがされ" not in it["question"] and "最後" not in it["question"], "A126 問題文から最後の一文を外した(注文)")
    check("人物は描かない" in it["illustration_scene"], "A126 情景文に人物を描かない指定がある")

# C120(帰ってきた飛行機): 注文 = 「どっち?」を「補強すべき場所はどこ」に
no_words("C120", ("question", "illustration_scene", "hint", "hook"), ("戻れな", "帰れな", "墜", "撃"))
it = BY_NO.get("C120")
if it:
    check("どっち" not in it["question"] and "鉄板で補強すべき場所はどこ" in it["question"], "C120 問題文の結びを注文の形にした")

# C121(つぼに落ちた 2 匹): 答えの言葉が問題文・情景文・ヒント・つかみにない
no_words("C121", ("question", "illustration_scene", "hint", "hook"), ("バター", "固ま", "かき回", "かきまわ", "足場"))

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
