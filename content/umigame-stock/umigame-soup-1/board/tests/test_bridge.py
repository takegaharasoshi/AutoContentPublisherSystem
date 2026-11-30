"""Exercise each board command using file fixtures and temporary outputs."""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import pytest

import bridge


BOARD = "dump"
CANDIDATE = "c-2026-12-s01"
JUDGMENT = {"at": "2026-12-04T23:01:51.605Z", "by": "u_reviewer"}
PROBE_REQUEST = "2026-12-04T14:00:00Z"
VIDEO_KEYS = {"U29": "017-distant-call", "U30": "018-empty-cup", "U31": "019-cold-window"}


def put_json(path: Path, data: object) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")


def read_json(path: Path) -> dict | list:
    return json.loads(path.read_text(encoding="utf-8"))


def run(root: Path, *args: str | Path) -> int:
    """Call the normal CLI entry point, keeping all inputs and outputs in the fixture tree."""
    return bridge.main([str(arg) for arg in (
        *args,
        "--set-dir", root / "set", "--candidate-root", root / "candidates",
        "--video-work", root / "video-work",
        "--approvals", root / "approvals.jsonl", "--assets", root / "assets.json",
        "--probe-dir", root / "summaries", "--trials", root / "trials.jsonl",
    )])


def candidate(root: Path, cand_id: str = "s01") -> Path:
    return root / f"candidates/2026-12/{cand_id}.md"


def replace(path: Path, old: str, new: str) -> None:
    text = path.read_text(encoding="utf-8")
    assert old in text
    path.write_text(text.replace(old, new, 1), encoding="utf-8")


def video(root: Path, stock_no: str) -> Path:
    return root / "video-work" / "videos" / (VIDEO_KEYS[stock_no] + ".mp4")


def attach(root: Path, *stock_numbers: str) -> None:
    for stock_no in stock_numbers:
        assert run(root, "register-asset", stock_no, stock_no[1:] * 16,
                   "--video", video(root, stock_no)) == 0


def export(root: Path, name: str = "exported", *, board: Path | None = None) -> Path:
    out = root / name
    board_args = ("--board", board) if board else ()
    assert run(root, "export", "--out", out, *board_args) == 0
    return out


def judgment(board: Path, doc_id: str, **patch: object) -> None:
    put_json(board / "judgments" / f"{doc_id}.json", {**JUDGMENT, **patch})


def test_export_candidates_built_reviews_and_diff_plan(workspace: Path) -> None:
    root = workspace
    attach(root, "U29", "U31")
    path = video(root, "U31")
    path.write_bytes(b"new version after upload")
    first = export(root, "initial")
    current = read_json(first / "items" / f"{CANDIDATE}.json")
    assert current == {
        "lane": "candidate", "puzzle_type": "story", "name": "夜の合図",
        "core": "赤い信号機が船への目印になった。",
        "problem": "帰宅した男は消えた明かりに感謝した。なぜ？",
        "correct": "船への目印だと特定できれば正解。",
        "match_note": "既存の話と仕掛けが異なることを確認した。",
        "batch": "2026-12", "cand_id": "s01", "src": "2026-12/s01.md", "order": 1,
    }

    board = root / BOARD
    put_json(board / "items" / f"{CANDIDATE}.json", current)
    old, pending = "c-2026-11-s02", "c-2026-11-s03"
    put_json(board / "items" / f"{old}.json", {"lane": "candidate"})
    put_json(board / "items" / f"{pending}.json", {"lane": "candidate"})
    judgment(board, pending, decision="hold")
    put_json(board / "items/v-U29.json", {"lane": "review", "title": "前の題名"})
    out = export(root, board=board)
    plan = read_json(out / "plan.json")

    assert plan["set"] == ["c-2026-12-m02", CANDIDATE, "v-U29"]
    assert plan["existing"] == [CANDIDATE, "v-U29"]
    assert plan["unchanged"] == [CANDIDATE]
    assert plan["hide"] == [{"collection": "items", "doc_id": old}]
    assert plan["hidden"] == plan["revived"] == []
    assert plan["keep_pending"] == [pending]
    uploads = plan["needs_upload"]
    for upload in uploads:
        # The preview lands next to the board as <content_key>.mp4 (make_preview.sh).
        preview = Path(upload.pop("preview_path"))
        assert preview.name == upload.pop("content_key") + ".mp4"
        assert preview.parent == bridge.PREVIEW_DIR
    assert uploads == [
        {"stock_no": no, "video_path": str(video(root, no)),
         "sha256": hashlib.sha256(video(root, no).read_bytes()).hexdigest(),
         "size": video(root, no).stat().st_size}
        for no in ("U30", "U31")
    ]
    assert not (out / "items" / f"{CANDIDATE}.json").exists()
    assert read_json(out / "items/c-2026-12-m02.json")["puzzle_type"] == "misdirection"
    item = read_json(out / "items/v-U29.json")
    assert {key: item[key] for key in (
        "lane", "puzzle_type", "name", "stock_no", "content_key", "title",
        "asset_id", "video_url", "probe", "trials", "order",
    )} == {
        "lane": "review", "puzzle_type": "story", "name": "山の会話", "stock_no": "U29",
        "content_key": "017-distant-call", "title": "山からの返事", "asset_id": "29" * 16,
        "video_url": "/_blob/" + "29" * 16, "probe": None, "trials": [], "order": 1,
    }
    source = bridge.load_stock(root / "set/batch-02/stock_items.py")[0]
    assert {key: item[key] for key in bridge.STOCK_FIELDS} == {
        key: source[key] for key in bridge.STOCK_FIELDS
    }
    assert item.keys().isdisjoint({
        "source_note", "illustration_prompt", "character_lines", "rule_text", "patrol_note", "ok_comment",
    })


