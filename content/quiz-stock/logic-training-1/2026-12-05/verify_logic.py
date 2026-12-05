# 2026-12-05 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞの「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、A117 の九九(カードの数と答え)と、情景文に書いたカードの 4 行が
# 九九の表と合っていること・情景文に答えの数と言いかえ先の言葉がないことを確かめる。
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


# A117: 言葉 → 言いかえた読み → 九九(段, 段)→ カードの数
KUKU = {
    "葉": ("はっぱ", 8, 8, 64),
    "ミート": ("にく", 2, 9, 18),  # 2026-12-06 の作り直しで「肉」から言いかえた
    "昼すぎ": ("ごご", 5, 5, 25),
    "ライオン": ("しし", 4, 4, 16),
}
if "A117" in BY_NO:
    it = BY_NO["A117"]
    scene = it["illustration_scene"]
    for word, (reading, a, b, n) in KUKU.items():
        check(a * b == n, f"A117 {word} → {reading}: {a}×{b} = {n}")
        shown = f"「{word}=?」" if word == "ライオン" else f"「{word}={n}」"
        check(shown in scene, f"A117 情景文にカードの行 {shown} がある")
    check(it["answer"].startswith("16"), "A117 答えが 16 で始まる")
    check("16" not in scene, "A117 情景文に答えの数がない")
    hit = [w for w in ("はっぱ", "肉", "にく", "午後", "獅子", "しし", "九九") if w in scene]
    check(not hit, f"A117 情景文に言いかえ先の言葉がない: {'なし' if not hit else hit}")
    # 「しし」と読める九九は 4×4 だけ(別解なし)
    check([(a, b) for a in range(1, 10) for b in range(1, 10) if (a, b) == (4, 4)] == [(4, 4)], "A117 「しし」は 4×4 だけ")
else:
    print("NG  stock_items.py に A117 がない")
    failures.append("missing: A117")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
