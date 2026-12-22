"""Tests for the pass-rate tool used before adding candidates."""

from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "candidates"))

import type_rate  # noqa: E402


def add(root: Path, batch: str, name: str, slot: str, state: str, *labels: str) -> None:
    """Write a candidate file with one source memo per version."""
    path = root / batch / f"{name}.md"
    path.parent.mkdir(parents=True, exist_ok=True)
    memos = "".join(f"\n## 版 {i}\n- 出典メモ: 類型: {v}。構造: x\n" for i, v in enumerate(labels, 1))
    path.write_text(f"---\nid: {name}\nslot: {slot}\nstate: {state}\n---\n{memos}", encoding="utf-8")


def test_counts_window_states_and_latest_version(tmp_path: Path) -> None:
    add(tmp_path, "2026-12", "n01", "night", "approved", "水平思考の定番(英語圏)")
    add(tmp_path, "2026-12", "n02", "night", "ng", "笑い話", "日常の矛盾 + 1 つの事実")
    add(tmp_path, "2026-12", "n03", "night", "unreviewed", "作者不詳の小話")
    add(tmp_path, "2026-12", "n04", "night", "withdrawn", "作者不詳の小話")
    add(tmp_path, "2026-11-w3", "n01", "night", "final_ng", "定番の小話を問いにしたもの")
    add(tmp_path, "2026-10-w4", "n01", "night", "ok", "作者不詳の小話")

    night = type_rate.collect(tmp_path, ["2026-11", "2026-12"])["night"]

    assert dict(night["水平思考・日常の矛盾"]) == {"ok": 1, "ng": 1}
    assert dict(night["小話・笑い話・都市伝説"]) == {"open": 1, "ng": 1}


def test_advice() -> None:
    assert type_rate.advice("漢字", 0, 4, 0.2) == "ためす"
    assert type_rate.advice("漢字", 0, 5, 0.2) == "控える"
    assert type_rate.advice("漢字", 1, 10, 0.2) == "控える"
    assert type_rate.advice("漢字", 2, 10, 0.2) == "優先"
    assert type_rate.advice(type_rate.OTHER, 0, 20, 0.2) == "–"


def test_previous_month_crosses_year() -> None:
    assert type_rate.previous_month("2027-01") == "2026-12"
