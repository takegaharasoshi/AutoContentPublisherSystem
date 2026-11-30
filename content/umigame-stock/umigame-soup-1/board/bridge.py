#!/usr/bin/env python3
"""Bridge the Kamerock board's JSON dumps and the local repository."""

from __future__ import annotations

import argparse
import csv
import difflib
import hashlib
import importlib.util
import json
import os
import re
import stat
import sys
import tempfile
import unicodedata
from dataclasses import dataclass
from datetime import datetime, time, timedelta, timezone
from pathlib import Path
from typing import Any


BOARD_DIR = Path(__file__).resolve().parent
SET_DIR = BOARD_DIR.parent
REPO_ROOT = SET_DIR.parents[2]
SET_CODE = "umigame-soup-1"
VIDEO_WORK = REPO_ROOT / "content" / "video-build" / SET_CODE / "work"
PREVIEW_DIR = BOARD_DIR / "work" / "preview"
UTC = timezone.utc
JST = timezone(timedelta(hours=9))
POSTING_DAYS = {1, 3, 5, 6}
WEEKDAYS = "月火水木金土日"
DECISIONS = {"ok": "OK", "ng": "NG", "hold": "保留"}
CANDIDATE_STATES = ("unreviewed", *DECISIONS)
STATES = (*CANDIDATE_STATES, "drafting", "approved", "final_ng", "withdrawn")
PUZZLE_TYPES = {"s": "story", "m": "misdirection"}
MONTH = r"[0-9]{4}-(?:0[1-9]|1[0-2])"
CANDIDATE_ID = r"[sm][0-9]{2,}"
STOCK_NO = r"U[0-9]+"
VERSION_HEADING = re.compile(r"^##\s+版\s*(\d+)(?=[\s(（]|$)")
JUDGMENT_HEADING = re.compile(r"^###\s+判定(?:\(ボードでの付け直し\))?$")
MARKDOWN_HEADING = re.compile(r"^(#{1,6})[ \t]+([^\r\n]*)", re.MULTILINE)
CANDIDATE_MEMO = "見回りのメモ(候補)"
PARENS = str.maketrans("（）", "()")
ASSET_ID_PATTERN = re.compile(r"(?<![0-9a-f])[0-9a-f]{32}(?![0-9a-f])")
STOCK_FIELDS = (
    "title", "difficulty", "problem_text", "truth", "fact_sheet",
    "expected_questions", "hook", "play_example", "core_points", "reveal_text",
    "judge_criteria", "core_words", "caption", "narration", "core",
)
KANA = str.maketrans({
    code: code - 0x60 for code in (*range(0x30A1, 0x30F7), 0x30FD, 0x30FE)
})
RESOLVED_CAUSES = {"label", "wobble", "fact_sheet"}
INVENTORY_COLUMNS = ("active_total", "unused_built", "unbuilt", "last_used_at")
INVENTORY_FIELDS = ("unused_built", "posts", "until", "until_label", "days", "at")


def iso_utc(value: datetime | None = None) -> str:
    """Format a timestamp for the board."""
    value = value or datetime.now(UTC)
    if value.tzinfo is None:
        value = value.replace(tzinfo=JST)
    return value.astimezone(UTC).isoformat(timespec="milliseconds").replace("+00:00", "Z")


def parse_datetime(value: str) -> datetime:
    """Read an ISO timestamp, treating an omitted offset as JST."""
    value = value.strip().replace("Z", "+00:00")
    # Python 3.8 accepts only three or six fractional digits.
    value = re.sub(r"\.(\d+)", lambda match: "." + match[1][:6].ljust(6, "0"), value)
    parsed = datetime.fromisoformat(value)
    return parsed if parsed.tzinfo else parsed.replace(tzinfo=JST)


def load_json(path: Path, default: Any = None) -> Any:
    """Read local JSON, with a default for a missing file."""
    if not path.exists():
        return default
    return json.loads(path.read_text(encoding="utf-8"))


def json_object(path: Path, default: Any = None) -> dict[str, Any]:
    """Read a JSON document whose top-level value is an object."""
    value = load_json(path, default)
    if not isinstance(value, dict):
        raise ValueError(f"JSON object が必要です: {path}")
    return value


def write_text(path: Path, body: str) -> None:
    """Replace an output file atomically and preserve existing permissions."""
    path.parent.mkdir(parents=True, exist_ok=True)
    stream = tempfile.NamedTemporaryFile(dir=path.parent, delete=False)
    temporary = Path(stream.name)
    try:
        with stream:
            stream.write(body.encode("utf-8"))
        if path.exists():
            temporary.chmod(stat.S_IMODE(path.stat().st_mode))
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)


