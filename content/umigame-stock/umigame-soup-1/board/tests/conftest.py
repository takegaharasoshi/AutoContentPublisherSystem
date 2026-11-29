"""Copy all board fixtures to an isolated workspace for each test."""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

import pytest


BOARD_DIR = Path(__file__).resolve().parents[1]
FIXTURES = Path(__file__).resolve().parent / "fixtures"
sys.path.insert(0, str(BOARD_DIR))


@pytest.fixture
def workspace(tmp_path: Path) -> Path:
    """Create a fixture tree with draft candidates and small stand-in videos."""
    target = tmp_path / "fixture"
    shutil.copytree(FIXTURES, target)
    candidates = target / "candidates/2026-12"
    seed = (candidates / "s01.md").read_text(encoding="utf-8")
    for cand_id, stock_no, title in (
        ("s02", "U29", "山の会話"), ("m01", "U30", "食卓の話"),
        ("s03", "U31", "窓辺の会話"), ("s04", "U32", "ビルド待ち"),
        ("s05", "U33", "素材待ち"), ("m02", "", "午前の待ち合わせ"),
    ):
        kind = "story" if cand_id.startswith("s") else "misdirection"
        text = seed.replace("id: s01", f"id: {cand_id}").replace(
            "puzzle_type: story", f"puzzle_type: {kind}"
        ).replace("name: 夜の合図", f"name: {title}")
        if stock_no:
            text = text.replace("state: unreviewed", "state: drafting").replace(
                "version: 2", f"version: 2\nstock_no: {stock_no}"
            )
        (candidates / f"{cand_id}.md").write_text(text, encoding="utf-8")
    work = target / "video-work"
    manifest = json.loads((work / "manifest.json").read_text(encoding="utf-8"))
    (work / "videos").mkdir()
    for record in manifest.values():
        if record["video"]:
            video = work / record["video"]
            video.write_bytes(f"fixture video {video.stem}\n".encode("ascii"))
    return target