def test_export_approval_and_new_trial_keep_cards_until_processed(workspace: Path) -> None:
    root = workspace
    attach(root, "U29", "U30")
    board = export(root, "initial")
    replace(candidate(root, "m02"), "name: 午前の待ち合わせ", "name: 午前の待ち合わせ\nexample: true")
    bridge.write_jsonl(root / "approvals.jsonl", [
        {"stock_no": "U29", "content_key": VIDEO_KEYS["U29"], "placed_at": None},
    ])
    # A newly requested trial stays on the board while the revised video is uploaded.
    video(root, "U30").write_bytes(b"new edit")
    judgment(board, "v-U30", decision=None, trial_text="新しい質問", trial_at=PROBE_REQUEST)
    out = export(root, board=board)
    plan = read_json(out / "plan.json")
    assert plan["set"] == [CANDIDATE]
    assert plan["hide"] == [{"collection": "items", "doc_id": "c-2026-12-m02"}]
    assert plan["keep_pending"] == ["v-U29", "v-U30"]
    assert plan["needs_upload"][0]["stock_no"] == "U30"


def test_stock_import_adds_common_without_writing_bytecode(workspace: Path) -> None:
    root = workspace
    common = root / "set/common"
    common.mkdir()
    (common / "umigame_common.py").write_text("TITLE = 'ローカル素材'\n", encoding="utf-8")
    path = root / "set/batch-03/stock_items.py"
    with path.open("a", encoding="utf-8") as stream:
        stream.write("\nfrom umigame_common import TITLE\nITEMS[0]['title'] = TITLE\n")
    original_sys_path = list(sys.path)
    assert bridge.load_stock(path)[0]["title"] == "ローカル素材"
    assert sys.path == original_sys_path
    assert not list((root / "set").rglob("__pycache__"))


@pytest.mark.parametrize(("field", "value", "error"), [
    ("name", "", "name が空"),
    ("name", "信号機の実験", "真相の語"),
    ("name", "からくりの仕掛け", "真相の語"),
    ("name", "ｶﾗｸﾘの実験", "真相の語"),
    ("name", "12345678901234567", "16 字以内"),
    ("name", "夜の合図 # 印", "name に #"),
    ("name", "夜の合図＃", "name に #"),
    ("core_terms", ",　,", "core_terms が空"),
])
def test_export_bad_candidate_names_leave_all_outputs_alone(
    workspace: Path, capsys: pytest.CaptureFixture, field: str, value: str, error: str,
) -> None:
    path = candidate(workspace)
    prior = "夜の合図" if field == "name" else "からくり, 信号機"
    replace(path, f"{field}: {prior}", f"{field}: {value}")
    out = workspace / "exported"
    assert run(workspace, "export", "--out", out) == 1
    assert error in capsys.readouterr().err
    assert not out.exists()