def write_json(path: Path, value: Any) -> None:
    """Write UTF-8 JSON for ArtifactData or the next bridge command."""
    write_text(path, json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def read_documents(directory: Path) -> dict[str, dict[str, Any]]:
    """Load the one-file-per-document format from ArtifactData list."""
    return {path.stem: json_object(path) for path in sorted(directory.glob("*.json"))}


def read_jsonl(path: Path) -> list[dict[str, Any]]:
    """Read a ledger, ignoring blank lines."""
    if not path.exists():
        return []
    rows = []
    with path.open(encoding="utf-8") as stream:
        for number, line in enumerate(stream, 1):
            if not line.strip():
                continue
            row = json.loads(line)
            if not isinstance(row, dict):
                raise ValueError(f"JSON object が必要です: {path} の {number} 行目")
            rows.append(row)
    return rows


def write_jsonl(path: Path, rows: list[dict[str, Any]]) -> None:
    """Replace a ledger with its existing and newly recorded rows."""
    write_text(path, "".join(
        json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n" for row in rows
    ))


def display_path(path: Path, *, fallback_root: Path | None = None) -> str:
    """Use repository-relative paths and support candidates kept in scratch trees."""
    path = path.resolve()
    try:
        return path.relative_to(REPO_ROOT).as_posix()
    except ValueError:
        return path.relative_to(fallback_root).as_posix() if fallback_root else str(path)


@dataclass
class Candidate:
    """A candidate file and its original front matter."""

    path: Path
    text: str
    meta: dict[str, str]

    @property
    def doc_id(self) -> str:
        """Return the board identifier for this candidate."""
        return f"c-{self.meta['batch']}-{self.meta['id']}"

    @property
    def core_terms(self) -> list[str]:
        """Return the nonblank terms provided by the writer."""
        return [term.strip() for term in re.split("[,，]", self.meta.get("core_terms", ""))
                if term.strip()]


def read_candidate(path: Path) -> Candidate:
    """Read and validate the candidate's front matter."""
    text = path.read_bytes().decode("utf-8")
    lines = text.splitlines()
    try:
        if not lines or lines[0] != "---":
            raise ValueError("先頭のフロントマターがありません")
        end = lines.index("---", 1)
        meta = {}
        for line in lines[1:end]:
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            key, sep, value = line.partition(":")
            key, value = key.strip(), value.strip()
            if not sep or not key or key in meta:
                raise ValueError(f"フロントマターの項目が不正です: {line}")
            # A hash in the display name must reach export's validation.
            if key not in {"name", "core_terms"}:
                value = re.split(r"\s+#|^#", value, maxsplit=1)[0].rstrip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
                value = value[1:-1]
            meta[key] = value

        cand_id, batch = meta.get("id", ""), meta.get("batch", "")
        if (not re.fullmatch(CANDIDATE_ID, cand_id) or cand_id != path.stem
                or not int(cand_id[1:])):
            raise ValueError("id はファイル名と同じ s01 / m01 形式で指定してください")
        if not re.fullmatch(MONTH, batch) or batch != path.parent.name:
            raise ValueError("batch はディレクトリ名と同じ YYYY-MM 形式で指定してください")
        if meta.get("puzzle_type") != PUZZLE_TYPES[cand_id[0]]:
            raise ValueError("puzzle_type が id の頭文字と一致しません")
        if meta.get("state") not in STATES:
            raise ValueError("state が不正です")
        if not re.fullmatch(r"[1-9][0-9]*", meta.get("version", "")):
            raise ValueError("version は正の整数で指定してください")
    except ValueError as exc:
        raise ValueError(f"{path}: {exc}") from exc
    return Candidate(path, text, meta)


def discover_candidates(root: Path) -> list[Candidate]:
    """Read candidates from a single month or the root of all monthly directories."""
    root = root.resolve()
    pattern = "*.md" if re.fullmatch(MONTH, root.name) else "*/*.md"
    candidates = []
    for path in sorted(root.glob(pattern)):
        if (not re.fullmatch(MONTH, path.parent.name)
                or path.stem.upper() in {"README", "INDEX"} or path.name.startswith("_")
                or path.resolve() != path):
            continue
        candidate = read_candidate(path)
        if candidate.meta.get("example", "").lower() != "true":
            candidates.append(candidate)
    return candidates


def latest_version(candidate: Candidate, lines: list[str]) -> tuple[int, int]:
    """Find the start and end of the latest Markdown version."""
    versions = [(int(match[1]), index) for index, line in enumerate(lines)
                if (match := VERSION_HEADING.match(line))]
    if not versions:
        raise ValueError("版 N の見出しがありません")
    number, start = max(versions)
    if number != int(candidate.meta["version"]):
        raise ValueError("version が本文の最新の版と一致しません")
    end = next((i for i in range(start + 1, len(lines))
                if (heading := MARKDOWN_HEADING.match(lines[i])) and heading[1] == "##"
                and heading[2].strip().translate(PARENS) != CANDIDATE_MEMO), len(lines))
    return start, end


def patrol_note(text: str, stage: str) -> str:
    """Read the last level-two patrol memo for the given stage."""
    heading = f"見回りのメモ({stage})"
    end = len(text)
    headings = MARKDOWN_HEADING.finditer(text)
    for match in reversed(list(headings)):
        title = match[2].strip().translate(PARENS)
        if match[1] == "##" and title == heading:
            lines = (line.strip() for line in text[match.end():end].splitlines())
            return "\n".join(line[2:].strip() if line.startswith("- ") else line
                             for line in lines if line and line != "-")
        end = match.start()
    return ""


def ok_comment(candidate: Candidate, stage: str) -> str:
    """Read the reason for the latest judgment in the given stage if it was OK."""
    lines = candidate.text.splitlines()
    try:
        start, end = latest_version(candidate, lines)
    except ValueError:
        return ""
    sections = re.split(r"(?m)^#{2,6}[ \t]+", "\n".join(lines[start + 1:end]))
    for section in reversed(sections[1:]):
        title, _, body = section.partition("\n")
        if not title.startswith("判定"):
            continue
        fields = dict(re.findall(r"(?m)^-[ \t]+([^:\n]+):[ \t]*(.*)$", body))
        if fields.get("段階", "").strip() == stage:
            if fields.get("判定", "").strip() == "OK":
                return fields.get("理由(任意)", "").strip()
            break
    return ""


def review_notes(candidate: Candidate, approval: dict[str, Any] | None = None) -> dict[str, str]:
    """Export the review memo and the order relevant to the current stage."""
    note = patrol_note(candidate.text, "仕上がり")
    placement = (approval.get("comment") or ok_comment(candidate, "仕上がり")) if approval else ""
    comment = placement.strip() or ok_comment(candidate, "候補")
    return {key: value for key, value in (("patrol_note", note), ("ok_comment", comment)) if value}


def candidate_doc(candidate: Candidate, root: Path) -> dict[str, Any]:
    """Build the document for an unreviewed candidate's latest version."""
    lines = candidate.text.splitlines()
    start, end = latest_version(candidate, lines)
    field_names = {
        "コア宣言": "core", "問題文の案": "problem",
        "正解判定": "correct", "照合メモ": "match_note",
    }
    fields = {}
    for line in lines[start + 1:end]:
        if MARKDOWN_HEADING.match(line):
            break
        line = line.strip()
        if not line.startswith("- "):
            continue
        label, sep, value = line[2:].partition(":")
        if sep and label in field_names:
            fields[field_names[label]] = value.strip()
    missing = [label for label, key in field_names.items() if key not in fields]
    if missing:
        raise ValueError(f"最新版に項目がありません: {', '.join(missing)}")
    item = {
        "lane": "candidate", "puzzle_type": candidate.meta["puzzle_type"],
        "name": candidate.meta.get("name", ""), **fields, "batch": candidate.meta["batch"],
        "cand_id": candidate.meta["id"], "src": display_path(candidate.path, fallback_root=root.resolve()),
    }
    note = patrol_note("\n".join(lines[start:end]), "候補")
    if note:
        item["patrol_note"] = note
    return item


def normalized(value: str) -> str:
    """Normalize width and compare standard hiragana and katakana as one script."""
    folded = unicodedata.normalize("NFKC", value)
    return unicodedata.normalize("NFC", unicodedata.normalize("NFD", folded).translate(KANA))


def matching_term(text: str, terms: list[str]) -> str | None:
    """Return the first nonblank term occurring in the normalized text."""
    folded = normalized(text)
    return next((term for term in terms if term.strip() and normalized(term.strip()) in folded), None)


def validate_name(name: str, terms: list[str], extra_terms: list[str] | None = None) -> None:
    """Check the short display name against both sets of spoiler terms."""
    name = name.strip()
    if not name:
        raise ValueError("name が空です")
    if len(name) > 16:
        raise ValueError("name は 16 字以内にしてください")
    if "#" in normalized(name):
        raise ValueError("name に # は使えません")
    if not terms:
        raise ValueError("core_terms が空です")
    word = matching_term(name, terms + (extra_terms or []))
    if word:
        raise ValueError(f"name に真相の語「{word}」が含まれています")


def load_stock(path: Path) -> list[dict[str, Any]]:
    """Load ITEMS with access to the batch's common directory, without bytecode writes."""
    spec = importlib.util.spec_from_file_location("_umigame_board_stock", path)
    if spec is None or spec.loader is None:
        raise ValueError(f"stock_items.py を読み込めません: {path}")
    module = importlib.util.module_from_spec(spec)
    old_path, old_bytecode = sys.path[:], sys.dont_write_bytecode
    old_common = sys.modules.pop("umigame_common", None)
    try:
        sys.path.insert(0, str(path.resolve().parent.parent / "common"))
        sys.dont_write_bytecode = True
        spec.loader.exec_module(module)
    finally:
        sys.path[:] = old_path
        sys.dont_write_bytecode = old_bytecode
        sys.modules.pop("umigame_common", None)
        if old_common is not None:
            sys.modules["umigame_common"] = old_common
    items = getattr(module, "ITEMS", None)
    if not isinstance(items, list) or any(not isinstance(item, dict) for item in items):
        raise ValueError(f"ITEMS は dict のリストである必要があります: {path}")
    return items


def file_sha256(path: Path) -> str:
    """Calculate a video's SHA-256 without loading the whole file into memory."""
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def trial_timestamp(row: dict[str, Any]) -> datetime:
    """Return the instant a trial was requested."""
    return parse_datetime(row["request_at"])


def probe_for_board(path: Path) -> dict[str, Any] | None:
    """Load a probe summary with short reply previews for the board."""
    if not path.is_file():
        return None
    summary = json_object(path)
    for case in summary["cases"]:
        if isinstance(case.get("reply"), str):
            case["reply"] = case["reply"][:80]
    return summary


def build_review_items(
    candidates: list[Candidate], set_dir: Path, video_work: Path,
    assets: dict[str, Any], approved: set[str], probe_dir: Path,
    trial_rows: list[dict[str, Any]],
) -> tuple[dict[str, Any], list[dict[str, Any]], list[str]]:
    """Join drafting candidates, stock, built videos and uploaded assets."""
    drafts: dict[str, Candidate] = {}
    errors = []
    for candidate in candidates:
        stock_no = candidate.meta.get("stock_no", "")
        if candidate.meta["state"] != "drafting" or not stock_no or stock_no in approved:
            continue
        if not re.fullmatch(STOCK_NO, stock_no) or stock_no in drafts:
            errors.append(f"{candidate.path}: stock_no が不正または重複しています: {stock_no}")
        else:
            drafts[stock_no] = candidate
    if not drafts:
        return {}, [], errors

    manifest = json_object(video_work / "manifest.json", {})
    stock = {}
    stock_paths = [*set_dir.glob("batch-*/stock_items.py"), *set_dir.glob("20??-??-??/stock_items.py")]
    for path in sorted(stock_paths):
        for row in load_stock(path):
            stock_no = row.get("no")
            if stock_no in drafts:
                if stock_no in stock:
                    errors.append(f"{path}: stock_items.py の no が重複しています: {stock_no}")
                stock[stock_no] = row

    trials = {}
    for row in sorted(trial_rows, key=lambda row: (
        trial_timestamp(row), parse_datetime(row.get("judged_at") or row["request_at"]),
        parse_datetime(row.get("recorded_at") or row["request_at"]),
    ), reverse=True):
        trials.setdefault(row["stock_no"], []).append(row)

    desired, needs_upload = {}, []
    video_work = video_work.resolve()
    for stock_no in sorted(stock, key=lambda no: (int(no[1:]), no)):
        row = stock[stock_no]
        record = manifest.get(row["content_key"])
        if not record or not record.get("video"):
            continue
        candidate = drafts[stock_no]
        try:
            name, title = candidate.meta.get("name", ""), row["title"]
            words = row["core_words"]["words"]
            validate_name(name, candidate.core_terms, words)
            word = matching_term(title, words)
            if word:
                raise ValueError(f"title に真相の語「{word}」が含まれています")
            if row["puzzle_type"] != candidate.meta["puzzle_type"]:
                raise ValueError("素材の puzzle_type が候補と一致しません")
            video_path = (video_work / record["video"]).resolve()
            video_path.relative_to(video_work)
            if not video_path.is_file():
                raise ValueError(f"動画ファイルがありません: {video_path}")
            sha = file_sha256(video_path)
            asset = assets.get(stock_no, {})
            if asset.get("sha256") != sha or asset.get("removed_at"):
                # The source exceeds the 20 MiB asset cap, so the board gets a
                # downscaled preview (make_preview.sh); sha256 stays on the source.
                needs_upload.append({
                    "stock_no": stock_no, "content_key": row["content_key"],
                    "video_path": str(video_path), "sha256": sha,
                    "size": video_path.stat().st_size,
                    "preview_path": str(PREVIEW_DIR / f"{row['content_key']}.mp4"),
                })
                continue
            asset_id = asset.get("asset_id")
            if not isinstance(asset_id, str) or not re.fullmatch(r"[0-9a-fA-F]{32}", asset_id):
                raise ValueError("添付の asset_id が不正です")
            desired[f"v-{stock_no}"] = {
                "lane": "review", "name": name, "stock_no": stock_no,
                "content_key": row["content_key"], "puzzle_type": row["puzzle_type"],
                **{field: row[field] for field in STOCK_FIELDS},
                **review_notes(candidate),
                "asset_id": asset_id, "video_url": f"/_blob/{asset_id}",
                "probe": probe_for_board(probe_dir / f"{stock_no}.json"),
                "trials": trials.get(stock_no, []), "order": len(desired) + 1,
            }
        except (KeyError, OSError, TypeError, ValueError) as exc:
            errors.append(f"{candidate.path} ({stock_no}): {exc}")
    return desired, needs_upload, errors


def export_board(
    out_dir: Path, *, candidate_root: Path, set_dir: Path, video_work: Path,
    approvals_path: Path, assets_path: Path, probe_dir: Path, trials_path: Path,
    board_dir: Path | None = None,
) -> tuple[dict[str, Any], list[str]]:
    """Write the board documents and diff only after validation succeeds."""
    candidates = discover_candidates(candidate_root)
    inbox = [candidate for candidate in candidates if candidate.meta["state"] == "unreviewed"]
    inbox.sort(key=lambda candidate: (
        candidate.meta["batch"], candidate.meta["id"][0] != "s",
        int(candidate.meta["id"][1:]),
    ))
    desired, errors = {}, []
    for order, candidate in enumerate(inbox, 1):
        try:
            item = candidate_doc(candidate, candidate_root)
            validate_name(item["name"], candidate.core_terms)
            desired[candidate.doc_id] = {**item, "order": order}
        except ValueError as exc:
            errors.append(f"{candidate.path}: {exc}")

    approvals = {row["stock_no"]: row for row in read_jsonl(approvals_path)}
    trial_rows = read_jsonl(trials_path)
    review, needs_upload, review_errors = build_review_items(
        candidates, set_dir, video_work, json_object(assets_path, {}),
        set(approvals), probe_dir, trial_rows,
    )
    errors.extend(review_errors)
    if errors:
        return {}, errors

    desired.update(review)
    items = read_documents(board_dir / "items") if board_dir else {}
    judgments = read_documents(board_dir / "judgments") if board_dir else {}
    hidden = {doc_id for doc_id, item in items.items() if item.get("hidden_at")}
    revived = sorted(desired.keys() & hidden)
    latest = latest_trials(trial_rows)
    pending = {
        doc_id for doc_id, judgment in judgments.items()
        if doc_id not in hidden and (judgment.get("decision") is not None
                                     or pending_trial(doc_id, judgment, latest) is not None)
    }
    # Approved cards stay visible until prune hides them after placement.
    pending.update(f"v-{no}" for no in approvals)
    obsolete = items.keys() - desired.keys() - hidden
    keep_pending = obsolete & pending

    # Preserve pending cards and attachments while updating the notes used for placement.
    by_stock = {candidate.meta.get("stock_no"): candidate for candidate in candidates}
    for stock_no, approval in approvals.items():
        doc_id = f"v-{stock_no}"
        if doc_id not in keep_pending or approval.get("placed_at"):
            continue
        item = items[doc_id]
        candidate = by_stock.get(stock_no)
        if item.get("lane") != "review" or candidate is None:
            continue
        updated = {key: value for key, value in item.items() if key not in {"patrol_note", "ok_comment"}}
        updated.update(review_notes(candidate, approval))
        if updated != item:
            desired[doc_id] = updated

    for doc_id, item in desired.items():
        if item["lane"] != "candidate" or doc_id in hidden:
            continue
        judgment = judgments.get(doc_id, {})
        comment = judgment.get("comment")
        if judgment.get("decision") == "ok" and isinstance(comment, str) and comment.strip():
            item["ok_comment"] = comment.strip()

    unchanged = {doc_id for doc_id, item in desired.items() if items.get(doc_id) == item}
    plan = {
        "generated_at": iso_utc(),
        "set": sorted(desired), "existing": sorted(desired.keys() & items.keys()),
        "unchanged": sorted(unchanged),
        "hide": [{"collection": "items", "doc_id": doc_id} for doc_id in sorted(obsolete - pending)],
        "hidden": sorted(hidden), "revived": revived,
        "keep_pending": sorted(keep_pending), "needs_upload": needs_upload,
    }
    for doc_id, item in desired.items():
        if doc_id not in unchanged:
            write_json(out_dir / "items" / f"{doc_id}.json", item)
    for doc_id in revived:
        if doc_id in judgments:
            write_json(out_dir / "judgments" / f"{doc_id}.json", {"decision": None, "comment": ""})
    write_json(out_dir / "plan.json", plan)
    return plan, []


def update_state(text: str, state: str) -> str:
    """Replace only the front-matter state, preserving formatting and comments."""
    lines = text.splitlines(keepends=True)
    end = next(i for i in range(1, len(lines)) if lines[i].strip() == "---")
    for index in range(1, end):
        match = re.match(r"^(\s*state\s*:\s*)\S+?(\s*(?:#.*)?)(\r?\n)?$", lines[index])
        if match:
            lines[index] = match[1] + state + match[2] + (match[3] or "")
            return "".join(lines)
    raise ValueError("フロントマターに state がありません")


def judgment_rows(
    decision: str, stage: str, judgment: dict[str, Any], now: datetime,
) -> dict[str, str]:
    """Format judgment fields using the candidate log's JST date and origin."""
    local = parse_datetime(judgment["at"]).astimezone(JST) if judgment.get("at") else now.astimezone(JST)
    reviewer = " ".join(str(judgment.get("by") or "").splitlines())
    comment = re.sub(r"\s*[\r\n]+\s*", " ", str(judgment.get("comment") or "")).strip()
    return {
        "判定": DECISIONS[decision], "日付": local.strftime("%Y-%m-%d"),
        "段階": stage, "理由(任意)": comment,
        "記録元": f"ボード({local:%Y-%m-%d %H:%M}・{reviewer})",
    }


def record_judgment(
    candidate: Candidate, rows: dict[str, str], state: str, *, review: bool = False,
) -> str:
    """Fill a blank judgment or append a record under the newest version."""
    lines = candidate.text.splitlines(keepends=True)
    start, end = latest_version(candidate, lines)
    newline = "\r\n" if lines[0].endswith("\r\n") else "\n"
    rendered = {key: f"- {key}: {value}".rstrip() + newline for key, value in rows.items()}
    heading = "### 判定(仕上がり)" if review else "### 判定"
    matches = [i for i in range(start + 1, end)
               if JUDGMENT_HEADING.fullmatch(lines[i].strip())] if not review else []
    if matches:
        block_start = matches[-1]
        block_end = next((i for i in range(block_start + 1, end)
                          if MARKDOWN_HEADING.match(lines[i])), end)
        fields = {}
        for i in range(block_start + 1, block_end):
            line = lines[i].strip()
            if line.startswith("- "):
                label, _, _ = line[2:].partition(":")
                if label in rows:
                    fields[label] = i
        current = {key: lines[index].split(":", 1)[1].strip() for key, index in fields.items()}
        if current == rows:
            return update_state(candidate.text, state)
        if not current.get("判定"):
            for key, index in fields.items():
                lines[index] = rendered[key]
            after_fields = max(fields.values(), default=block_start) + 1
            lines[after_fields:after_fields] = [row for key, row in rendered.items() if key not in fields]
            return update_state("".join(lines), state)
        heading = "### 判定(ボードでの付け直し)"

    insert = end
    while insert > start and not lines[insert - 1].strip():
        insert -= 1
    if not lines[insert - 1].endswith(newline):
        lines[insert - 1] += newline
    block = [newline, heading + newline, *rendered.values()]
    if insert == end and end < len(lines):
        block.append(newline)
    lines[insert:insert] = block
    return update_state("".join(lines), state)


def apply_board(
    board_dir: Path, out_dir: Path, *, candidate_root: Path, approvals_path: Path,
    dry_run: bool = False, now: datetime | None = None,
) -> tuple[dict[str, Any], list[tuple[Path, str, str]], list[dict[str, Any]]]:
    """Copy visible judgments and plan hiding the transcribed candidates."""
    now = now or datetime.now(UTC)
    items = read_documents(board_dir / "items")
    judgments = read_documents(board_dir / "judgments")
    candidates = discover_candidates(candidate_root)
    by_doc = {candidate.doc_id: candidate for candidate in candidates}
    by_stock: dict[str, list[Candidate]] = {}
    for candidate in candidates:
        if candidate.meta.get("stock_no"):
            by_stock.setdefault(candidate.meta["stock_no"], []).append(candidate)
    approvals = read_jsonl(approvals_path)
    approved = {row["stock_no"]: row for row in approvals}

    result: dict[str, Any] = {"applied": [], "hide": [], "rework": [], "skipped": []}
    changes = []
    appended = []

    def skip(doc_id: str, reason: str) -> None:
        result["skipped"].append({"doc_id": doc_id, "reason": reason})

    for doc_id, item in items.items():
        if item.get("hidden_at"):
            continue
        judgment = judgments.get(doc_id, {})
        decision = judgment.get("decision")
        if decision is None:
            continue
        lane = item.get("lane")
        if lane == "candidate":
            if decision not in DECISIONS:
                skip(doc_id, f"候補の判定が不正: {decision}")
                continue
            candidate = by_doc.get(doc_id)
            if candidate is None:
                skip(doc_id, "候補ファイルが見つかりません")
                continue
            if candidate.meta["state"] not in CANDIDATE_STATES:
                skip(doc_id, f"保護: state={candidate.meta['state']}")
                continue
            rows = judgment_rows(decision, "候補", judgment, now)
            updated = record_judgment(candidate, rows, decision)
            result["hide"].append({"collection": "items", "doc_id": doc_id})
        elif lane == "review":
            stock_no = item.get("stock_no", "")
            if (not isinstance(stock_no, str) or not re.fullmatch(STOCK_NO, stock_no)
                    or doc_id != f"v-{stock_no}"):
                skip(doc_id, "仕上がりの stock_no が不正です")
                continue
            if decision == "ng":
                result["rework"].append({
                    "doc_id": doc_id, "stock_no": stock_no, "comment": judgment.get("comment", ""),
                })
                continue
            if decision != "ok":
                skip(doc_id, f"仕上がりの判定が不正: {decision}")
                continue
            matches = by_stock.get(stock_no, [])
            if len(matches) != 1:
                skip(doc_id, "仕上がりに対応する候補ファイルを一意に決められません")
                continue
            candidate = matches[0]
            state = candidate.meta["state"]
            approval = approved.get(stock_no)
            if state == "drafting":
                if approval is None:
                    approval = {
                        "stock_no": stock_no, "content_key": item["content_key"],
                        "title": item["title"], "puzzle_type": item["puzzle_type"],
                        "decided_by": judgment.get("by"), "decided_at": judgment.get("at"),
                        "comment": judgment.get("comment", ""), "board_doc": doc_id,
                        "recorded_at": iso_utc(now), "placed_at": None,
                    }
                    appended.append(approval)
                recorded = {
                    "at": approval["decided_at"] or approval["recorded_at"],
                    "by": approval["decided_by"], "comment": approval["comment"],
                }
                rows = judgment_rows("ok", "仕上がり", recorded, now)
                updated = record_judgment(candidate, rows, "approved", review=True)
            elif state == "approved" and approval is not None:
                updated = candidate.text
            else:
                skip(doc_id, f"保護: state={state}")
                continue
        else:
            skip(doc_id, f"lane が不正: {lane}")
            continue

        if updated != candidate.text:
            changes.append((candidate.path, candidate.text, updated))
        result["applied"].append({
            "doc_id": doc_id, "kind": lane, "file": display_path(candidate.path), "decision": decision,
        })

    if not dry_run:
        # If interrupted here, the next apply can finish the candidate from the ledger.
        if appended:
            write_jsonl(approvals_path, approvals + appended)
        for path, _original, changed in changes:
            write_text(path, changed)
        write_json(out_dir / "apply.json", result)
    return result, changes, appended


def latest_trials(rows: list[dict[str, Any]]) -> dict[str, datetime]:
    """Index the newest recorded request per problem."""
    latest = {}
    for row in rows:
        stock_no, stamp = row["stock_no"], trial_timestamp(row)
        if stock_no not in latest or stamp > latest[stock_no]:
            latest[stock_no] = stamp
    return latest


def pending_trial(
    doc_id: str, judgment: dict[str, Any], latest: dict[str, datetime],
) -> tuple[str, str, list[str]] | None:
    """Return a newer trial request for a review document."""
    match = re.fullmatch(f"v-({STOCK_NO})", doc_id)
    text, at = judgment.get("trial_text"), judgment.get("trial_at")
    if not match or not isinstance(text, str) or not at:
        return None
    stock_no = match[1]
    comments = [line.strip() for line in text.splitlines() if line.strip()]
    if not comments or (stock_no in latest and parse_datetime(at) <= latest[stock_no]):
        return None
    return stock_no, at, comments


def export_trials(board_dir: Path, out_dir: Path, trials_path: Path) -> list[dict[str, Any]]:
    """Write unprocessed human probe requests and their comment files."""
    latest = latest_trials(read_jsonl(trials_path))
    items = read_documents(board_dir / "items")
    requests = []
    for doc_id, judgment in read_documents(board_dir / "judgments").items():
        if items.get(doc_id, {}).get("hidden_at"):
            continue
        request = pending_trial(doc_id, judgment, latest)
        if request is None:
            continue
        stock_no, at, comments = request
        path = out_dir / f"{stock_no}.txt"
        write_text(path, "\n".join(comments) + "\n")
        requests.append({
            "stock_no": stock_no, "request_at": at, "count": len(comments),
            "comments_file": str(path),
        })
    write_json(out_dir / "trials.json", requests)
    return requests


def record_trials(
    stock_no: str, request_at: str, log_dir: Path, trials_path: Path,
    *, now: datetime | None = None,
) -> int:
    """Record one local trial result per stock number, request and comment."""
    if not re.fullmatch(STOCK_NO, stock_no):
        raise ValueError(f"stock_no が不正です: {stock_no}")
    request_time = parse_datetime(request_at)
    pattern = f"**/comment-log/{SET_CODE}/dt=*/*.json"
    paths = sorted(log_dir.glob(pattern))
    if not paths:
        raise ValueError(f"コメントの記録がありません: {log_dir}")
    existing = read_jsonl(trials_path)
    seen = {(row["stock_no"], trial_timestamp(row), row["text"]) for row in existing}
    timestamp = iso_utc(now)
    chosen: dict[str, dict[str, Any]] = {}
    for path in paths:
        record = json_object(path)
        text = record["text"]
        if (stock_no, request_time, text) in seen:
            continue
        final, reply = record.get("final") or {}, record.get("reply") or {}
        judged = record["times"]["judged_at"]
        if text in chosen and parse_datetime(judged) <= parse_datetime(chosen[text]["judged_at"]):
            continue
        chosen[text] = {
            "stock_no": stock_no, "request_at": request_at, "text": text,
            "kind": final.get("kind"), "answer": final.get("answer"), "reply": reply.get("text"),
            "judged_at": judged, "recorded_at": timestamp,
        }
    if chosen:
        write_jsonl(trials_path, existing + list(chosen.values()))
    return len(chosen)


def probe_matches(case: dict[str, Any], kind: str | None, answer: str | None) -> bool:
    """Use probe_metrics' alternate labels and relevance question equivalence."""
    expected_kind, expected_answer = case["expected_kind"], case.get("expected_answer")
    accept_answers = case.get("accept_answers", [])
    if kind in case.get("accept_kinds", []):
        restricted_yesno = kind == "q_yesno" and expected_kind != kind and accept_answers
        if not restricted_yesno or answer in accept_answers:
            return True
    if kind != expected_kind:
        return False
    if kind != "q_yesno" or answer == expected_answer or answer in accept_answers:
        return True
    return expected_answer == "irrelevant" and answer == "no" and any(
        word in case["text"] for word in ("関係", "重要", "大事")
    )


def probe_summaries(
    results_path: Path, pattern: str, problems: list[str], notes_path: Path | None,
    out_dir: Path,
) -> list[dict[str, Any]]:
    """Join expected cases and results, then save one summary per problem."""
    results = json_object(results_path)
    if pattern not in results["rows"]:
        raise ValueError(f"results.json にパターンがありません: {pattern}")
    rows = {row["case_id"]: row["record"] for row in results["rows"][pattern]}
    notes = json_object(notes_path) if notes_path else {}
    for case_id, note in notes.items():
        if (not isinstance(note, dict)
                or note.get("cause") not in RESOLVED_CAUSES | {"open"}
                or not isinstance(note.get("action"), str)):
            raise ValueError(f"notes.json の cause または action が不正です: {case_id}")
    at = (results.get("meta") or {}).get("run_at") or iso_utc()
    summaries = []
    for stock_no in dict.fromkeys(problems):
        if not re.fullmatch(STOCK_NO, stock_no):
            raise ValueError(f"stock_no が不正です: {stock_no}")
        cases, problem_notes, unresolved = [], {}, []
        for case in results["cases"]:
            if case["no"] != stock_no:
                continue
            case_id = case["id"]
            record = rows.get(case_id, {})
            final = record.get("final") or {}
            kind, answer = final.get("kind"), final.get("answer")
            match = case_id in rows and probe_matches(case, kind, answer)
            cases.append({
                "id": case_id, "text": case["text"], "expected_kind": case["expected_kind"],
                "expected_answer": case.get("expected_answer"), "got_kind": kind,
                "got_answer": answer, "reply": (record.get("reply") or {}).get("text"),
                "match": match,
            })
            if case_id in notes:
                problem_notes[case_id] = notes[case_id]
            if not match and notes.get(case_id, {}).get("cause") not in RESOLVED_CAUSES:
                unresolved.append(case_id)
        if not cases:
            raise ValueError(f"results.json にケースがありません: {stock_no}")
        summaries.append({
            "stock_no": stock_no, "at": at, "pattern": pattern, "total": len(cases),
            "matched": sum(case["match"] for case in cases), "cases": cases,
            "notes": problem_notes, "unresolved": unresolved,
        })
    for summary in summaries:
        write_json(out_dir / f"{summary['stock_no']}.json", summary)
    return summaries


def register_asset(
    stock_no: str, asset_id: str, video_path: Path, assets_path: Path, video_work: Path,
    *, now: datetime | None = None,
) -> dict[str, Any]:
    """Record the attachment of a specific video digest."""
    if not re.fullmatch(STOCK_NO, stock_no):
        raise ValueError(f"stock_no が不正です: {stock_no}")
    if not re.fullmatch(r"[0-9a-fA-F]{32}", asset_id):
        raise ValueError("asset_id は 32 桁の 16 進数で指定してください")
    assets = json_object(assets_path, {})
    row = {
        "asset_id": asset_id.lower(), "sha256": file_sha256(video_path),
        "size": video_path.stat().st_size,
        "video_path": Path(os.path.relpath(video_path.resolve(), video_work.resolve())).as_posix(),
        "uploaded_at": iso_utc(now), "removed_at": None,
    }
    assets[stock_no] = row
    write_json(assets_path, assets)
    return row


def approved_text(approvals: list[dict[str, Any]]) -> str:
    """Create the publish.py approved list of content keys."""
    keys = [row["content_key"] for row in approvals if row["placed_at"] is None]
    return "\n".join(["# カメロック補充ボードの配置待ち", *keys]) + "\n"


def mark_placed(stock_numbers: list[str], approvals_path: Path, *, now: datetime | None = None) -> None:
    """Record placement once, after checking that all stock numbers were approved."""
    rows = read_jsonl(approvals_path)
    requested = set(stock_numbers)
    missing = requested - {row["stock_no"] for row in rows}
    if missing:
        raise ValueError(f"承認記録にありません: {', '.join(sorted(missing))}")
    timestamp = iso_utc(now)
    changed = False
    for row in rows:
        if row["stock_no"] in requested and row["placed_at"] is None:
            row["placed_at"] = timestamp
            changed = True
    if changed:
        write_jsonl(approvals_path, rows)


def prune_board(
    board_dir: Path, out_dir: Path, approvals_path: Path, assets_path: Path,
    *, now: datetime | None = None,
) -> dict[str, Any]:
    """Plan hiding placed reviews and mark their attachments for cleanup."""
    placed = {row["stock_no"] for row in read_jsonl(approvals_path) if row["placed_at"]}
    items = read_documents(board_dir / "items")
    assets = json_object(assets_path, {})
    hide = []
    timestamp = iso_utc(now)
    changed = False
    for stock_no in sorted(placed):
        doc_id = f"v-{stock_no}"
        item = items.get(doc_id, {})
        if item and item.get("lane") != "review":
            continue
        if item and not item.get("hidden_at"):
            hide.append({"collection": "items", "doc_id": doc_id})
        asset = assets.get(stock_no)
        if asset and not asset.get("removed_at"):
            asset["removed_at"] = timestamp
            changed = True
    if changed:
        write_json(assets_path, assets)
    plan = {"hide": hide}
    write_json(out_dir / "prune.json", plan)
    return plan


def cleanup_board(
    board_dir: Path, asset_list_path: Path, out_dir: Path, assets_path: Path,
    *, now: datetime | None = None,
) -> dict[str, Any]:
    """Plan deletion of hidden documents and unused attachments from the board dump."""
    items = read_documents(board_dir / "items")
    judgments = read_documents(board_dir / "judgments")
    assets = json_object(assets_path, {})
    listed = set(ASSET_ID_PATTERN.findall(asset_list_path.read_text(encoding="utf-8").lower()))

    hidden = {doc_id for doc_id, item in items.items() if item.get("hidden_at")}
    delete_docs = []
    for doc_id in sorted(hidden | (judgments.keys() - items.keys())):
        if doc_id in hidden:
            delete_docs.append({"collection": "items", "doc_id": doc_id})
        if doc_id in judgments:
            delete_docs.append({"collection": "judgments", "doc_id": doc_id})

    used = set()
    for doc_id in items.keys() - hidden:
        item = items[doc_id]
        asset_id, url = item.get("asset_id"), item.get("video_url")
        if isinstance(asset_id, str):
            used.add(asset_id.lower())
        if isinstance(url, str):
            used.update(ASSET_ID_PATTERN.findall(url.lower()))
    used.update(
        asset["asset_id"].lower() for asset in assets.values()
        if not asset.get("removed_at") and isinstance(asset.get("asset_id"), str)
    )
    plan = {
        "generated_at": iso_utc(now), "delete_docs": delete_docs,
        "delete_assets": sorted(listed - used), "kept_assets": sorted(listed & used),
    }
    write_json(out_dir / "cleanup.json", plan)
    return plan


def query_count(path: Path) -> int:
    """Read the unused_built column in mysql's TSV output."""
    with path.open(encoding="utf-8-sig", newline="") as stream:
        reader = csv.DictReader(stream, delimiter="\t")
        if not reader.fieldnames or "unused_built" not in reader.fieldnames:
            raise ValueError(f"TSV に unused_built 列がありません: {path}")
        return sum(count_value(row["unused_built"]) for row in reader)


def count_value(value: Any) -> int:
    """Read a count from MySQL, including an empty aggregate."""
    if value is None or value in ("", "NULL"):
        return 0
    return int(value)


def data_api_count(path: Path) -> int:
    """Read the unused_built column in a Data API dump."""
    data = json_object(path)
    records = data.get("records")
    if not isinstance(records, list):
        raise ValueError(f"Data API JSON に records がありません: {path}")
    metadata = data.get("columnMetadata") or []
    names = [col.get("label") or col.get("name") or default
             for col, default in zip(metadata, INVENTORY_COLUMNS)] if metadata else list(INVENTORY_COLUMNS)
    if "unused_built" not in names:
        raise ValueError(f"Data API JSON に unused_built 列がありません: {path}")
    index = names.index("unused_built")
    values = []
    for record in records:
        cell = record[index]
        if isinstance(cell, dict):
            cell = next((cell[key] for key in ("longValue", "stringValue", "doubleValue")
                         if key in cell), None)
        values.append(count_value(cell))
    return sum(values)


def inventory_result(count: int, *, now: datetime | None = None) -> dict[str, Any]:
    """Calculate the last date covered by the unused videos on the JST schedule."""
    now = now or datetime.now(UTC)
    local = (now if now.tzinfo else now.replace(tzinfo=JST)).astimezone(JST)
    count = max(0, count)
    if count:
        day = local.date()
        if local.time() >= time(20):
            day += timedelta(days=1)
        while day.weekday() not in POSTING_DAYS:
            day += timedelta(days=1)
        weeks, remaining = divmod(count - 1, len(POSTING_DAYS))
        day += timedelta(weeks=weeks)
        while remaining:
            day += timedelta(days=1)
            if day.weekday() in POSTING_DAYS:
                remaining -= 1
        until, label = day.isoformat(), f"{day.month}月{day.day}日({WEEKDAYS[day.weekday()]})"
        days = (day - local.date()).days + 1
    else:
        until, label, days = None, None, 0
    return {
        "unused_built": count, "posts": count, "until": until, "until_label": label,
        "days": days, "at": iso_utc(local),
    }


def report_data(
    trigger: str, lines: list[str], next_text: str | None, inventory_path: Path | None,
    *, now: datetime | None = None,
) -> dict[str, Any]:
    """Build the reports/latest document."""
    inventory = None
    if inventory_path is not None:
        data = json_object(inventory_path)
        inventory = {key: data.get(key) for key in INVENTORY_FIELDS}
    return {"at": iso_utc(now), "trigger": trigger, "lines": lines, "next": next_text, "inventory": inventory}


def make_parser() -> argparse.ArgumentParser:
    """Define the board commands and the common path overrides."""
    parser = argparse.ArgumentParser(description=__doc__)
    paths = argparse.ArgumentParser(add_help=False)
    paths.add_argument("--candidate-root", type=Path, help="候補のルート")
    paths.add_argument("--set-dir", type=Path, default=SET_DIR, help="stock_items.py を探すセット")
    paths.add_argument("--video-work", type=Path, default=VIDEO_WORK, help="動画の work")
    paths.add_argument("--approvals", type=Path, help="承認の記録")
    paths.add_argument("--assets", type=Path, help="添付の記録")
    paths.add_argument("--probe-dir", type=Path, help="プローブ要約の置き場")
    paths.add_argument("--trials", type=Path, help="人間プローブの記録")
    sub = parser.add_subparsers(dest="command", required=True)

    export = sub.add_parser("export", parents=[paths], help="items と差分計画を作る")
    export.add_argument("--board", type=Path)
    export.add_argument("--out", type=Path, required=True)

    apply = sub.add_parser("apply", parents=[paths], help="判定を候補と承認の記録に写す")
    apply.add_argument("--board", type=Path, required=True)
    apply.add_argument("--out", type=Path, required=True)
    apply.add_argument("--dry-run", action="store_true")

    probe = sub.add_parser("probe-summary", parents=[paths], help="機械プローブの要約を作る")
    probe.add_argument("--results", type=Path, required=True)
    probe.add_argument("--pattern", required=True)
    probe.add_argument("--problems", nargs="+", required=True)
    probe.add_argument("--notes", type=Path)
    probe.add_argument("--out-dir", type=Path)

    trials = sub.add_parser("trials", parents=[paths], help="人間プローブの依頼を取り出す")
    trials.add_argument("--board", type=Path, required=True)
    trials.add_argument("--out", type=Path, required=True)

    record = sub.add_parser("trials-record", parents=[paths], help="人間プローブの結果を記録する")
    record.add_argument("stock_no")
    record.add_argument("--request-at", required=True)
    record.add_argument("--log-dir", type=Path, required=True)

    asset = sub.add_parser("register-asset", parents=[paths], help="動画の添付を登録する")
    asset.add_argument("stock_no")
    asset.add_argument("asset_id")
    asset.add_argument("--video", type=Path, required=True)

    approved = sub.add_parser("approved-txt", parents=[paths], help="配置待ちの content_key を出す")
    approved.add_argument("--out", type=Path, required=True)

    placed = sub.add_parser("mark-placed", parents=[paths], help="配置済みとして記録する")
    placed.add_argument("stock_no", nargs="+")
    placed.add_argument("--now")

    prune = sub.add_parser("prune", parents=[paths], help="配置済みの仕上がりの非表示計画を作る")
    prune.add_argument("--board", type=Path, required=True)
    prune.add_argument("--out", type=Path, required=True)
    prune.add_argument("--now")

    cleanup = sub.add_parser("cleanup", parents=[paths], help="非表示のデータと未使用の添付の削除計画を作る")
    cleanup.add_argument("--board", type=Path, required=True)
    cleanup.add_argument("--asset-list", type=Path, required=True)
    cleanup.add_argument("--out", type=Path, required=True)
    cleanup.add_argument("--now")

    inventory = sub.add_parser("inventory", parents=[paths], help="在庫の終了日を計算する")
    source = inventory.add_mutually_exclusive_group(required=True)
    source.add_argument("--unused-built", type=int)
    source.add_argument("--query-tsv", type=Path)
    source.add_argument("--data-api-json", type=Path)
    inventory.add_argument("--now")
    inventory.add_argument("--out", type=Path)

    report = sub.add_parser("report", parents=[paths], help="見回り結果を作る")
    report.add_argument("--trigger", choices=("schedule", "relay"), required=True)
    report.add_argument("--line", action="append", nargs="+", required=True)
    report.add_argument("--next")
    report.add_argument("--inventory", type=Path)
    report.add_argument("--now")
    report.add_argument("--out", type=Path, required=True)
    return parser


def main(argv: list[str] | None = None) -> int:
    """Run one local bridge command."""
    args = make_parser().parse_args(argv)
    board = args.set_dir / "board"
    candidate_root = args.candidate_root or args.set_dir / "candidates"
    approvals = args.approvals or board / "approvals.jsonl"
    assets = args.assets or board / "assets.json"
    probe_dir = args.probe_dir or board / "probe"
    trials_path = args.trials or board / "trials.jsonl"
    try:
        stamp = getattr(args, "now", None)
        now = parse_datetime(stamp) if stamp else None
        if args.command == "export":
            plan, errors = export_board(
                args.out, board_dir=args.board, candidate_root=candidate_root, set_dir=args.set_dir,
                video_work=args.video_work, approvals_path=approvals, assets_path=assets,
                probe_dir=probe_dir, trials_path=trials_path,
            )
            if errors:
                print("書き出しエラー", *errors, sep="\n  - ", file=sys.stderr)
                return 1
            print(f"掲載 {len(plan['set'])} 件・変更なし {len(plan['unchanged'])} 件・"
                  f"隠す {len(plan['hide'])} 件・片付け待ち {len(plan['hidden'])} 件・"
                  f"再掲 {len(plan['revived'])} 件・添付待ち {len(plan['needs_upload'])} 件")
        elif args.command == "apply":
            result, changes, appended = apply_board(
                args.board, args.out, candidate_root=candidate_root,
                approvals_path=approvals, dry_run=args.dry_run,
            )
            if args.dry_run:
                for path, old, new in changes:
                    label = display_path(path)
                    print("".join(difflib.unified_diff(
                        old.splitlines(keepends=True), new.splitlines(keepends=True),
                        fromfile=f"a/{label}", tofile=f"b/{label}",
                    )), end="")
                print(json.dumps({**result, "approvals": appended}, ensure_ascii=False, indent=2))
            else:
                print(f"適用 {len(result['applied'])} 件・作り直し {len(result['rework'])} 件・"
                      f"スキップ {len(result['skipped'])} 件・隠す {len(result['hide'])} 件")
        elif args.command == "probe-summary":
            rows = probe_summaries(
                args.results, args.pattern, args.problems, args.notes, args.out_dir or probe_dir,
            )
            print(f"プローブの要約 {len(rows)} 問")
        elif args.command == "trials":
            rows = export_trials(args.board, args.out, trials_path)
            print(f"人間プローブの依頼 {len(rows)} 問")
        elif args.command == "trials-record":
            count = record_trials(args.stock_no, args.request_at, args.log_dir, trials_path)
            print(f"人間プローブの記録 {count} 件")
        elif args.command == "register-asset":
            row = register_asset(args.stock_no, args.asset_id, args.video, assets, args.video_work)
            print(f"添付を登録 {args.stock_no} {row['asset_id']} ({row['size']} bytes)")
        elif args.command == "approved-txt":
            write_text(args.out, approved_text(read_jsonl(approvals)))
        elif args.command == "mark-placed":
            mark_placed(args.stock_no, approvals, now=now)
        elif args.command == "prune":
            plan = prune_board(args.board, args.out, approvals, assets, now=now)
            print(f"隠す {len(plan['hide'])} 件")
        elif args.command == "cleanup":
            plan = cleanup_board(args.board, args.asset_list, args.out, assets, now=now)
            print(f"消すドキュメント {len(plan['delete_docs'])} 件・"
                  f"消す添付 {len(plan['delete_assets'])} 本・残す添付 {len(plan['kept_assets'])} 本")
        elif args.command == "inventory":
            count = args.unused_built
            if args.query_tsv:
                count = query_count(args.query_tsv)
            elif args.data_api_json:
                count = data_api_count(args.data_api_json)
            result = inventory_result(count, now=now)
            if args.out:
                write_json(args.out, result)
            else:
                print(json.dumps(result, ensure_ascii=False, indent=2))
        elif args.command == "report":
            lines = [line for group in args.line for line in group]
            write_json(args.out, report_data(args.trigger, lines, args.next, args.inventory, now=now))
    except (OSError, ValueError, KeyError, IndexError, TypeError, ImportError, SyntaxError) as exc:
        print(f"エラー: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
