# 2026-12-20 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞ・水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、情景文・問題文・ヒント・つかみに答えの物・答えを連想させる言葉が
# 入っていないことと、C122 の文字数の決まりが答えと合うことを確かめる。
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


# A127(ファスナー): 答えの物・服・歯の言葉が問題文・情景文・ヒント・つかみにない
no_words("A127", ("question", "illustration_scene", "hint", "hook"), ("ファスナー", "チャック", "ジッパー", "歯", "服", "かばん", "金具", "閉"))

# A128(床屋): 答えの店・髪の言葉が問題文・情景文・ヒント・つかみにない
no_words("A128", ("question", "illustration_scene", "hint", "hook"), ("床屋", "美容", "理容", "髪", "はさみ", "ハサミ", "切", "散髪", "さっぱり"))

# C122(門番の合言葉): 読みの文字数の決まりが、通った 2 例と答えに合う
READING = {12: "じゅうに", 6: "ろく", 3: "さん"}
check(len(READING[12]) == 4 and len(READING[6]) == 2, "C122 通った 2 例(12→4・6→2)が読みの文字数と合う")
check(len(READING[3]) == 2, "C122 答え(3→2)が読みの文字数と合う")
check(12 // 3 == 4 and 6 // 3 == 2 and 3 // 3 == 1, "C122 「3 で割る」だと 12→4・6→2・3→1 になる(追い返された答え = ひっかけの側)")
no_words("C122", ("question", "hint", "hook"), ("文字", "ひらがな", "読み", "読む", "読め", "さん"))
# 情景文は「「?」以外の文字・数字は描かない」の決まり文句に「文字」が入るので、それ以外の言葉で確かめる
no_words("C122", ("illustration_scene",), ("ひらがな", "読み", "読む", "読め", "さん", "看板", "紙"))
it = BY_NO.get("C122")
if it:
    check(it["answer"].startswith("2"), "C122 答えが 2 で始まる")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