@pytest.mark.parametrize(("spoiler", "check"), [("review-name", "name"), ("title", "title")])
def test_export_checks_stock_spoilers_before_upload(
    workspace: Path, capsys: pytest.CaptureFixture, spoiler: str, check: str,
) -> None:
    root = workspace
    if spoiler == "title":
        replace(root / "set/batch-02/stock_items.py", "山からの返事", "コダマの声")
    else:
        replace(candidate(root, "s02"), "山の会話", "ｺﾀﾞﾏと朝")
    out = root / "exported"
    assert run(root, "export", "--out", out) == 1
    assert f"{check} に真相の語「こだま」" in capsys.readouterr().err
    assert not out.exists()


def test_apply_updates_latest_judgment_and_preserves_history(workspace: Path) -> None:
    root = workspace
    path = candidate(root)
    replace(path, "### 判定\n- 判定:\n", "## 見回りのメモ(候補)\n- 照合済み\n\n### 判定\n- 判定:\n")
    board = export(root)
    out = root / "apply"
    original = path.read_text(encoding="utf-8")
    judgment(board, CANDIDATE, decision="ok", comment="本文に\n合う")
    assert run(root, "apply", "--board", board, "--out", out) == 0
    first = path.read_text(encoding="utf-8")
    assert "state: ok  # 現在の状態" in first
    assert original.split("## 版 2")[0].split("# s01")[1] == first.split("## 版 2")[0].split("# s01")[1]
    assert first.count("- 記録元: ボード(") == 1
    assert "## 見回りのメモ(候補)\n- 照合済み\n\n### 判定" in first
    assert (
        "- 判定: OK\n- 日付: 2026-12-05\n- 段階: 候補\n"
        "- 理由(任意): 本文に 合う\n- 記録元: ボード(2026-12-05 08:01・u_reviewer)"
    ) in first
    result = read_json(out / "apply.json")
    assert result["hide"] == [{"collection": "items", "doc_id": CANDIDATE}]
    assert run(root, "apply", "--board", board, "--out", out) == 0
    assert path.read_text(encoding="utf-8") == first

    judgment(board, CANDIDATE, decision="hold", comment="", at="2026-12-06T00:00:00Z")
    assert run(root, "apply", "--board", board, "--out", out) == 0
    latest = path.read_text(encoding="utf-8")
    assert "state: hold" in latest
    assert "### 判定(ボードでの付け直し)\n- 判定: 保留" in latest.split("## メモ")[0]


@pytest.mark.parametrize("state", ["drafting", "approved", "final_ng", "withdrawn"])
def test_apply_protects_later_candidate_states(workspace: Path, state: str) -> None:
    root = workspace
    board = export(root)
    path = candidate(root)
    replace(path, "state: unreviewed", "state: " + state)
    before = path.read_bytes()
    judgment(board, CANDIDATE, decision="ng", comment="古い判定")
    out = root / "apply"
    assert run(root, "apply", "--board", board, "--out", out) == 0
    assert path.read_bytes() == before
    result = read_json(out / "apply.json")
    assert result["skipped"] == [{"doc_id": CANDIDATE, "reason": "保護: state=" + state}]
    assert result["hide"] == []


def test_apply_approval_rework_dry_run_and_retry(workspace: Path, capsys: pytest.CaptureFixture) -> None:
    root = workspace
    attach(root, "U29", "U30")
    board = export(root)
    review = candidate(root, "s02")
    rework = candidate(root, "m01")
    original, original_rework = review.read_bytes(), rework.read_bytes()
    out = root / "apply"
    judgment(board, "v-U29", decision="ok", comment="配置してよい")
    judgment(board, "v-U30", decision="ng", comment="最初の説明を調整")
    judgment(board, CANDIDATE, decision="ng", comment="選別用")
    assert run(root, "apply", "--board", board, "--out", out, "--dry-run") == 0
    assert "### 判定(仕上がり)" in capsys.readouterr().out
    assert original == review.read_bytes()
    assert "state: unreviewed" in candidate(root).read_text(encoding="utf-8")
    assert not out.exists()
    assert not (root / "approvals.jsonl").exists()

    assert run(root, "apply", "--board", board, "--out", out) == 0
    result = read_json(out / "apply.json")
    assert {row["kind"] for row in result["applied"]} == {"review", "candidate"}
    assert result["rework"] == [
        {"doc_id": "v-U30", "stock_no": "U30", "comment": "最初の説明を調整"},
    ]
    assert rework.read_bytes() == original_rework
    approved = review.read_text(encoding="utf-8")
    assert "state: approved" in approved
    assert "### 判定(仕上がり)\n- 判定: OK\n- 日付: 2026-12-05\n- 段階: 仕上がり" in approved.split("## メモ")[0]
    assert "- 記録元: ボード(2026-12-05 08:01・u_reviewer)" in approved
    approvals = root / "approvals.jsonl"
    row, = bridge.read_jsonl(approvals)
    assert row == {
        "stock_no": "U29", "content_key": VIDEO_KEYS["U29"], "title": "山からの返事",
        "puzzle_type": "story", "decided_by": "u_reviewer", "decided_at": JUDGMENT["at"],
        "comment": "配置してよい", "board_doc": "v-U29", "recorded_at": row["recorded_at"], "placed_at": None,
    }

    review.write_bytes(original)
    assert run(root, "apply", "--board", board, "--out", out) == 0
    assert review.read_text(encoding="utf-8") == approved
    assert run(root, "apply", "--board", board, "--out", out) == 0
    assert bridge.read_jsonl(approvals) == [row]


