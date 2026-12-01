# 2026-12-01 補充(見回りの清書分): 機械検証できる項目の確認
#
# なぞなぞ・発想転換の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、情景文に答えの物の名前がないこと(スキルのイラスト方針 10)と、
# 数で確かめられる項目(A114 の合計・A116 の枚数・A111 の文字)を確かめる。
from __future__ import annotations

import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from stock_items import ITEMS

BY_NO = {it["no"]: it for it in ITEMS}
failures: list[str] = []

FORBIDDEN = {
    "A110": ["百", "99", "九十九", "寿"],
    "A111": ["女", "くノ一", "忍"],
    # 鶴は 2026-12-02 の作り直しで外した(動画レビューの注文でカードの行を「鶴=1」にしたため)
    "A112": ["万", "ことわざ"],
    "A113": ["取", "大小", "大きな正方形"],
    "A114": ["地図", "都道府県", "日本", "県"],
    "A115": ["桜", "櫻", "貝", "花", "木"],
    "A116": ["重ね", "入れ子", "中に入"],
}
for no, words in FORBIDDEN.items():
    if no in BY_NO:
        scene = BY_NO[no]["illustration_scene"]
        hit = [w for w in words if w in scene]
        ok = not hit
        print(f"{'OK ' if ok else 'NG '}{no} 情景文に答えの物の名前がない: {'なし' if ok else hit}")
        if not ok:
            failures.append(f"{no}: {hit}")


def check(label: str, ok: bool) -> None:
    print(f"{'OK ' if ok else 'NG '}{label}")
    if not ok:
        failures.append(label)


# A114: 1 都 1 道 2 府 43 県 = 47
check("A114 1+1+2+43 = 47", 1 + 1 + 2 + 43 == 47)
# A116: 3・4・3 で 10 枚。3 枚のコップを 4 枚のコップに重ねると、中の枚数は 3・7・3(すべて奇数・1 枚以上)
cups = [3, 4, 3]
inside = [cups[0], cups[1] + cups[2], cups[2]]
check("A116 3+4+3 = 10 枚", sum(cups) == 10)
check("A116 重ねた後の中の枚数がすべて奇数で 1 枚以上", all(n % 2 == 1 and n >= 1 for n in inside))
# A116: 重ねずに奇数 3 つで 10 枚にはできない(全列挙)
no_plain = not any(a + b + c == 10 for a in range(1, 10, 2) for b in range(1, 10, 2) for c in range(1, 10, 2))
check("A116 重ねない分け方では奇数 3 つで 10 枚にならない", no_plain)
# A111: 答えの 3 文字が、ひらがな・カタカナ・漢数字の順
check("A111 く=ひらがな・ノ=カタカナ・一=漢数字", "ぁ" <= "く" <= "ん" and "ァ" <= "ノ" <= "ヶ" and "一" in "一二三四五六七八九十")
# A113: 田の字 = 外わく 8 本 + 十字 4 本 = 12 本。2 本取ると 10 本 = 外わく 8 + 小さい正方形の内側 2
check("A113 12 − 2 = 10 = 外わく 8 + 内側 2", 12 - 2 == 8 + 2)

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
