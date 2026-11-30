#!/usr/bin/env python3
"""月別の候補ファイルを型・状態別に集計し、型ごとの補充数を出す。"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path


CANDIDATE_ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(CANDIDATE_ROOT.parent / "board"))

from bridge import PUZZLE_TYPES, STATES, Candidate, discover_candidates, write_text  # noqa: E402


REFILL_BELOW = 4
REFILL_TO = 8


def tally(candidates: list[Candidate]) -> dict[str, dict[str, int]]:
    """Count candidates by type and state and calculate the refill quantities."""
    counts = {puzzle_type: dict.fromkeys(STATES, 0) for puzzle_type in PUZZLE_TYPES.values()}
    for candidate in candidates:
        counts[candidate.meta["puzzle_type"]][candidate.meta["state"]] += 1
    for row in counts.values():
        available = row["unreviewed"] + row["ok"]
        row["available"] = available
        row["shortfall"] = REFILL_TO - available if available < REFILL_BELOW else 0
    return counts


def write_indexes(candidates: list[Candidate]) -> None:
    """Write each month represented in the count to its own candidate index."""
    months: dict[Path, list[Candidate]] = {}
    for candidate in candidates:
        months.setdefault(candidate.path.parent, []).append(candidate)
    for directory, rows in months.items():
        lines = [
            f"# {directory.name} 候補一覧", "",
            "| ID | 型 | 状態 | 版 | 素材 no |",
            "|---|---|---|---|---|",
        ]
        for candidate in rows:
            meta = candidate.meta
            lines.append(
                f"| [{meta['id']}]({candidate.path.name}) | {meta['puzzle_type']} | "
                f"{meta['state']} | {meta['version']} | {meta.get('stock_no') or '—'} |"
            )
        write_text(directory / "INDEX.md", "\n".join(lines) + "\n")


def main(argv: list[str] | None = None) -> int:
    """Print the counts and refill quantities as a tab-separated table."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path, nargs="?", default=CANDIDATE_ROOT, help="候補ルートまたは月のディレクトリ")
    parser.add_argument("--write-index", action="store_true", help="月別の INDEX.md を書く")
    args = parser.parse_args(argv)
    try:
        if not args.root.is_dir():
            raise ValueError(f"候補ルートがありません: {args.root}")
        candidates = discover_candidates(args.root)
        counts = tally(candidates)
        if args.write_index:
            write_indexes(candidates)
    except (OSError, ValueError) as exc:
        print(f"エラー: {exc}", file=sys.stderr)
        return 1

    print("puzzle_type", *STATES, "未判定+OK", "不足", sep="\t")
    for puzzle_type, row in counts.items():
        print(puzzle_type, *(row[state] for state in STATES), row["available"], row["shortfall"], sep="\t")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