def test_trials_extract_new_requests_record_once_and_export(workspace: Path) -> None:
    root = workspace
    board = root / BOARD
    old = "2026-12-04T22:00:00+09:00"
    ledger = root / "trials.jsonl"
    previous = {"request_at": old, "text": "前の質問", "kind": "q_yesno", "answer": "no",
                "reply": "いいえ。", "judged_at": old, "recorded_at": old}
    bridge.write_jsonl(ledger, [{**previous, "stock_no": no} for no in ("U29", "U30", "U31")])
    judgment(board, "v-U29", trial_at=PROBE_REQUEST, trial_text=" 男は山にいますか？\r\n\n音が関係する。\n")
    judgment(board, "v-U30", trial_at="2026-12-04T13:00:00Z", trial_text="同じ依頼")
    judgment(board, "v-U31", trial_at="2026-12-04T21:59:00+09:00", trial_text="古い依頼")
    judgment(board, CANDIDATE, trial_at=PROBE_REQUEST, trial_text="候補")
    out = root / "trials-out"
    assert run(root, "trials", "--board", board, "--out", out) == 0
    text_file = out / "U29.txt"
    assert text_file.read_text(encoding="utf-8") == "男は山にいますか？\n音が関係する。\n"
    assert read_json(out / "trials.json") == [
        {"stock_no": "U29", "request_at": PROBE_REQUEST, "count": 2, "comments_file": str(text_file)},
    ]
    log_dir = root / "local-trial"
    for at in (PROBE_REQUEST, "2026-12-04T23:00:00+09:00"):
        assert run(root, "trials-record", "U29", "--request-at", at, "--log-dir", log_dir) == 0
    appended = bridge.read_jsonl(ledger)[3:]
    assert len(appended) == 2
    assert appended[0] == {
        "stock_no": "U29", "request_at": PROBE_REQUEST, "text": "男は山にいますか？",
        "kind": "q_yesno", "answer": "yes", "reply": "はい。男は山にいるよ。",
        "judged_at": "2026-12-04T14:05:13Z", "recorded_at": appended[0]["recorded_at"],
    }
    assert run(root, "trials", "--board", board, "--out", out) == 0
    assert read_json(out / "trials.json") == []
    attach(root, "U29")
    item = read_json(export(root) / "items/v-U29.json")
    assert item["trials"] == [
        appended[1], appended[0], {"stock_no": "U29", **previous},
    ]


def test_probe_summary_joins_cases_and_notes_then_exports(workspace: Path) -> None:
    root = workspace
    args = ("probe-summary", "--results", root / "probe-results.json", "--pattern", "jev-2c",
            "--problems", "U29", "U30")
    assert run(root, *args) == 0
    summary = root / "summaries/U29.json"
    assert read_json(summary)["unresolved"] == ["U29-c", "U29-d", "U29-e"]
    assert run(root, *args, "--notes", root / "probe-notes.json", "--out-dir", root / "summaries") == 0
    result = read_json(summary)
    assert result["stock_no"] == "U29" and result["pattern"] == "jev-2c"
    assert result["at"] == "2026-12-04T08:30:00Z"
    assert result["total"] == 6 and result["matched"] == 3
    assert result["unresolved"] == ["U29-d", "U29-e"]
    assert {case["id"] for case in result["cases"] if case["match"]} == {"U29-a", "U29-b", "common-1"}
    assert result["cases"][0]["expected_answer"] == "no"
    assert len(result["cases"][0]["reply"]) == 90
    assert result["notes"]["U29-c"]["action"] == "期待ラベルを見直した。"
    assert read_json(root / "summaries/U30.json")["notes"] == {}

    attach(root, "U29")
    item = read_json(export(root) / "items/v-U29.json")
    assert item["probe"]["unresolved"] == result["unresolved"]
    assert item["probe"]["cases"][0]["reply"] == result["cases"][0]["reply"][:80]
    assert read_json(summary) == result


