"""Shared fixtures for board bridge tests."""

from __future__ import annotations

import shutil
import sys
from pathlib import Path

import pytest


BOARD_DIR = Path(__file__).resolve().parents[1]
FIXTURES = Path(__file__).parent / "fixtures"
sys.path.insert(0, str(BOARD_DIR))


@pytest.fixture
def fixture_tree(tmp_path: Path) -> Path:
    """Copy the static bridge fixtures into a temporary writable tree."""
    target = tmp_path / "fixture"
    shutil.copytree(FIXTURES, target)
    return target
