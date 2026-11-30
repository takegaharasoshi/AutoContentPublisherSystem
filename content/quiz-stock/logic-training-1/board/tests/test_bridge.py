"""Behavioral tests for the board bridge."""

from __future__ import annotations

import hashlib
import importlib.util
import json
import sys
from datetime import datetime
from pathlib import Path

import pytest

import bridge


FIXED_NOW = datetime.fromisoformat("2099-01-03T12:00:00+00:00")


def write_json(path: Path, value: object) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def fixture_paths(root: Path) -> dict[str, Path]:
    """Return useful paths in a copied fixture tree."""
    return {
        "candidates": root / "candidates/2099-01-w1",
        "candidate_root": root / "candidates",
        "bad_candidates": root / "candidates_badname/2099-01-w1",
        "stock": root / "candidates/2099-01-w1/stock_items.py",
        "video_build": root / "video-build",
        "manifest": root / "video-build/work/build_manifest.json",
        "dump": root / "board_dump",
        "assets": root / "assets.json",
        "approvals": root / "approvals.jsonl",
    }


def seed_assets(paths: dict[str, Path]) -> None:
    """Create one current asset, one missing asset, and one stale asset."""
    good_path = paths["video_build"] / "work/videos/901.mp4"
    stale_path = paths["video_build"] / "work/videos/903.mp4"
    write_json(paths["assets"], {
        "A98": {
            "asset_id": "a" * 32,
            "sha256": hashlib.sha256(good_path.read_bytes()).hexdigest(),
            "size": good_path.stat().st_size,
            "video_path": "work/videos/901.mp4",
            "uploaded_at": "2099-01-01T00:00:00Z",
            "removed_at": None,
        },
        "A100": {
            "asset_id": "c" * 32,
            "sha256": "0" * 64,
            "size": stale_path.stat().st_size,
            "video_path": "work/videos/903.mp4",
            "uploaded_at": "2099-01-01T00:00:00Z",
            "removed_at": None,
        },
    })