def test_approved_mark_placed_and_prune(workspace: Path) -> None:
    root = workspace
    attach(root, "U29", "U30")
    board = export(root)
    ledger = root / "approvals.jsonl"
    bridge.write_jsonl(ledger, [
        {"stock_no": no, "content_key": VIDEO_KEYS[no], "placed_at": None} for no in ("U29", "U30")
    ])
    approved = root / "approved.txt"
    assert run(root, "approved-txt", "--out", approved) == 0
    heading, *keys = approved.read_text(encoding="utf-8").splitlines()
    assert heading.startswith("#") and keys == [VIDEO_KEYS["U29"], VIDEO_KEYS["U30"]]

    before = ledger.read_bytes()
    assert run(root, "mark-placed", "U29", "U404") == 1
    assert ledger.read_bytes() == before
    timestamp = "2026-12-05T11:00:00.000Z"
    assert run(root, "mark-placed", "U29", "--now", timestamp) == 0
    assert run(root, "mark-placed", "U29", "--now", "2026-12-06T11:00:00Z") == 0
    assert bridge.read_jsonl(ledger)[0]["placed_at"] == timestamp
    assert run(root, "approved-txt", "--out", approved) == 0
    assert approved.read_text(encoding="utf-8").splitlines()[1:] == [VIDEO_KEYS["U30"]]

    judgment(board, "v-U29", decision="ok")
    out = root / "prune"
    assert run(root, "prune", "--board", board, "--out", out, "--now", timestamp) == 0
    assert read_json(out / "prune.json") == {"hide": [{"collection": "items", "doc_id": "v-U29"}]}
    assets_path = root / "assets.json"
    assets = read_json(assets_path)
    assert assets["U29"]["removed_at"] == timestamp
    assert assets["U30"]["removed_at"] is None
    item_path = board / "items/v-U29.json"
    item = read_json(item_path)
    assert "hidden_at" not in item
    put_json(item_path, {**item, "hidden_at": timestamp})
    before = assets_path.stat().st_mtime_ns
    assert run(root, "prune", "--board", board, "--out", out, "--now", "2026-12-06T11:00:00Z") == 0
    assert read_json(out / "prune.json") == {"hide": []}
    assert read_json(assets_path) == assets and assets_path.stat().st_mtime_ns == before
    assert (board / "judgments/v-U29.json").is_file()


def test_apply_and_trials_skip_hidden_cards(workspace: Path) -> None:
    attach(workspace, "U29")
    board = export(workspace)
    source = candidate(workspace)
    original = source.read_bytes()
    for doc_id in (CANDIDATE, "v-U29"):
        path = board / "items" / f"{doc_id}.json"
        put_json(path, {**read_json(path), "hidden_at": PROBE_REQUEST})
        judgment(board, doc_id, decision="ok", trial_text="質問", trial_at=PROBE_REQUEST)

    out = workspace / "apply"
    assert run(workspace, "apply", "--board", board, "--out", out) == 0
    assert read_json(out / "apply.json") == {"applied": [], "hide": [], "rework": [], "skipped": []}
    assert source.read_bytes() == original
    assert not (workspace / "approvals.jsonl").exists()
    assert run(workspace, "trials", "--board", board, "--out", out) == 0
    assert read_json(out / "trials.json") == []


def test_export_revives_hidden_candidate_and_clears_previous_judgment(workspace: Path) -> None:
    board = export(workspace, "initial")
    path = board / "items" / f"{CANDIDATE}.json"
    desired = read_json(path)
    put_json(path, {**desired, "hidden_at": PROBE_REQUEST})
    judgment(board, CANDIDATE, decision="ok", comment="前の版の注文")
    put_json(board / "items/v-U31.json", {"lane": "review", "hidden_at": PROBE_REQUEST})
    judgment(board, "v-U31", trial_text="前の質問", trial_at=PROBE_REQUEST)

    out = export(workspace, board=board)
    plan = read_json(out / "plan.json")
    assert plan["hide"] == plan["keep_pending"] == []
    assert plan["hidden"] == [CANDIDATE, "v-U31"]
    assert plan["revived"] == [CANDIDATE]
    assert read_json(out / "items" / f"{CANDIDATE}.json") == desired
    assert read_json(out / "judgments" / f"{CANDIDATE}.json") == {"decision": None, "comment": ""}
    assert not (out / "judgments/v-U31.json").exists()


