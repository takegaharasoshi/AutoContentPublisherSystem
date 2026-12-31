# 2026-12-31 補充(見回りの清書分): 機械検証できる項目の確認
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

# C130(動く歩道): 床 100m・歩道 100m、歩き 1.5m/s・走り 3m/s・歩道 1m/s で、10 秒走る場所ごとの時間を比べる
walk, run, belt, length, sec = 1.5, 3.0, 1.0, 100.0, 10.0
on_floor = sec + (length - run * sec) / walk + length / (walk + belt)
on_belt = length / walk + sec + (length - (run + belt) * sec) / (walk + belt)
check(on_floor < on_belt, f"C130 床で走る方が早い: 床 {on_floor:.1f} 秒 / 歩道 {on_belt:.1f} 秒")
no_words("C130", ("hint", "hook"), ("床", "歩道", "長く", "運"))

# C131(トースト): 6 つの面を 2 つずつ焼く手順で、3 分・同じパンの両面が同時に焼かれない・全部の面がそろう
steps = [("A表", "B表"), ("A裏", "C表"), ("B裏", "C裏")]
faces = [f for s in steps for f in s]
check(len(steps) == 3 and len(set(faces)) == 6 and all(s[0][0] != s[1][0] for s in steps), "C131 3 分で 3 枚の両面が焼ける")
no_words("C131", ("hint", "hook"), ("片面", "入れかえ", "2枚", "外"))

# C132(かけっこ): 兄 10m/s・弟 9m/s。兄が 110m・弟が 100m
check(110 / 10 < 100 / 9, f"C132 兄が先: 兄 {110 / 10:.2f} 秒 / 弟 {100 / 9:.2f} 秒")
check(abs((90 + 10) / 10 - 90 / 9) < 1e-9, "C132 90 メートル地点で並ぶ")
no_words("C132", ("hint", "hook"), ("兄", "弟", "並", "なら", "抜"))

# C133(10 分おきの電車): 東 = 0 分・西 = 1 分。0.01 分きざみの到着で、次に来る電車を数える
east = sum(1 for k in range(1000) if (10 - k / 100) % 10 <= (1 - k / 100) % 10)
check(abs(east / 1000 - 0.9) < 0.005, f"C133 東行きになる割合: {east / 1000:.3f}")
no_words("C133", VISIBLE, ("1分", "すぐ後", "直後"))

if failures:
    print(f"\nNG: {len(failures)} 件")
    sys.exit(1)
print("\nOK: 機械検証できる項目はすべて通過")