def _import_tally():
    """Import the repository tally module used to validate candidate changes."""
    path = Path(__file__).resolve().parents[2] / "candidates/tally.py"
    spec = importlib.util.spec_from_file_location("logic_training_tally", path)
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def test_export_candidates_videos_and_diff_plan(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    seed_assets(paths)
    paths["approvals"].write_text("", encoding="utf-8")
    candidate_source = next(
        item for item in bridge.discover_candidates([paths["candidates"]])
        if item["path"].name == "m01.md"
    )
    doc_id, candidate_item = bridge.candidate_doc(candidate_source)
    candidate_item["order"] = 1
    write_json(paths["dump"] / "items" / f"{doc_id}.json", candidate_item)

    out = fixture_tree / "exported"
    plan, errors = bridge.export_board(
        [paths["candidates"]], out,
        stock_paths=[paths["stock"]],
        manifest_path=paths["manifest"],
        board_dir=paths["dump"],
        candidate_root=paths["candidate_root"],
        video_build=paths["video_build"],
        approvals_path=paths["approvals"],
        assets_path=paths["assets"],
        include_examples=True,
        now=FIXED_NOW,
    )

    assert errors == []
    assert plan["set"] == ["c-2099-01-w1-m01", "v-A98"]
    assert plan["existing"] == ["c-2099-01-w1-m01"]
    assert plan["unchanged"] == ["c-2099-01-w1-m01"]
    assert plan["hide"] == [{"collection": "items", "doc_id": "c-2099-01-w9-old"}]
    assert plan["keep_pending"] == ["c-2099-01-w9-pending"]
    assert plan["hidden"] == []
    assert plan["revived"] == []
    assert {row["stock_no"] for row in plan["needs_upload"]} == {"A99", "A100"}

    candidate = candidate_item
    assert candidate["q"] == "夜の部屋で鳴らない鐘がある。なぜだろう?"
    assert candidate["a"] == "電池切れ(電子ベル)"
    assert candidate["fig"] == "卓上の小さなベル"
    assert candidate["name"] == "静かな合図"
    assert candidate["src"] == str((paths["candidates"] / "m01.md").resolve())
    assert candidate["order"] == 1
    assert not (out / "items/c-2099-01-w1-m01.json").exists()
    video = json.loads((out / "items/v-A98.json").read_text(encoding="utf-8"))
    assert video["lane"] == "video"
    assert video["asset_id"] == "a" * 32
    assert video["video_url"] == f"/_blob/{'a' * 32}"
    assert video["illustration_scene"] == "静かな夜の部屋にベルを置く。"
    assert not (out / "items/v-A99.json").exists()


def test_export_rejects_answer_core_in_name_without_writing(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    out = fixture_tree / "invalid-export"
    plan, errors = bridge.export_board(
        [paths["bad_candidates"]], out,
        candidate_root=paths["bad_candidates"].parent,
        include_examples=True,
    )
    assert plan == {}
    assert any("答えの核" in error for error in errors)
    assert not out.exists()


@pytest.mark.parametrize(
    ("name", "answer", "message"),
    [("", "答え", "空"), ("一二三四五六七八九十一二三四五六七", "答え", "16 字"), ("名前#印", "答え", "#")],
)
def test_name_validation_rejects_empty_long_and_hash(name: str, answer: str, message: str) -> None:
    error = bridge.validate_name(name, answer)
    assert error is not None and message in error


def _make_candidate_dump(paths: dict[str, Path], doc_id: str, cand_path: Path, decision: str, comment: str = "") -> Path:
    item = {
        "lane": "candidate",
        "slot": "morning",
        "src": str(cand_path.resolve()),
    }
    write_json(paths["dump"] / "items" / f"{doc_id}.json", item)
    write_json(paths["dump"] / "judgments" / f"{doc_id}.json", {
        "at": "2099-01-03T09:01:51.605Z",
        "by": "u_UQjx5TI3i5kn4elvZgLlwQ",
        "comment": comment,
        "comment_at": "2099-01-03T09:02:03.732Z",
        "decision": decision,
        "item": doc_id,
        "lane": "candidate",
    })
    return paths["dump"]


def test_apply_candidate_fills_blank_noops_rejudges_and_tally_reads(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    target = paths["candidates"] / "m01.md"
    board = _make_candidate_dump(paths, "c-2099-01-w1-m01", target, "ok", "更新\n理由")
    out = fixture_tree / "apply-out"

    result, changes, _appended, errors = bridge.apply_board(
        board, out, candidate_root=paths["candidate_root"], now=FIXED_NOW,
    )
    assert not errors
    assert len(changes) == 1
    assert result["applied"][0]["decision"] == "ok"
    changed = target.read_text(encoding="utf-8")
    assert "state: ok" in changed
    assert "- 判定: OK\n- 日付: 2099-01-03\n- 段階: 候補\n- 理由(任意): 更新 理由\n- 記録元: ボード(2099-01-03 18:01・u_UQjx5TI3i5kn4elvZgLlwQ)" in changed
    assert result["hide"] == [{"collection": "items", "doc_id": "c-2099-01-w1-m01"}]
    tally = _import_tally()
    assert tally.load_dir(paths["candidates"])[0].errors == []

    before = target.read_bytes()
    _result, second_changes, _rows, errors = bridge.apply_board(
        board, out, candidate_root=paths["candidate_root"], now=FIXED_NOW,
    )
    assert not errors
    assert second_changes == []
    assert target.read_bytes() == before

    write_json(board / "judgments/c-2099-01-w1-m01.json", {
        "at": "2099-01-04T00:00:00Z", "by": "u_reviewer", "comment": "付け直し", "decision": "ng",
    })
    _result, changed_again, _rows, errors = bridge.apply_board(
        board, out, candidate_root=paths["candidate_root"], now=FIXED_NOW,
    )
    assert not errors
    assert changed_again
    changed = target.read_text(encoding="utf-8")
    assert "state: ng" in changed
    assert "### 判定(ボードでの付け直し)\n- 判定: NG" in changed
    candidate = tally.load_dir(paths["candidates"])[0]
    assert candidate.errors == []


def test_apply_hides_copied_candidate_and_ignores_hidden_items(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    for directory in (paths["dump"] / "items", paths["dump"] / "judgments"):
        for path in directory.glob("*.json"):
            path.unlink()
    target = paths["candidates"] / "m01.md"
    before = target.read_bytes()
    board = _make_candidate_dump(paths, "c-2099-01-w1-m01", target, "ok")
    item_path = board / "items/c-2099-01-w1-m01.json"
    item = json.loads(item_path.read_text(encoding="utf-8"))
    item["hidden_at"] = "2099-01-03T12:00:00.000Z"
    write_json(item_path, item)

    result, changes, _appended, errors = bridge.apply_board(
        board, fixture_tree / "apply-hidden", candidate_root=paths["candidate_root"], now=FIXED_NOW,
    )

    assert not errors
    assert result["applied"] == []
    assert result["rework"] == []
    assert result["skipped"] == []
    assert result["hide"] == []
    assert changes == []
    assert target.read_bytes() == before


def test_export_hides_stale_items_and_revives_hidden_desired_item(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    for directory in (paths["dump"] / "items", paths["dump"] / "judgments"):
        for path in directory.glob("*.json"):
            path.unlink()
    candidate_source = next(
        item for item in bridge.discover_candidates([paths["candidates"]])
        if item["path"].name == "m01.md"
    )
    doc_id, desired_item = bridge.candidate_doc(candidate_source)
    desired_item["order"] = 1
    write_json(paths["dump"] / "items" / f"{doc_id}.json", {
        **desired_item, "hidden_at": "2099-01-02T00:00:00Z",
    })
    write_json(paths["dump"] / "judgments" / f"{doc_id}.json", {"decision": "ng", "comment": "古い判定"})
    write_json(paths["dump"] / "items" / "c-stale.json", {"lane": "candidate"})
    write_json(paths["dump"] / "items" / "c-hidden-pending.json", {
        "lane": "candidate", "hidden_at": "2099-01-02T00:00:00Z",
    })
    write_json(paths["dump"] / "judgments" / "c-hidden-pending.json", {"decision": "ok"})
    write_json(paths["dump"] / "items" / "c-pending.json", {"lane": "candidate"})
    write_json(paths["dump"] / "judgments" / "c-pending.json", {"decision": "ok"})

    out = fixture_tree / "export-hidden"
    plan, errors = bridge.export_board(
        [paths["candidates"]], out,
        board_dir=paths["dump"], candidate_root=paths["candidate_root"],
        include_examples=True, now=FIXED_NOW,
    )

    assert errors == []
    assert plan["hide"] == [{"collection": "items", "doc_id": "c-stale"}]
    assert plan["keep_pending"] == ["c-pending"]
    assert plan["hidden"] == ["c-2099-01-w1-m01", "c-hidden-pending"]
    assert plan["revived"] == ["c-2099-01-w1-m01"]
    assert json.loads((out / "items" / f"{doc_id}.json").read_text(encoding="utf-8")) == desired_item
    assert json.loads((out / "judgments" / f"{doc_id}.json").read_text(encoding="utf-8")) == {
        "decision": None, "comment": "",
    }


def test_apply_protects_non_candidate_states(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    for directory in (paths["dump"] / "items", paths["dump"] / "judgments"):
        for old_path in directory.glob("*.json"):
            old_path.unlink()
    target = paths["candidates"] / "n05.md"
    before = target.read_bytes()
    board = _make_candidate_dump(paths, "c-2099-01-w1-n05", target, "ng")
    result, changes, _rows, errors = bridge.apply_board(board, fixture_tree / "apply", candidate_root=paths["candidate_root"])
    assert not errors
    assert changes == []
    assert result["skipped"] == [{"doc_id": "c-2099-01-w1-n05", "reason": "保護: state=approved"}]
    assert target.read_bytes() == before


def _video_item() -> dict[str, object]:
    return {
        "lane": "video", "slot": "morning", "stock_no": "A98", "stock_item_id": 901,
        "content_key": "morning-test-098", "question": "夜の部屋で鳴らない鐘がある。なぜだろう?",
    }


def test_apply_video_approval_is_idempotent_and_ng_requests_rework(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    paths["approvals"].write_text("", encoding="utf-8")
    board = paths["dump"]
    write_json(board / "items/v-A98.json", _video_item())
    write_json(board / "judgments/v-A98.json", {
        "at": "2099-01-03T09:01:51.605Z", "by": "u_reviewer", "comment": "配置してよい", "decision": "ok",
    })
    out = fixture_tree / "apply-video"
    result, changes, appended, errors = bridge.apply_board(
        board, out, candidate_root=paths["candidate_root"], approvals_path=paths["approvals"], now=FIXED_NOW,
    )
    assert not errors
    assert result["applied"][0]["kind"] == "video"
    assert len(appended) == 1
    assert len(bridge.read_approvals(paths["approvals"])) == 1
    candidate = (paths["candidates"] / "m03.md").read_text(encoding="utf-8")
    assert "state: approved" in candidate
    assert "### 判定(動画レビュー)\n- 判定: OK" in candidate

    _result, second_changes, second_appended, errors = bridge.apply_board(
        board, out, candidate_root=paths["candidate_root"], approvals_path=paths["approvals"], now=FIXED_NOW,
    )
    assert not errors
    assert second_changes == []
    assert second_appended == []
    assert len(bridge.read_approvals(paths["approvals"])) == 1

    write_json(board / "items/v-A99.json", {**_video_item(), "stock_no": "A99"})
    write_json(board / "judgments/v-A99.json", {"decision": "ng", "comment": "描き直し"})
    rework_result, _changes, _appended, errors = bridge.apply_board(
        board, out, candidate_root=paths["candidate_root"], approvals_path=paths["approvals"], now=FIXED_NOW,
    )
    assert not errors
    assert rework_result["rework"] == [{"doc_id": "v-A99", "stock_no": "A99", "comment": "描き直し"}]


def test_dry_run_does_not_write_candidate_approval_or_result(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    target = paths["candidates"] / "m01.md"
    before = target.read_bytes()
    paths["approvals"].write_text("", encoding="utf-8")
    board = _make_candidate_dump(paths, "c-2099-01-w1-m01", target, "ok")
    write_json(board / "items/v-A98.json", _video_item())
    write_json(board / "judgments/v-A98.json", {"decision": "ok", "at": "2099-01-03T00:00:00Z", "by": "u"})
    out = fixture_tree / "dry-run"
    result, changes, appended, errors = bridge.apply_board(
        board, out, candidate_root=paths["candidate_root"], approvals_path=paths["approvals"], dry_run=True,
    )
    assert not errors
    assert len(changes) == 2
    assert len(appended) == 1
    assert result["applied"]
    assert target.read_bytes() == before
    assert paths["approvals"].read_text(encoding="utf-8") == ""
    assert not out.exists()


def test_approved_txt_round_trips_and_mark_placed_removes_line(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    bridge.write_approvals(paths["approvals"], [{
        "stock_no": "A98", "stock_item_id": 901, "content_key": "morning-test-098", "placed_at": None,
    }])
    out = fixture_tree / "approved.txt"
    body = bridge.approved_text(bridge.read_approvals(paths["approvals"]))
    out.write_text(body, encoding="utf-8")

    publish_dir = Path(__file__).resolve().parents[4] / "video-build/logic-training-1"
    sys.path.insert(0, str(publish_dir))
    try:
        import publish

        assert publish._approved_ids(out) == [901]
    except (ImportError, ModuleNotFoundError):
        ids = [int(line) for line in out.read_text(encoding="utf-8").splitlines() if line and not line.startswith("#")]
        assert ids == [901]
    finally:
        sys.path.remove(str(publish_dir))

    _rows, missing = bridge.mark_placed(["A98"], paths["approvals"], now=FIXED_NOW)
    assert missing == []
    assert bridge.approved_text(bridge.read_approvals(paths["approvals"])) == ""
    _rows, missing = bridge.mark_placed(["A404"], paths["approvals"], now=FIXED_NOW)
    assert missing == ["A404"]


def test_prune_hides_placed_video_and_marks_asset(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    bridge.write_approvals(paths["approvals"], [
        {"stock_no": "A98", "placed_at": "2099-01-03T00:00:00Z"},
        {"stock_no": "A99", "placed_at": None},
        {"stock_no": "A97", "placed_at": "2099-01-03T00:00:00Z"},
    ])
    write_json(paths["assets"], {
        "A98": {"asset_id": "a" * 32, "removed_at": None},
        "A99": {"asset_id": "b" * 32, "removed_at": None},
        "A97": {"asset_id": "c" * 32, "removed_at": None},
    })
    write_json(paths["dump"] / "items/v-A98.json", {"lane": "video", "stock_no": "A98"})
    write_json(paths["dump"] / "items/v-A99.json", {"lane": "video", "stock_no": "A99"})
    write_json(paths["dump"] / "items/v-A97.json", {
        "lane": "video", "stock_no": "A97", "hidden_at": "2099-01-02T00:00:00Z",
    })
    plan = bridge.prune_board(paths["dump"], fixture_tree / "prune-out", paths["approvals"], paths["assets"], now=FIXED_NOW)
    assert plan == {"hide": [{"collection": "items", "doc_id": "v-A98"}]}
    assert "delete_docs" not in plan
    assert "delete_assets" not in plan
    assets = bridge.read_asset_map(paths["assets"])
    assert assets["A98"]["removed_at"] == bridge.iso_utc(FIXED_NOW)
    assert assets["A99"]["removed_at"] is None
    assert assets["A97"]["removed_at"] == bridge.iso_utc(FIXED_NOW)

    later = FIXED_NOW.replace(day=4)
    before = paths["assets"].read_bytes()
    bridge.prune_board(paths["dump"], fixture_tree / "prune-out", paths["approvals"], paths["assets"], now=later)
    assert paths["assets"].read_bytes() == before  # already-recorded removals are not rewritten


def test_cleanup_plans_hidden_documents_and_unused_listed_assets(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    item_ids = {
        "live_asset": "2" * 32,
        "live_video": "3" * 32,
        "current_registry": "4" * 32,
        "removed_registry": "5" * 32,
        "hidden_only": "6" * 32,
        "unused": "1" * 32,
    }
    write_json(paths["dump"] / "items/live.json", {
        "lane": "video", "asset_id": item_ids["live_asset"],
        "video_url": f"/_blob/{item_ids['live_video']}",
    })
    write_json(paths["dump"] / "items/hidden.json", {
        "lane": "video", "hidden_at": "2099-01-02T00:00:00Z",
        "asset_id": item_ids["hidden_only"],
    })
    write_json(paths["dump"] / "judgments/live.json", {"decision": "ok"})
    write_json(paths["dump"] / "judgments/hidden.json", {"decision": "ok"})
    write_json(paths["dump"] / "judgments/orphan.json", {"decision": None})
    write_json(paths["assets"], {
        "A-current": {"asset_id": item_ids["current_registry"], "removed_at": None},
        "A-no-removed-at": {"asset_id": "7" * 32},
        "A-removed": {"asset_id": item_ids["removed_registry"], "removed_at": "2099-01-01T00:00:00Z"},
    })
    asset_list = fixture_tree / "artifact-assets.txt"
    asset_list.write_text(
        f"- /_blob/{item_ids['unused']}  video/mp4  unused\n"
        f"/ _blob/{item_ids['unused']} duplicate\n"
        f"- /_blob/{item_ids['live_asset']}  video/mp4\n"
        f"- /_blob/{item_ids['live_video']}  video/mp4\n"
        f"{item_ids['current_registry']} standalone\n"
        f"{item_ids['removed_registry']} old\n"
        f"{item_ids['hidden_only']} hidden\n"
        f"{'7' * 32} active registry\n",
        encoding="utf-8",
    )

    plan = bridge.cleanup_board(paths["dump"], asset_list, fixture_tree / "cleanup-out", paths["assets"], now=FIXED_NOW)

    assert plan["delete_docs"] == [
        {"collection": "items", "doc_id": "hidden"},
        {"collection": "judgments", "doc_id": "hidden"},
        {"collection": "judgments", "doc_id": "orphan"},
    ]
    assert plan["delete_assets"] == sorted((item_ids["unused"], item_ids["removed_registry"], item_ids["hidden_only"]))
    assert plan["kept_assets"] == sorted((
        item_ids["live_asset"], item_ids["live_video"], item_ids["current_registry"], "7" * 32,
    ))
    assert (fixture_tree / "cleanup-out/cleanup.json").is_file()


def test_cleanup_cli_writes_empty_plan_and_requires_asset_list(fixture_tree: Path, capsys: pytest.CaptureFixture[str]) -> None:
    paths = fixture_paths(fixture_tree)
    asset_list = fixture_tree / "empty-assets.txt"
    asset_list.write_text("no attachments\n", encoding="utf-8")
    out = fixture_tree / "cleanup-cli"

    result = bridge.main([
        "cleanup", "--board", str(paths["dump"]), "--asset-list", str(asset_list),
        "--out", str(out), "--assets", str(paths["assets"]), "--now", bridge.iso_utc(FIXED_NOW),
    ])

    assert result == 0
    assert json.loads((out / "cleanup.json").read_text(encoding="utf-8"))["delete_assets"] == []
    assert "消すドキュメント 0 件・消す添付 0 本・残す添付 0 本" in capsys.readouterr().out
    missing_result = bridge.main([
        "cleanup", "--board", str(paths["dump"]), "--asset-list", str(fixture_tree / "missing.txt"),
        "--out", str(out), "--assets", str(paths["assets"]),
    ])
    assert missing_result == 1


@pytest.mark.parametrize(
    ("now", "morning_until", "night_until"),
    [
        ("2099-01-01T07:29:00+09:00", "2099-01-02", "2099-01-01"),
        ("2099-01-01T07:30:00+09:00", "2099-01-03", "2099-01-01"),
        ("2099-01-01T20:59:00+09:00", "2099-01-03", "2099-01-01"),
        ("2099-01-01T21:00:00+09:00", "2099-01-03", "2099-01-02"),
    ],
)
def test_inventory_posting_time_boundaries(now: str, morning_until: str, night_until: str) -> None:
    at = bridge.parse_datetime(now)
    result = bridge.inventory_result({"morning": {"count": 2}, "night": {"count": 1}}, now=at)
    assert result["morning"]["until"] == morning_until
    assert result["night"]["until"] == night_until


def test_inventory_zero_tsv_and_data_api_inputs(fixture_tree: Path) -> None:
    zero = bridge.inventory_result({"morning": {"count": 0}, "night": {"count": 1}}, now=bridge.parse_datetime("2099-01-01T07:00:00+09:00"))
    assert zero["morning"]["label"] == "0 問・在庫切れ"
    assert zero["morning"]["until"] is None

    tsv = fixture_tree / "inventory.tsv"
    tsv.write_text(
        "quiz_type\tdifficulty\tunused_built\tunbuilt\tused\ttotal_uses\n"
        "L1\tlight\t3\t2\t4\t10\nL1\tdeep\t1\t0\t8\t9\nL3\tstandard\t99\t99\t0\t0\n",
        encoding="utf-8",
    )
    tsv_result = bridge.inventory_result(bridge.inventory_from_rows(bridge.parse_query_tsv(tsv)), now=bridge.parse_datetime("2099-01-01T06:00:00+09:00"))
    assert tsv_result["morning"]["count"] == 3
    assert tsv_result["morning"]["unbuilt"] == 2
    assert tsv_result["night"]["count"] == 1

    data_api = fixture_tree / "data-api.json"
    write_json(data_api, {
        "columnMetadata": [{"name": name} for name in ("quiz_type", "difficulty", "unused_built", "unbuilt", "used", "total_uses")],
        "records": [
            [{"stringValue": "L1"}, {"stringValue": "light"}, {"longValue": 5}, {"longValue": 1}, {"longValue": 0}, {"longValue": 5}],
            [{"stringValue": "L3"}, {"stringValue": "standard"}, {"longValue": 100}, {"longValue": 10}, {"longValue": 0}, {"longValue": 100}],
        ],
    })
    api_rows = bridge.parse_data_api(data_api)
    assert bridge.inventory_from_rows(api_rows)["morning"] == {"count": 5, "unbuilt": 1}
    no_meta = fixture_tree / "data-api-no-meta.json"
    write_json(no_meta, {"records": [[{"stringValue": "L1"}, {"stringValue": "deep"}, {"longValue": 2}, {"longValue": 0}]]})
    assert bridge.inventory_from_rows(bridge.parse_data_api(no_meta))["night"]["count"] == 2


def test_report_shape_and_inventory_projection(fixture_tree: Path) -> None:
    inventory = fixture_tree / "inventory.json"
    write_json(inventory, {"at": "2099-01-03T00:00:00Z", "morning": {"count": 3}, "night": {"count": 2}, "extra": True})
    report = bridge.report_data("relay", ["朝の結果", "夜の結果"], "次の確認", inventory, now=FIXED_NOW)
    assert report == {
        "at": bridge.iso_utc(FIXED_NOW),
        "trigger": "relay",
        "lines": ["朝の結果", "夜の結果"],
        "next": "次の確認",
        "inventory": {"at": "2099-01-03T00:00:00Z", "morning": {"count": 3}, "night": {"count": 2}},
    }


def test_register_asset_validates_id_and_records_digest(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    video = paths["video_build"] / "work/videos/901.mp4"
    row = bridge.register_asset("A98", "D" * 32, video, paths["assets"], paths["video_build"], now=FIXED_NOW)
    assert row["asset_id"] == "d" * 32
    assert row["sha256"] == hashlib.sha256(video.read_bytes()).hexdigest()
    assert row["size"] == video.stat().st_size
    assert row["video_path"] == "work/videos/901.mp4"
    with pytest.raises(ValueError):
        bridge.register_asset("A98", "not-an-id", video, paths["assets"], paths["video_build"], now=FIXED_NOW)


def test_validate_name_rejects_single_character_answer_core() -> None:
    assert bridge.validate_name("王様が羊になる話", "羊(「王」に角2本としっぽで「羊」)") is not None
    assert bridge.validate_name("わがままな王様", "羊(「王」に角2本としっぽで「羊」)") is None


def test_parse_data_api_uses_label_for_aliased_columns(tmp_path: Path) -> None:
    """Data API は別名の列の name を空にし、label に入れる(2026-11-29 の本番の出力の形)。"""
    path = tmp_path / "raw.json"
    meta = [{"name": "quiz_type", "label": "quiz_type"}, {"name": "difficulty", "label": "difficulty"}]
    meta += [{"name": "", "label": key} for key in ("unused_built", "unbuilt", "used", "total_uses")]
    path.write_text(json.dumps({
        "columnMetadata": meta,
        "records": [
            [{"stringValue": "L1"}, {"stringValue": "deep"}, {"stringValue": "4"}, {"stringValue": "0"}, {"stringValue": "94"}, {"stringValue": "112"}],
            [{"stringValue": "L1"}, {"stringValue": "light"}, {"stringValue": "3"}, {"stringValue": "0"}, {"stringValue": "96"}, {"stringValue": "112"}],
        ],
    }), encoding="utf-8")
    counts = bridge.inventory_from_rows(bridge.parse_data_api(path))
    assert counts["morning"]["count"] == 3
    assert counts["night"]["count"] == 4


def _export(paths: dict[str, Path], out: Path) -> dict[str, object]:
    plan, errors = bridge.export_board(
        [paths["candidates"]], out,
        stock_paths=[paths["stock"]],
        manifest_path=paths["manifest"],
        board_dir=paths["dump"],
        candidate_root=paths["candidate_root"],
        video_build=paths["video_build"],
        approvals_path=paths["approvals"],
        assets_path=paths["assets"],
        include_examples=True,
        now=FIXED_NOW,
    )
    assert errors == []
    return plan


def test_memo_readers_take_latest_version_and_last_video_block() -> None:
    text = (
        "---\nid: m09\n---\n\n# m09 候補\n\n"
        "## 版 1(原案)\n- 問題文: 古い\n\n### 見回りのメモ(候補)\n- 古い版の注記\n\n"
        "### 判定\n- 判定: OK\n- 日付: 2099-01-01\n- 段階: 候補\n- 理由(任意): 古い版の注文\n\n"
        "## 版 2(改稿)\n- 問題文: 新しい\n\n### 見回りのメモ（候補）\n- 2099-01-02: 英語圏の 3 サイトで確かめた\n- 別解は成り立たない\n\n"
        "### 判定\n- 判定: OK\n- 日付: 2099-01-03\n- 段階: 候補\n- 理由(任意): 答えの字面を問題文に出さないで\n\n"
        "### 見回りのメモ(動画)\n- 2099-01-03 清書: 注文のとおり、問題文から答えの字面を外した\n\n"
        "### 判定(動画レビュー)\n- 判定: 作り直し\n- 段階: 完成稿\n- 理由(任意): ヒントが長い\n\n"
        "### 見回りのメモ(動画)\n- 2099-01-04 作り直し: ヒントを短くした\n"
    )
    assert bridge.candidate_memo(text) == "2099-01-02: 英語圏の 3 サイトで確かめた\n別解は成り立たない"
    assert bridge.video_memo(text) == "2099-01-04 作り直し: ヒントを短くした"
    assert bridge.ok_comment(text) == "答えの字面を問題文に出さないで"
    assert bridge.candidate_memo("## 版 1\n- 問題文: x\n") == ""
    assert bridge.video_memo("## 版 1\n- 問題文: x\n") == ""


def test_export_puts_ok_comment_and_memos_on_cards_and_rewrites_changed_cards(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    seed_assets(paths)
    paths["approvals"].write_text("", encoding="utf-8")
    video_cand = paths["candidates"] / "m03.md"
    video_cand.write_text(
        video_cand.read_text(encoding="utf-8").replace("- 理由(任意):", "- 理由(任意): 答えの字面を問題文に出さないで")
        + "\n### 見回りのメモ(動画)\n- 2099-01-03 清書: 注文のとおりにした\n- 自己申告: 絵にベルが出ている\n",
        encoding="utf-8",
    )
    cand = paths["candidates"] / "m01.md"
    text = cand.read_text(encoding="utf-8")
    # The memo sits in the latest version, before that version's judgment block.
    head, sep, tail = text.rpartition("### 判定")
    cand.write_text(head + "### 見回りのメモ(候補)\n- 裏取りは英語圏の 3 サイト\n\n" + sep + tail, encoding="utf-8")

    out = fixture_tree / "memo-export"
    plan = _export(paths, out)
    video = json.loads((out / "items/v-A98.json").read_text(encoding="utf-8"))
    assert video["ok_comment"] == "答えの字面を問題文に出さないで"
    assert video["patrol_note"] == "2099-01-03 清書: 注文のとおりにした\n自己申告: 絵にベルが出ている"
    candidate = json.loads((out / "items/c-2099-01-w1-m01.json").read_text(encoding="utf-8"))
    assert candidate["patrol_note"] == "裏取りは英語圏の 3 サイト"
    # The candidate-file checker must still accept files carrying memo blocks.
    tally = _import_tally()
    assert all(c.errors == [] for c in tally.load_dir(paths["candidates"]) if c.path.name in {"m01.md", "m03.md"})

    # The board already shows these cards; a new memo must make export rewrite them.
    write_json(paths["dump"] / "items/v-A98.json", video)
    write_json(paths["dump"] / "items/c-2099-01-w1-m01.json", candidate)
    plan = _export(paths, fixture_tree / "memo-export-2")
    assert {"v-A98", "c-2099-01-w1-m01"} <= set(plan["unchanged"])
    video_cand.write_text(
        video_cand.read_text(encoding="utf-8") + "\n### 見回りのメモ(動画)\n- 2099-01-04 作り直し: ヒントを短くした\n",
        encoding="utf-8",
    )
    out3 = fixture_tree / "memo-export-3"
    plan = _export(paths, out3)
    assert "v-A98" in plan["existing"] and "v-A98" not in plan["unchanged"]
    rewritten = json.loads((out3 / "items/v-A98.json").read_text(encoding="utf-8"))
    assert rewritten["patrol_note"] == "2099-01-04 作り直し: ヒントを短くした"


def test_export_leaves_out_empty_ok_comment_and_memo(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    seed_assets(paths)
    paths["approvals"].write_text("", encoding="utf-8")
    out = fixture_tree / "plain-export"
    _export(paths, out)
    video = json.loads((out / "items/v-A98.json").read_text(encoding="utf-8"))
    assert "ok_comment" not in video and "patrol_note" not in video


def test_apply_copies_reason_typed_after_pressing_ok(fixture_tree: Path) -> None:
    paths = fixture_paths(fixture_tree)
    target = paths["candidates"] / "m01.md"
    board = _make_candidate_dump(paths, "c-2099-01-w1-m01", target, "ok")
    # The page saves the decision first and the reason later into the same judgment document.
    write_json(board / "judgments/c-2099-01-w1-m01.json", {
        "at": "2099-01-03T09:01:51.605Z", "by": "u_reviewer", "decision": "ok",
        "comment": "清書では答えの字面を問題文に出さないで", "comment_at": "2099-01-03T09:30:00.000Z",
        "item": "c-2099-01-w1-m01", "lane": "candidate",
    })
    _result, changes, _rows, errors = bridge.apply_board(
        board, fixture_tree / "apply-late", candidate_root=paths["candidate_root"], now=FIXED_NOW,
    )
    assert not errors and changes
    assert bridge.ok_comment(target.read_text(encoding="utf-8")) == "清書では答えの字面を問題文に出さないで"
