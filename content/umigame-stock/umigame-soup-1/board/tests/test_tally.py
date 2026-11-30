"""Exercise the candidate inventory through its CLI."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

import pytest


TALLY = Path(__file__).resolve().parents[2] / "candidates/tally.py"


def write_candidate(root: Path, month: str, cand_id: str, state: str, *, example: bool = False) -> None:
    path = root / month / f"{cand_id}.md"
    path.parent.mkdir(parents=True, exist_ok=True)
    puzzle_type = "story" if cand_id.startswith("s") else "misdirection"
    path.write_text(
        f"---\nid: {cand_id}\nbatch: {month}\npuzzle_type: {puzzle_type}\n"
        f"state: {state}\nversion: 1\nexample: {str(example).lower()}\n---\n",
        encoding="utf-8",
    )


def tally(root: Path, *args: str) -> dict[str, dict[str, int]]:
    result = subprocess.run([sys.executable, str(TALLY), str(root), *args], capture_output=True, text=True, check=True)
    header, *lines = result.stdout.splitlines()
    columns = header.split("\t")[1:]
    records = [line.split("\t") for line in lines]
    return {puzzle_type: dict(zip(columns, map(int, values))) for puzzle_type, *values in records}


def test_tally_counts_all_states_across_months_and_skips_examples(tmp_path: Path) -> None:
    write_candidate(tmp_path, "2026-11", "s01", "unreviewed")
    write_candidate(tmp_path, "2026-12", "s01", "ok")
    write_candidate(tmp_path, "2026-12", "s02", "drafting")
    write_candidate(tmp_path, "2026-12", "s03", "ok", example=True)
    write_candidate(tmp_path, "2026-12", "m01", "ng")
    for number, state in enumerate(("hold", "approved", "final_ng", "withdrawn"), 2):
        write_candidate(tmp_path, "2026-12", f"m{number:02}", state)
    (tmp_path / "2026-12/README.md").write_text("# 候補一覧\n", encoding="utf-8")

    rows = tally(tmp_path)
    assert rows["story"] == {
        "unreviewed": 1, "ok": 1, "ng": 0, "hold": 0, "drafting": 1,
        "approved": 0, "final_ng": 0, "withdrawn": 0, "未判定+OK": 2, "不足": 6,
    }
    assert rows["misdirection"] == {
        "unreviewed": 0, "ok": 0, "ng": 1, "hold": 1, "drafting": 0,
        "approved": 1, "final_ng": 1, "withdrawn": 1, "未判定+OK": 0, "不足": 8,
    }


@pytest.mark.parametrize(("available", "refill"), [(0, 8), (3, 5), (4, 0), (9, 0)])
def test_tally_refills_to_eight_only_below_four(tmp_path: Path, available: int, refill: int) -> None:
    for number in range(1, available + 1):
        write_candidate(tmp_path, "2026-12", f"m{number:02}", "ok")
    row = tally(tmp_path)["misdirection"]
    assert row["未判定+OK"] == available
    assert row["不足"] == refill


def test_tally_can_generate_a_single_month_index(tmp_path: Path) -> None:
    write_candidate(tmp_path, "2026-11", "s01", "ok")
    write_candidate(tmp_path, "2026-12", "s01", "unreviewed")
    write_candidate(tmp_path, "2026-12", "s02", "ok", example=True)
    month = tmp_path / "2026-12"
    rows = tally(month, "--write-index")

    assert rows["story"]["未判定+OK"] == 1
    index = (month / "INDEX.md").read_text(encoding="utf-8")
    assert "[s01](s01.md) | story | unreviewed" in index
    assert "s02" not in index
    assert not (tmp_path / "2026-11/INDEX.md").exists()
    assert tally(tmp_path, "--write-index")["story"]["未判定+OK"] == 2
    assert (tmp_path / "2026-11/INDEX.md").is_file()
