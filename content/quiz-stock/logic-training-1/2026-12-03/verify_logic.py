# 2026-12-03 補充(見回りの清書分): 機械検証できる項目の確認
#
# とんち・水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは、情景文に答えの物の名前がないこと(スキルのイラスト方針 10)を確かめる。
# 今回の 4 問(C112〜C115)に、数で確かめられる項目はない。
from __future__ import annotations

import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from stock_items import ITEMS

BY_NO = {it["no"]: it for it in ITEMS}
failures: list[str] = []

FORBIDDEN = {
    "C112": ["耳", "カレー", "返事", "鍋"],
    "C113": ["貴重", "盗", "宝", "イモ", "芋"],
    "C114": ["かくれ", "隠れ", "机の下", "探", "子ども"],
    "C115": ["肉", "ニワトリ", "鶏", "庫内", "中身"],
}
for no, words in FORBIDDEN.items():
    if no in BY_NO:
        scene = BY_NO[no]["illustration_scene"]
        hit = [w for w in words if w in scene]
        ok = not hit
        print(f"{'OK ' if ok else 'NG '}{no} 情景文に答えの物の名前がない: {'なし' if ok else hit}")
        if not ok:
            failures.append(f"{no}: {hit}")

missing = sorted(set(FORBIDDEN) - set(BY_NO))
if missing:
    print(f"NG  stock_items.py にない番号: {missing}")
    failures.append(f"missing: {missing}")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
