# 2026-11-29 補充(見回りの清書分): 機械検証できる問題の答え合わせ
#
# なぞなぞ・とんち・水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは全列挙・情景文の描かない指定など、単純に確かめられるものだけを検証する。
from __future__ import annotations

import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from stock_items import ITEMS

BY_NO = {it["no"]: it for it in ITEMS}
failures: list[str] = []


def check(no: str, label: str, ok: bool, detail: str) -> None:
    """1 件の検証結果を記録して表示する。

    Args:
        no: 問題番号。
        label: 検証項目名。
        ok: 検証が通ったか。
        detail: 表示する計算・列挙の要約。
    """
    mark = "OK " if ok else "NG "
    print(f"{mark}{no} {label}: {detail}")
    if not ok:
        failures.append(f"{no} {label}: {detail}")


# ---------------------------------------------------------------
# A105 木に一画: 答え・解説に挙げた字がすべて 5 画(木 4 画 + 1 画)
# 画数は常用漢字表・康熙字典の画数(本・末・未・札・禾 = 5 画)を表で持つ
# ---------------------------------------------------------------
if "A105" in BY_NO:
    it = BY_NO["A105"]
    strokes = {"木": 4, "本": 5, "末": 5, "未": 5, "札": 5, "禾": 5}
    answers = [c for c in "本末未札" if c in it["answer"]]
    check("A105", "答えに 4 字あり、どれも木 + 1 画", len(answers) == 4 and all(strokes[c] == strokes["木"] + 1 for c in answers), "・".join(answers))
    check("A105", "解説の字も木 + 1 画", all(c in it["explanation"] and strokes[c] == 5 for c in "本末未札禾"), it["explanation"])
    check("A105", "情景文の黒板は「木」と「?」だけ", "「木」" in it["illustration_scene"] and "「?」" in it["illustration_scene"], it["illustration_scene"][:50])

# ---------------------------------------------------------------
# C105 花びん: 犯人 4 通りのうち、本当の発言がちょうど 1 つになるのは C だけ(本当は D)
# ---------------------------------------------------------------
if "C105" in BY_NO:
    sols = []
    for culprit in "ABCD":
        b_true = culprit == "D"
        truth = {"A": culprit == "B", "B": b_true, "C": culprit != "C", "D": not b_true}
        if sum(truth.values()) == 1:
            sols.append((culprit, [k for k, v in truth.items() if v]))
    check("C105", "犯人が一意に C・本当は D だけ", sols == [("C", ["D"])] and BY_NO["C105"]["answer"].startswith("C"), f"解 = {sols}")
    q = BY_NO["C105"]["question"]
    check("C105", "問題文に 4 つの発言がある", all(w in q for w in ["A「Bだ」", "B「Dだ」", "C「ぼくじゃない」", "D「Bはうそをついている」"]), q)

# ---------------------------------------------------------------
# 情景文に答えの物の名前を書かない(スキルのイラスト方針 10。否定形でも書かない)
# ---------------------------------------------------------------
FORBIDDEN = {
    "A105": ["本", "末", "未", "札", "禾", "一画", "1画"],
    "C105": ["犯人", "うそ", "本当"],
    "A106": ["にらめ", "にらみ", "見つめ", "向かい合"],
    "A107": ["タイヤ", "車", "自転車", "くつ", "靴", "みぞ", "しわ"],
    "A108": ["服", "子", "シャツ", "くつ", "帽子", "背"],
}
for no, words in FORBIDDEN.items():
    if no in BY_NO:
        scene = BY_NO[no]["illustration_scene"]
        hit = [w for w in words if w in scene]
        check(no, "情景文に答えの物の名前がない", not hit, "なし" if not hit else f"含む: {hit}")

if failures:
    print(f"\nNG: {len(failures)} 件")
    for f in failures:
        print(" -", f)
    sys.exit(1)
print("\nOK: 機械検証できる問題はすべて答えと一致")