def test_cleanup_plans_hidden_documents_and_unused_attachments(workspace: Path) -> None:
    board = workspace / BOARD
    asset_path = workspace / "assets.json"
    live, url_only, registered, removed, hidden, old_version = (digit * 32 for digit in "12a456")
    put_json(board / "items/v-U29.json", {"asset_id": live, "video_url": f"/_blob/{url_only}"})
    put_json(board / "items/v-U31.json", {"asset_id": hidden, "hidden_at": PROBE_REQUEST})
    put_json(board / "items/c-hidden.json", {"hidden_at": PROBE_REQUEST})
    judgment(board, "v-U29", decision="ok")
    judgment(board, "v-U31", decision="ok")
    judgment(board, "v-U32", decision="ok")
    put_json(asset_path, {
        "U29": {"asset_id": registered.upper(), "removed_at": None},
        "U33": {"asset_id": removed, "removed_at": PROBE_REQUEST},
    })
    listing = workspace / "assets.txt"
    listing.write_text("\n".join(f"- /_blob/{asset}  video/mp4" for asset in (
        live, url_only, registered, removed, hidden, old_version, old_version, "f" * 64,
    )), encoding="utf-8")
    original_assets = asset_path.read_bytes()
    out = workspace / "cleanup"
    assert run(workspace, "cleanup", "--board", board, "--asset-list", listing,
               "--out", out, "--now", PROBE_REQUEST) == 0
    assert read_json(out / "cleanup.json") == {
        "generated_at": "2026-12-04T14:00:00.000Z",
        "delete_docs": [
            {"collection": "items", "doc_id": "c-hidden"},
            {"collection": "items", "doc_id": "v-U31"},
            {"collection": "judgments", "doc_id": "v-U31"},
            {"collection": "judgments", "doc_id": "v-U32"},
        ],
        "delete_assets": [removed, hidden, old_version],
        "kept_assets": [live, url_only, registered],
    }
    assert (board / "items/v-U31.json").is_file() and (board / "judgments/v-U31.json").is_file()
    assert asset_path.read_bytes() == original_assets


def test_export_candidate_memo_uses_latest_version(workspace: Path) -> None:
    path = candidate(workspace)
    replace(path, "## 版 2", "## 見回りのメモ(候補)\n- 旧版の注記\n\n## 版 2")
    out = export(workspace, "without-note")
    item_path = Path("items") / f"{CANDIDATE}.json"
    assert "patrol_note" not in read_json(out / item_path)
    replace(path, "### 判定\n- 判定:\n", (
        "## 見回りのメモ（候補）\n- 照合済み\n- 別解なし\n\n### 判定\n- 判定:\n"
    ))
    noted = export(workspace, "with-note", board=out)
    assert read_json(noted / item_path)["patrol_note"] == "照合済み\n別解なし"
    assert CANDIDATE not in read_json(noted / "plan.json")["unchanged"]


