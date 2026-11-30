# 2026-11-30 補充(見回りの清書分): 機械検証できる項目の確認
#
# 水平思考の「想定解」は機械検証できない(人間レビューが唯一の砦)。
# ここでは情景文に答えの物の名前がないこと(スキルのイラスト方針 10)だけを確かめる。
from __future__ import annotations

import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from stock_items import ITEMS

BY_NO = {it["no"]: it for it in ITEMS}
failures: list[str] = []

FORBIDDEN = {
    "C106": ["壁", "すみ", "隅", "かど", "角"],
    "C107": ["スプーン", "さじ", "フォーク", "ナイフ", "はし", "食器"],
    "C108": ["牛乳", "ミルク", "卵", "たまご", "パック", "びん"],
    "C109": ["駐車", "パーキング", "車庫", "ガレージ"],
    "C110": ["山", "差し", "はさ", "まぎれ"],
    "C111": ["便器", "モップ", "バケツ", "ぞうきん", "トイレ", "水"],
    "A109": ["カレンダー", "暦", "月", "日めくり", "士", "十一"],
}
for no, words in FORBIDDEN.items():
    if no in BY_NO:
        scene = BY_NO[no]["illustration_scene"]
        hit = [w for w in words if w in scene]
        ok = not hit
        print(f"{'OK ' if ok else 'NG '}{no} 情景文に答えの物の名前がない: {'なし' if ok else hit}")
        if not ok:
            failures.append(f"{no}: {hit}")

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
