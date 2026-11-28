# 2026-11-w3 補充: 機械検証できる問題の答え合わせ
#
# なぞなぞ・とんち・水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは漢字の部品・時報の全列挙・情景文の描かない指定など、単純に確かめられるものだけを検証する。
# 今回のバッチに L3(フェルミ推定)は含まれないため、算数の検算セクションはない。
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
# A98 硬貨とお札の数列: 問題文の列 = 日本の硬貨とお札の額面(小さい順)で、? の位置が 2000
# ---------------------------------------------------------------
if "A98" in BY_NO:
    it = BY_NO["A98"]
    money = [1, 5, 10, 50, 100, 500, 1000, 2000, 5000, 10000]
    rows = ["・".join("?" if v == 2000 else str(v) for v in money[:5]), "・".join("?" if v == 2000 else str(v) for v in money[5:])]
    check("A98", "情景文の 2 行が額面の小さい順で ? が 2000 の位置", all(f"「{r}」" in it["illustration_scene"] for r in rows), " / ".join(rows))
    check("A98", "問題文に数字がない(数列は黒板のイラストで見せる)", not any(ch.isdigit() for ch in it["question"]), it["question"])
    check("A98", "答えが 2000", it["answer"].startswith("2000"), it["answer"])

# ---------------------------------------------------------------
# A99 王 → 羊: 答えと解説に 王・羊 がある
# ---------------------------------------------------------------
if "A99" in BY_NO:
    it = BY_NO["A99"]
    check("A99", "答え・解説に 王・羊 がある", all(c in it["answer"] and c in it["explanation"] for c in "王羊"), it["answer"])

# ---------------------------------------------------------------
# C102 金貨の箱: 金貨の場所 3 通りのうち、本当の文がちょうど 1 つになるのは箱 2 だけ
# ---------------------------------------------------------------
if "C102" in BY_NO:
    sols = [g for g in (1, 2, 3) if sum([g == 1, g != 2, g != 1]) == 1]
    check("C102", "本当の文が 1 つだけになる場所が一意", sols == [2] and BY_NO["C102"]["answer"] == "箱2", f"解 = {sols}")

# ---------------------------------------------------------------
# C103 帽子: 白 2・黒 2 の配り方のうち、最後尾が分からず先頭が白のとき真ん中は黒だけ
# ---------------------------------------------------------------
if "C103" in BY_NO:
    from itertools import permutations
    mids = set()
    for wall, last, mid, front in set(permutations("WWBB")):
        last_knows = mid == front  # 前の 2 人が同じ色なら最後尾は自分の色が分かる
        if not last_knows and front == "W":
            mids.add(mid)
    check("C103", "真ん中の色が一意に黒", mids == {"B"} and BY_NO["C103"]["answer"] == "黒", f"真ん中 = {sorted(mids)}")
    sc = BY_NO["C103"]["illustration_scene"]
    check("C103", "情景文で先頭が白い帽子・ほかは「?」", "白い帽子" in sc and "「?」" in sc, sc[:60])
    check("C103", "問題文に先頭の色を書かない(イラストで見せる)", "白なら" not in BY_NO["C103"]["question"] and "前の人" not in BY_NO["C103"]["question"], BY_NO["C103"]["question"])

# ---------------------------------------------------------------
# C104 うそつき: うそつきが 1 人だけで 3 人の発言がつじつまが合うのは B だけ
# ---------------------------------------------------------------
if "C104" in BY_NO and "うそつき" in BY_NO["C104"]["question"]:
    sols = []
    for liar in "ABC":
        truth = {"A": liar == "B", "B": liar == "C", "C": not (liar == "C")}  # C「B の発言はうそ」= B の発言(C はうそつき)が偽
        if all(truth[x] == (x != liar) for x in "ABC"):
            sols.append(liar)
    check("C104", "うそつきが一意", sols == ["B"] and BY_NO["C104"]["answer"] == "B", f"解 = {sols}")
    sc = BY_NO["C104"]["illustration_scene"]
    check("C104", "情景文に指さしの向き(A→B・B→C・C→B)がある", all(w in sc for w in ["Bをまっすぐ指さす", "Cを指さす", "CはBを指さす", "三角形"]), sc[:60])

# ---------------------------------------------------------------
# A101 目は四: 視覚・嗅覚・味覚・聴覚の頭の音と数の対応が解説にある
# ---------------------------------------------------------------
if "A101" in BY_NO:
    ex = BY_NO["A101"]["explanation"]
    check("A101", "解説に 4 つの対応がある", all(w in ex for w in ["視覚", "嗅覚", "味覚", "聴覚", "四", "九", "三", "兆"]), ex)
    sc = BY_NO["A101"]["illustration_scene"]
    check("A101", "情景文に黒板の 4 行がある", all(w in sc for w in ["「目=四」", "「鼻=九」", "「口=三」", "「耳=?」"]), sc[:60])
    check("A101", "問題文に数がない(式は黒板のイラストで見せる)", not any(ch in BY_NO["A101"]["question"] for ch in "0123456789四九三"), BY_NO["A101"]["question"])

# ---------------------------------------------------------------
# 情景文に答えの物の名前を書かない(スキルのイラスト方針 10。否定形でも書かない)
# ---------------------------------------------------------------
FORBIDDEN = {
    "A98": ["お金", "硬貨", "コイン", "札", "財布", "円", "2000"],
    "A99": ["羊", "ひつじ", "角", "しっぽ", "「王」"],
    "A100": ["雪", "白", "冬", "氷", "雲"],
    "A101": ["兆", "聴", "音"],
    "A102": ["貝", "海", "笛", "ほら"],
    "A103": ["写真", "アルバム", "カメラ", "額"],
    "A104": ["スイカ", "すいか", "種", "畑", "皮", "実", "丸"],
    "C101": ["コーヒー", "カップ"],
    "C102": ["金貨", "コイン"],
    "C103": ["黒"],
    "C104": ["焼けあと", "迎え火", "火をつけ", "たいまつ", "枝"],
    "C98": ["バス", "運転", "ハンドル", "乗り物", "車", "電車", "飛行機", "座席"],
    "C99": ["女", "男", "トランプ", "消防", "大工"],
    "C100": ["いす", "イス", "椅子", "ゲーム"],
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