def test_export_orders_for_clean_copy_and_placement(workspace: Path) -> None:
    source = candidate(workspace, "s02")
    replace(source, "state: drafting", "state: unreviewed")
    replace(source, "### 判定\n- 判定:\n", "## 見回りのメモ(候補)\n- 照合済み\n\n### 判定\n- 判定:\n")
    board = export(workspace, "candidate-inbox")
    doc_id = "c-2026-12-s02"
    judgment(board, doc_id, decision="ok", comment="清書ではヒントを短く")
    out = export(workspace, "candidate-with-order", board=board)
    assert read_json(out / "items" / f"{doc_id}.json")["ok_comment"] == "清書ではヒントを短く"
    assert run(workspace, "apply", "--board", board, "--out", workspace / "apply") == 0
    assert "- 理由(任意): 清書ではヒントを短く" in source.read_text(encoding="utf-8")

    replace(source, "state: ok", "state: drafting")
    replace(source, "## メモ", "## 見回りのメモ(仕上がり)\n- ヒントを短くした\n\n## メモ")
    attach(workspace, "U29")
    review = export(workspace, "review-inbox")
    item_path = Path("items/v-U29.json")
    review_item = read_json(review / item_path)
    assert review_item["ok_comment"] == "清書ではヒントを短く"
    assert review_item["patrol_note"] == "ヒントを短くした"
    with source.open("a", encoding="utf-8") as stream:
        stream.write("\n## 見回りのメモ(仕上がり)\n- 動画を作り直した\n")
    revised = export(workspace, "review-revised", board=review)
    assert "v-U29" not in read_json(revised / "plan.json")["unchanged"]
    assert read_json(revised / item_path)["patrol_note"] == "動画を作り直した"

    judgment(revised, "v-U29", decision="ok", comment="配置は土曜に")
    assert run(workspace, "apply", "--board", revised, "--out", workspace / "apply") == 0
    awaiting_placement = export(workspace, "awaiting-placement", board=revised)
    plan = read_json(awaiting_placement / "plan.json")
    assert "v-U29" in plan["keep_pending"] and "v-U29" not in plan["unchanged"]
    item = read_json(awaiting_placement / item_path)
    assert item["ok_comment"] == "配置は土曜に" and item["patrol_note"] == "動画を作り直した"
    assert item["asset_id"] == review_item["asset_id"]


def test_export_loads_dated_stock_files(workspace: Path) -> None:
    (workspace / "set/batch-02").rename(workspace / "set/2026-12-04")
    attach(workspace, "U29")
    out = export(workspace)
    assert read_json(out / "items/v-U29.json")["content_key"] == VIDEO_KEYS["U29"]


@pytest.mark.parametrize(("now", "posts", "until", "label", "days"), [
    ("2026-12-12T19:59:00+09:00", 1, "2026-12-12", "12月12日(土)", 1),
    ("2026-12-12T20:00:00+09:00", 1, "2026-12-13", "12月13日(日)", 2),
    ("2026-12-14T19:00:00", 2, "2026-12-17", "12月17日(木)", 4),
    ("2026-12-12T10:59:00Z", 5, "2026-12-19", "12月19日(土)", 8),
    ("2026-12-12T20:00:00+09:00", 0, None, None, 0),
])
def test_inventory_jst_boundaries(
    workspace: Path, capsys: pytest.CaptureFixture,
    now: str, posts: int, until: str | None, label: str | None, days: int,
) -> None:
    assert run(workspace, "inventory", "--unused-built", str(posts), "--now", now) == 0
    result = json.loads(capsys.readouterr().out)
    assert result == {
        "unused_built": posts, "posts": posts, "until": until, "until_label": label,
        "days": days, "at": bridge.iso_utc(bridge.parse_datetime(now)),
    }


def test_inventory_query_tsv_data_api_and_report(workspace: Path) -> None:
    root = workspace
    tsv = root / "query.tsv"
    tsv.write_text("active_total\tunused_built\tunbuilt\tlast_used_at\n12\t3\t1\tNULL\n", encoding="utf-8")
    now = "2026-12-12T20:00:00+09:00"
    inventory = root / "inventory.json"
    assert run(root, "inventory", "--query-tsv", tsv, "--now", now, "--out", inventory) == 0
    snapshot = read_json(inventory)
    assert snapshot["unused_built"] == 3 and snapshot["until"] == "2026-12-17"
    api = root / "data-api.json"
    for metadata in ({}, {"columnMetadata": [
        {"label": key, "name": ""} for key in ("active_total", "unused_built", "unbuilt", "last_used_at")
    ]}):
        put_json(api, {
            "records": [[{"longValue": 12}, {"stringValue": "3"}, {"longValue": 1}, {"isNull": True}]],
            **metadata,
        })
        assert run(root, "inventory", "--data-api-json", api, "--now", now, "--out", inventory) == 0
        assert read_json(inventory) == snapshot

    report = root / "report.json"
    put_json(inventory, {**snapshot, "extra": "discard this"})
    assert run(root, "report", "--trigger", "relay", "--line", "候補を更新", "--line", "承認 1 件",
               "--next", "翌日", "--inventory", inventory, "--out", report, "--now", now) == 0
    assert read_json(report) == {
        "at": snapshot["at"], "trigger": "relay", "lines": ["候補を更新", "承認 1 件"],
        "next": "翌日", "inventory": snapshot,
    }
