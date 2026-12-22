#!/usr/bin/env python3
"""候補の型ごとの通過率を出すツール(logic-training-1。読み取りだけ)。

今月と前月の候補(週次のディレクトリ ``YYYY-MM-w*`` も含む)を読み、出典メモの「類型:」を
まとまりに寄せて、朝夜別に「判定済み・OK・通過率・未判定・扱い」を出す。見回りが候補を
足す前に使う(補充スキルの A8)。依存は標準ライブラリのみ。

使い方(リポジトリルートから):
    python3 content/quiz-stock/logic-training-1/candidates/type_rate.py [--month YYYY-MM]

集計の規則:
- OK = state が ok / drafting / approved。判定済み = OK + ng / hold / final_ng
- 扱い: 判定済みが MIN_JUDGED 件未満 = ためす / 通過率がスロット全体より低い = 控える /
  それ以外 = 優先。まとまりに入らない「その他」には扱いを付けない
"""
from __future__ import annotations

import argparse
import datetime as dt
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tally import OK_LIKE, SLOT_LABEL, SLOTS, parse_front_matter  # noqa: E402

ROOT = Path(__file__).resolve().parent
MIN_JUDGED = 5
JUDGED_NG = ("ng", "hold", "final_ng")
OTHER = "その他"
# 上から順に照合し、最初に当たったまとまりに入れる。
GROUPS: dict[str, tuple[tuple[str, str], ...]] = {
    "morning": (
        ("英語圏の riddle", r"英語|riddle|rebus"),
        ("漢字", r"漢字"),
        ("法則発見・穴うめ", r"法則|穴うめ"),
        ("あべこべ・逆説", r"あべこべ|逆説"),
        ("参加型", r"参加型"),
        ("絵・図形・マッチ棒", r"視覚|図形|マッチ|判じ"),
        ("擬人化", r"擬人化"),
        ("見立て・たとえ", r"見立て|たとえ|物の形|工程・構造"),
        ("言葉あそび", r"言葉"),
    ),
    "night": (
        ("水平思考・日常の矛盾", r"水平思考|lateral|situation|状況パズル|日常|ありえない要求|場面の見え方"),
        ("小話・笑い話・都市伝説", r"小話|笑い話|ジョーク|落語|都市伝説|うわさ"),
        ("とんち話", r"とんち"),
        ("故事・寓話・昔話・逸話", r"故事|寓話|民話|昔話|逸話|禅|たとえ話|伝説|物語|言い伝え|ことわざ|三国志"),
        ("道具・見分け・測り方", r"道具|実用"),
        ("ひっかけ・論理・直感", r"logic|ひっかけ|直感|条件から|勝ち抜き|定番問題"),
        ("実話・事実", r"実話|fact|数字|通説|コブラ"),
    ),
}


def previous_month(month: str) -> str:
    """Return the month before ``YYYY-MM``."""
    first = dt.date.fromisoformat(f"{month}-01")
    return (first - dt.timedelta(days=1)).strftime("%Y-%m")


def type_label(text: str) -> str:
    """Return the type written in the latest source memo, without its notes."""
    memos = re.findall(r"^- 出典メモ: (.*)$", text, re.M)
    match = re.search(r"類型: ?([^。(（]*)", memos[-1]) if memos else None
    return match[1].strip() if match else ""


def group_of(slot: str, label: str) -> str:
    """Map a free-text type label to its group."""
    for name, pattern in GROUPS[slot]:
        if re.search(pattern, label):
            return name
    return OTHER


def collect(root: Path, months: list[str]) -> dict[str, dict[str, Counter]]:
    """Count candidate states per slot and group for the given months."""
    counts: dict[str, dict[str, Counter]] = {s: defaultdict(Counter) for s in SLOTS}
    for directory in sorted(p for p in root.iterdir() if p.is_dir() and p.name[:7] in months):
        for path in sorted(directory.glob("*.md")):
            if path.name == "INDEX.md":
                continue
            meta = parse_front_matter(path)
            slot, state = meta.get("slot", ""), meta.get("state", "")
            if slot not in counts or state == "withdrawn":
                continue
            row = counts[slot][group_of(slot, type_label(path.read_text(encoding="utf-8")))]
            if state in OK_LIKE:
                row["ok"] += 1
            elif state in JUDGED_NG:
                row["ng"] += 1
            else:
                row["open"] += 1
    return counts


def advice(name: str, ok: int, judged: int, slot_rate: float) -> str:
    """Say how the next patrol should treat a group."""
    if name == OTHER:
        return "–"
    if judged < MIN_JUDGED:
        return "ためす"
    return "控える" if ok / judged < slot_rate else "優先"


def render(counts: dict[str, dict[str, Counter]], months: list[str]) -> str:
    """Render the pass rates as text."""
    lines = [f"型ごとの通過率({'・'.join(months)})"]
    for slot in SLOTS:
        rows = counts[slot]
        ok = sum(r["ok"] for r in rows.values())
        judged = ok + sum(r["ng"] for r in rows.values())
        rate = ok / judged if judged else 0.0
        lines.append(f"\n{SLOT_LABEL[slot]}: 判定済み {judged}・OK {ok}・通過率 {rate:.0%}")
        for name, r in sorted(rows.items(), key=lambda kv: (-(kv[1]["ok"] + kv[1]["ng"]), kv[0])):
            done = r["ok"] + r["ng"]
            shown = f"{r['ok'] / done:.0%}" if done else "–"
            lines.append(f"  [{advice(name, r['ok'], done, rate)}] {name}: OK {r['ok']}/{done}({shown})・未判定 {r['open']}")
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    """Run the command line tool."""
    parser = argparse.ArgumentParser(description="候補の型ごとの通過率(今月 + 前月)")
    parser.add_argument("--month", default=dt.date.today().strftime("%Y-%m"), help="今月とみなす月 YYYY-MM")
    args = parser.parse_args(argv)
    months = [previous_month(args.month), args.month]
    print(render(collect(ROOT, months), months))
    return 0


if __name__ == "__main__":
    sys.exit(main())
