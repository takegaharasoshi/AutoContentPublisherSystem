#!/usr/bin/env python3
"""Convert quiz board JSON dumps to and from repository files.

The board itself stores documents remotely. This tool only reads and writes
JSON files supplied by the caller and repository files; it never connects to
the document database.

Examples:
    python bridge.py export --candidates ../candidates/2026-11-w3 --out /tmp/board
    python bridge.py apply --board /tmp/board --out /tmp/apply
    python bridge.py cleanup --board /tmp/board --asset-list /tmp/assets.txt --out /tmp/cleanup
    python bridge.py approved-txt --out work/approved.txt
"""

from __future__ import annotations

import argparse
import csv
import difflib
import hashlib
import json
import os
import re
import runpy
import sys
from datetime import date, datetime, time, timedelta, timezone
from pathlib import Path
from typing import Any, Iterable

try:
    from zoneinfo import ZoneInfo
except ImportError:  # pragma: no cover - Python 3.10 always provides zoneinfo
    ZoneInfo = None  # type: ignore[assignment,misc]


BOARD_DIR = Path(__file__).resolve().parent
REPO_ROOT = Path(__file__).resolve().parents[4]
DEFAULT_CANDIDATES = BOARD_DIR.parent / "candidates"
DEFAULT_VIDEO_BUILD = REPO_ROOT / "content/video-build/logic-training-1"
DEFAULT_MANIFEST = DEFAULT_VIDEO_BUILD / "work/build_manifest.json"
DEFAULT_APPROVALS = BOARD_DIR / "approvals.jsonl"
DEFAULT_ASSETS = BOARD_DIR / "assets.json"
UTC = timezone.utc
JST = ZoneInfo("Asia/Tokyo") if ZoneInfo else timezone(timedelta(hours=9))

STATE_TO_DECISION = {"ok": "OK", "ng": "NG", "hold": "保留"}
DECISION_TO_STATE = {value: key for key, value in STATE_TO_DECISION.items()}
VALID_CANDIDATE_STATES = {"unreviewed", "ok", "ng", "hold"}
STOCK_FIELDS = (
    "question", "hook", "hint", "answer", "explanation", "coach_comment",
    "tags", "illustration_scene",
)


def utc_now() -> datetime:
    """Return the current time in UTC."""
    return datetime.now(UTC)


def iso_utc(value: datetime | None = None) -> str:
    """Format a datetime as an ISO UTC timestamp ending in ``Z``."""
    value = value or utc_now()
    if value.tzinfo is None:
        value = value.replace(tzinfo=UTC)
    return value.astimezone(UTC).isoformat(timespec="milliseconds").replace("+00:00", "Z")


def parse_datetime(value: str | None) -> datetime:
    """Parse an ISO timestamp; timestamps without an offset are treated as JST."""
    if not value:
        return utc_now()
    parsed = datetime.fromisoformat(value.strip().replace("Z", "+00:00"))
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=JST)
    return parsed


def load_json(path: Path, default: Any = None) -> Any:
    """Read JSON from a file, returning ``default`` when it does not exist."""
    if not path.exists():
        return default
    with path.open("r", encoding="utf-8") as stream:
        return json.load(stream)


def write_json(path: Path, value: Any) -> None:
    """Write pretty-printed UTF-8 JSON and create parent directories."""
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def read_documents(directory: Path) -> dict[str, dict[str, Any]]:
    """Load one JSON object per document from a dump subdirectory."""
    result: dict[str, dict[str, Any]] = {}
    if not directory.is_dir():
        return result
    for path in sorted(directory.glob("*.json")):
        value = load_json(path)
        if not isinstance(value, dict):
            raise ValueError(f"ドキュメントは JSON object である必要があります: {path}")
        result[path.stem] = value
    return result


def read_approvals(path: Path) -> list[dict[str, Any]]:
    """Read JSONL approval records, ignoring blank lines."""
    if not path.exists():
        return []
    records: list[dict[str, Any]] = []
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if not line.strip():
            continue
        value = json.loads(line)
        if not isinstance(value, dict):
            raise ValueError(f"承認記録の {number} 行目は JSON object ではありません")
        records.append(value)
    return records


def write_approvals(path: Path, records: list[dict[str, Any]]) -> None:
    """Write approval records as one JSON object per line."""
    path.parent.mkdir(parents=True, exist_ok=True)
    body = "".join(json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n" for row in records)
    path.write_text(body, encoding="utf-8")


def parse_front_matter_text(text: str) -> tuple[dict[str, str], int, int]:
    """Parse candidate front matter and return metadata and delimiter offsets."""
    lines = text.splitlines(keepends=True)
    if not lines or lines[0].strip() != "---":
        raise ValueError("フロントマター(先頭の ---)がない")
    meta: dict[str, str] = {}
    for index, line in enumerate(lines[1:], 1):
        if line.strip() == "---":
            return meta, 0, index
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        key, sep, value = line.partition(":")
        if not sep:
            raise ValueError(f"key: value でない行: {line!r}")
        value = value.strip()
        if key.strip() == "name":
            if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
                value = value[1:-1]
            else:
                value = re.split(r"\s+#", value, maxsplit=1)[0].rstrip()
        elif not value.startswith("http"):
            value = value.split("#", 1)[0].strip()
        meta[key.strip()] = value
    raise ValueError("フロントマターの終わり(---)がない")


def read_candidate(path: Path) -> tuple[str, dict[str, str]]:
    """Read a candidate as text and parsed front matter."""
    text = path.read_bytes().decode("utf-8")
    meta, _start, _end = parse_front_matter_text(text)
    return text, meta


def latest_version_text(text: str) -> str:
    """Return the body of the candidate's numerically latest version section."""
    lines = text.splitlines()
    versions: list[tuple[int, int]] = []
    for index, line in enumerate(lines):
        match = re.match(r"^##\s+版\s*(\d+)", line.strip())
        if match:
            versions.append((int(match.group(1)), index))
    if not versions:
        raise ValueError("版 N の見出しがありません")
    _version, start = max(versions, key=lambda entry: entry[0])
    end = len(lines)
    for index in range(start + 1, len(lines)):
        if re.match(r"^##\s+", lines[index]):
            end = index
            break
    return "\n".join(lines[start:end])


def section_value(section: str, label: str) -> str:
    """Extract a one-line ``- label: value`` field from a version section."""
    prefix = f"- {label}:"
    for line in section.splitlines():
        stripped = line.strip()
        if stripped.startswith(prefix):
            return stripped[len(prefix):].strip()
    raise ValueError(f"最新版に「{label}」がありません")


MEMO_CANDIDATE = "見回りのメモ(候補)"
MEMO_VIDEO = "見回りのメモ(動画)"


def subsections(text: str) -> list[tuple[str, list[str]]]:
    """Split text into ``### heading`` blocks with their non-blank body lines."""
    blocks: list[tuple[str, list[str]]] = []
    current: list[str] | None = None
    for line in text.splitlines():
        stripped = line.strip()
        if re.match(r"^#{1,3}\s+", stripped):
            current = None
            if stripped.startswith("### "):
                current = []
                heading = stripped[4:].strip().replace("（", "(").replace("）", ")")
                blocks.append((heading, current))
            continue
        if current is not None and stripped:
            current.append(stripped)
    return blocks


def memo_text(lines: list[str]) -> str:
    """Join memo bullet lines into the board's multi-line note text."""
    return "\n".join(line[2:].strip() if line.startswith("- ") else line for line in lines).strip()


def candidate_memo(text: str) -> str:
    """Return the patrol's candidate-stage memo from the latest version, or ``""``."""
    blocks = [body for heading, body in subsections(latest_version_text(text)) if heading == MEMO_CANDIDATE]
    return memo_text([line for body in blocks for line in body])


def video_memo(text: str) -> str:
    """Return the last video-stage memo block in the candidate file, or ``""``."""
    blocks = [body for heading, body in subsections(text) if heading == MEMO_VIDEO]
    return memo_text(blocks[-1]) if blocks else ""


def ok_comment(text: str) -> str:
    """Return the reason written with the last candidate-stage OK in the latest version."""
    comment = ""
    for heading, body in subsections(latest_version_text(text)):
        if not heading.startswith("判定"):
            continue
        fields = {}
        for line in body:
            match = re.match(r"^-\s*([^:]+):\s*(.*)$", line)
            if match:
                fields[match.group(1).strip()] = match.group(2).strip()
        if fields.get("判定") == "OK" and fields.get("段階") == "候補":
            comment = fields.get("理由(任意)", "")
    return comment


def answer_core(answer: str) -> str:
    """Return the answer text before its first parenthetical explanation."""
    positions = [position for token in ("(", "（") if (position := answer.find(token)) >= 0]
    return answer[:min(positions)].strip() if positions else answer.strip()


def validate_name(name: Any, answer: str) -> str | None:
    """Return a validation message when a display name is invalid."""
    if not isinstance(name, str) or not name.strip():
        return "name が空です"
    clean = name.strip()
    if len(clean) >= 17:
        return "name は 16 字以内にしてください"
    if "#" in clean:
        return "name に # は使えません"
    core = answer_core(answer)
    if core and core in clean:
        return f"name に答えの核「{core}」が含まれています"
    return None


def repo_relative(path: Path) -> str:
    """Return a repository-relative POSIX path, or an absolute path outside it."""
    resolved = path.resolve()
    try:
        return resolved.relative_to(REPO_ROOT.resolve()).as_posix()
    except ValueError:
        return str(resolved)


def discover_candidates(
    directories: Iterable[Path], *, include_examples: bool = False,
) -> list[dict[str, Any]]:
    """Read candidate markdown files from batch directories."""
    files: dict[Path, None] = {}
    for directory in directories:
        if directory.is_dir():
            for path in sorted(directory.glob("*.md")):
                if path.name.upper() in {"README.MD", "INDEX.MD"} or path.name.startswith("_"):
                    continue
                files[path.resolve()] = None
    candidates: list[dict[str, Any]] = []
    for path in sorted(files):
        text, meta = read_candidate(path)
        candidates.append({"path": path, "text": text, "meta": meta})
    return candidates


def candidate_doc(cand: dict[str, Any]) -> tuple[str, dict[str, Any]]:
    """Build a board document for an unreviewed candidate."""
    meta = cand["meta"]
    path: Path = cand["path"]
    section = latest_version_text(cand["text"])
    question = section_value(section, "問題文")
    answer = section_value(section, "答え")
    figure = section_value(section, "必要な図の内容")
    cand_id = meta.get("id") or path.stem
    batch = meta.get("batch") or path.parent.name
    doc_id = f"c-{batch}-{cand_id}"
    doc: dict[str, Any] = {
        "lane": "candidate",
        "slot": meta.get("slot", ""),
        "ref": f"候補 {cand_id}",
        "name": meta.get("name", ""),
        "q": question,
        "a": answer,
        "fig": figure,
        "batch": batch,
        "cand_id": cand_id,
        "src": repo_relative(path),
        "order": 0,
    }
    note = candidate_memo(cand["text"])
    if note:
        doc["patrol_note"] = note
    return doc_id, doc


def candidate_pool(
    candidate_dirs: list[Path], candidate_root: Path, *, include_examples: bool,
) -> list[dict[str, Any]]:
    """Find unique candidate files in selected and all known batch directories."""
    directories = list(candidate_dirs)
    if candidate_root.is_dir():
        directories.extend(path for path in candidate_root.iterdir() if path.is_dir())
    unique = discover_candidates(directories, include_examples=include_examples)
    if not include_examples:
        unique = [item for item in unique if item["meta"].get("example", "").lower() != "true"]
    return unique


def load_stock(path: Path) -> list[dict[str, Any]]:
    """Load ``ITEMS`` from a stock_items.py file without importing its package."""
    namespace = runpy.run_path(str(path))
    items = namespace.get("ITEMS")
    if not isinstance(items, list):
        raise ValueError(f"ITEMS の list がありません: {path}")
    return [item for item in items if isinstance(item, dict)]


def file_sha256(path: Path) -> str:
    """Calculate a file's SHA-256 digest using bounded memory."""
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def read_asset_map(path: Path) -> dict[str, dict[str, Any]]:
    """Read the stock number keyed asset registry."""
    value = load_json(path, {})
    if not isinstance(value, dict):
        raise ValueError(f"添付記録は JSON object である必要があります: {path}")
    return {str(key): row for key, row in value.items() if isinstance(row, dict)}


def build_video_items(
    stock_paths: list[Path],
    candidates: list[dict[str, Any]],
    manifest_path: Path,
    video_build: Path,
    assets: dict[str, dict[str, Any]],
    approvals: list[dict[str, Any]],
) -> tuple[list[tuple[str, dict[str, Any]]], list[dict[str, Any]], list[str]]:
    """Build video review documents and upload requirements."""
    manifest = load_json(manifest_path, {})
    if not isinstance(manifest, dict):
        raise ValueError(f"build_manifest は JSON object である必要があります: {manifest_path}")
    approved_stock = {str(row.get("stock_no")) for row in approvals}
    drafts_by_stock: dict[str, list[dict[str, Any]]] = {}
    for cand in candidates:
        meta = cand["meta"]
        if meta.get("state") == "drafting" and meta.get("stock_no"):
            drafts_by_stock.setdefault(meta["stock_no"], []).append(cand)

    built: list[tuple[str, dict[str, Any]]] = []
    needs_upload: list[dict[str, Any]] = []
    errors: list[str] = []
    stock_rows: list[tuple[str, str, int, dict[str, Any], dict[str, Any]]] = []
    for stock_path in stock_paths:
        for item in load_stock(stock_path):
            stock_no = str(item.get("no", ""))
            question = item.get("question")
            matches = [
                (stock_id, record) for stock_id, record in manifest.items()
                if isinstance(record, dict) and record.get("question_text") == question
            ]
            if not stock_no or not isinstance(question, str) or not matches:
                continue
            cand_matches = drafts_by_stock.get(stock_no, [])
            if len(cand_matches) != 1:
                continue
            cand = cand_matches[0]
            try:
                name_error = validate_name(cand["meta"].get("name"), str(item.get("answer", "")))
            except Exception as exc:
                errors.append(f"{stock_no}: 呼び名を検査できません: {exc}")
                continue
            if name_error:
                errors.append(f"{cand['path']}: {name_error}")
                continue
            stock_id, record = matches[0]
            try:
                order_num = int(re.search(r"\d+", stock_no).group()) if re.search(r"\d+", stock_no) else 0
            except ValueError:
                order_num = 0
            stock_rows.append((str(record.get("slot_code", cand["meta"].get("slot", ""))), stock_no, order_num, item, {"candidate": cand, "stock_id": stock_id, "record": record}))

    stock_rows.sort(key=lambda row: (row[0], row[2], row[1]))
    for order, (slot_code, stock_no, _number, item, extra) in enumerate(stock_rows, 1):
        if stock_no in approved_stock:
            continue
        record = extra["record"]
        video_value = record.get("video")
        if not isinstance(video_value, str) or not video_value:
            errors.append(f"{stock_no}: build_manifest に video パスがありません")
            continue
        video_path = (video_build / video_value).resolve()
        if not video_path.is_file():
            errors.append(f"{stock_no}: 動画ファイルがありません: {video_path}")
            continue
        sha = file_sha256(video_path)
        size = video_path.stat().st_size
        asset = assets.get(stock_no)
        if not asset or asset.get("sha256") != sha:
            needs_upload.append({"stock_no": stock_no, "video_path": str(video_path), "sha256": sha, "size": size})
            continue
        asset_id = asset.get("asset_id")
        if not isinstance(asset_id, str) or not asset_id:
            errors.append(f"{stock_no}: assets.json に asset_id がありません")
            continue
        cand = extra["candidate"]
        board_item: dict[str, Any] = {
            "lane": "video",
            "slot": cand["meta"].get("slot", slot_code),
            "ref": stock_no,
            "stock_no": stock_no,
            "name": cand["meta"].get("name", ""),
            **{field: item.get(field) for field in STOCK_FIELDS},
            "stock_item_id": int(extra["stock_id"]) if str(extra["stock_id"]).isdigit() else extra["stock_id"],
            "content_key": record.get("content_key"),
            "video_path": video_value,
            "asset_id": asset_id,
            "video_url": f"/_blob/{asset_id}",
            "order": order,
            # Card-level talk lives on the card: the person's note from the candidate OK and the patrol's memo.
            "ok_comment": ok_comment(cand["text"]) or None,
            "patrol_note": video_memo(cand["text"]) or None,
        }
        board_item = {key: value for key, value in board_item.items() if value is not None}
        built.append((f"v-{stock_no}", board_item))
    return built, needs_upload, errors


def export_board(
    candidate_dirs: list[Path],
    out_dir: Path,
    *,
    stock_paths: list[Path] | None = None,
    manifest_path: Path = DEFAULT_MANIFEST,
    board_dir: Path | None = None,
    candidate_root: Path = DEFAULT_CANDIDATES,
    video_build: Path = DEFAULT_VIDEO_BUILD,
    approvals_path: Path = DEFAULT_APPROVALS,
    assets_path: Path = DEFAULT_ASSETS,
    include_examples: bool = False,
    now: datetime | None = None,
) -> tuple[dict[str, Any], list[str]]:
    """Export desired board documents and plans to hide, revive, or keep items."""
    selected_candidates = discover_candidates(candidate_dirs, include_examples=include_examples)
    if not include_examples:
        selected_candidates = [
            item for item in selected_candidates
            if item["meta"].get("example", "").lower() != "true"
        ]
    pool = candidate_pool(candidate_dirs, candidate_root, include_examples=include_examples)
    candidate_rows: list[tuple[str, dict[str, Any], dict[str, Any]]] = []
    errors: list[str] = []
    seen: set[str] = set()
    for cand in selected_candidates:
        meta = cand["meta"]
        if meta.get("state") != "unreviewed":
            continue
        try:
            doc_id, item = candidate_doc(cand)
        except (ValueError, OSError) as exc:
            errors.append(f"{cand['path']}: {exc}")
            continue
        if doc_id in seen:
            errors.append(f"doc_id が重複しています: {doc_id}")
            continue
        seen.add(doc_id)
        name_error = validate_name(item["name"], item["a"])
        if name_error:
            errors.append(f"{cand['path']}: {name_error}")
        candidate_rows.append((doc_id, item, cand))

    video_rows: list[tuple[str, dict[str, Any]]] = []
    needs_upload: list[dict[str, Any]] = []
    if stock_paths:
        video_rows, needs_upload, video_errors = build_video_items(
            stock_paths, pool, manifest_path, video_build, read_asset_map(assets_path),
            read_approvals(approvals_path),
        )
        errors.extend(video_errors)
    candidate_rows.sort(key=lambda row: (
        row[2]["meta"].get("batch", row[2]["path"].parent.name),
        0 if row[1].get("slot") == "morning" else 1,
        row[1].get("cand_id", ""),
    ))
    candidate_docs: list[tuple[str, dict[str, Any]]] = []
    for order, (doc_id, item, _cand) in enumerate(candidate_rows, 1):
        item["order"] = order
        candidate_docs.append((doc_id, item))
    video_rows.sort(key=lambda row: (row[1].get("slot", ""), int(re.search(r"\d+", row[1].get("stock_no", "")).group()) if re.search(r"\d+", row[1].get("stock_no", "")) else 0))
    for order, (_doc_id, item) in enumerate(video_rows, 1):
        item["order"] = order

    if errors:
        return {}, errors
    desired = dict(candidate_docs + video_rows)
    dump_items = read_documents(board_dir / "items") if board_dir else {}
    dump_judgments = read_documents(board_dir / "judgments") if board_dir else {}
    existing = sorted(doc_id for doc_id in desired if doc_id in dump_items)
    unchanged = sorted(doc_id for doc_id, item in desired.items() if dump_items.get(doc_id) == item)
    set_ids = sorted(desired)
    pending_ids = {
        doc_id for doc_id, judgment in dump_judgments.items()
        if judgment.get("decision") is not None
    }
    hidden = sorted(
        doc_id for doc_id, item in dump_items.items()
        if item.get("hidden_at")
    )
    hide = sorted(
        doc_id for doc_id in dump_items
        if doc_id not in desired and doc_id not in pending_ids and doc_id not in hidden
    )
    keep_pending = sorted(
        doc_id for doc_id in dump_items
        if doc_id not in desired and doc_id in pending_ids and doc_id not in hidden
    )
    revived = sorted(doc_id for doc_id in desired if doc_id in hidden)
    plan = {
        "generated_at": iso_utc(now),
        "set": set_ids,
        "existing": existing,
        "unchanged": unchanged,
        "hide": [{"collection": "items", "doc_id": doc_id} for doc_id in hide],
        "keep_pending": keep_pending,
        "hidden": hidden,
        "revived": revived,
        "needs_upload": needs_upload,
    }
    items_dir = out_dir / "items"
    for doc_id, item in desired.items():
        if doc_id not in unchanged:
            write_json(items_dir / f"{doc_id}.json", item)
    for doc_id in revived:
        if doc_id in dump_judgments:
            write_json(out_dir / "judgments" / f"{doc_id}.json", {"decision": None, "comment": ""})
    write_json(out_dir / "plan.json", plan)
    return plan, []


def candidate_path_for(
    doc_id: str,
    item: dict[str, Any],
    candidate_root: Path,
) -> Path | None:
    """Resolve a candidate source path using src first and doc_id as fallback."""
    source = item.get("src")
    choices: list[Path] = []
    if isinstance(source, str) and source:
        src_path = Path(source)
        if src_path.is_absolute():
            choices.append(src_path)
        else:
            parts = src_path.parts
            if "candidates" in parts:
                candidate_index = len(parts) - 1 - tuple(reversed(parts)).index("candidates")
                tail = parts[candidate_index + 1:]
                if tail:
                    choices.append(candidate_root.joinpath(*tail))
            choices.extend((candidate_root / src_path, REPO_ROOT / src_path))
    match = re.fullmatch(r"c-(.+)-([^/-]+)", doc_id)
    if match:
        choices.append(candidate_root / match.group(1) / f"{match.group(2)}.md")
    for path in choices:
        if path.is_file():
            return path
    return None


def candidate_path_by_stock(stock_no: str, candidate_root: Path) -> Path | None:
    """Find the unique candidate file associated with a stock number."""
    matches: list[Path] = []
    if candidate_root.is_dir():
        for path in candidate_root.glob("*/*.md"):
            if path.name.upper() in {"README.MD", "INDEX.MD"} or path.name.startswith("_"):
                continue
            try:
                _text, meta = read_candidate(path)
            except (ValueError, UnicodeDecodeError):
                continue
            if meta.get("stock_no") == stock_no:
                matches.append(path)
    return matches[0] if len(matches) == 1 else None


def _replace_markdown_field(line: str, label: str, value: str) -> str:
    """Replace a markdown list field's value while preserving its line ending."""
    ending = "\r\n" if line.endswith("\r\n") else "\n" if line.endswith("\n") else ""
    body = line[:-len(ending)] if ending else line
    prefix = f"- {label}:"
    if prefix not in body:
        return line
    before, _separator, _old = body.partition(prefix)
    return f"{before}{prefix} {value}{ending}"


def _set_state(text: str, state: str) -> str:
    """Replace only the front matter state value and preserve its comment."""
    lines = text.splitlines(keepends=True)
    if not lines or lines[0].strip() != "---":
        raise ValueError("フロントマターがありません")
    for index in range(1, len(lines)):
        if lines[index].strip() == "---":
            break
        if re.match(r"^\s*state\s*:", lines[index]):
            line = lines[index]
            ending = "\r\n" if line.endswith("\r\n") else "\n" if line.endswith("\n") else ""
            body = line[:-len(ending)] if ending else line
            before, _separator, value = body.partition(":")
            comment_at = value.find("#")
            if comment_at >= 0:
                comment = value[comment_at:]
                value_before_comment = value[:comment_at]
            else:
                comment = ""
                value_before_comment = value
            leading = value_before_comment[:len(value_before_comment) - len(value_before_comment.lstrip())] or " "
            trailing = value_before_comment[len(value_before_comment.rstrip()):]
            lines[index] = f"{before}:{leading}{state}{trailing}{comment}{ending}"
            return "".join(lines)
    raise ValueError("フロントマターに state がありません")


def _judgment_details(judgment: dict[str, Any]) -> tuple[str, str, str]:
    """Return display decision, JST date and source timestamp for a judgment."""
    at = str(judgment.get("at") or "")
    by = str(judgment.get("by") or "")
    local = parse_datetime(at).astimezone(JST)
    return local.strftime("%Y-%m-%d"), f"{local:%Y-%m-%d %H:%M}・{by}", at


def _judgment_block(decision: str, day: str, origin: str, comment: str) -> list[str]:
    """Build the five markdown rows used for a board judgment."""
    safe_comment = re.sub(r"\s*\n\s*", " ", comment).strip()
    return [
        f"- 判定: {decision}",
        f"- 日付: {day}",
        "- 段階: 候補",
        f"- 理由(任意): {safe_comment}",
        f"- 記録元: ボード({origin})",
    ]


def _append_markdown_block(lines: list[str], block: list[str]) -> list[str]:
    """Append a Markdown block after one blank line, preserving newline style."""
    ending = "\r\n" if any(line.endswith("\r\n") for line in lines) else "\n"
    if lines and lines[-1].strip():
        if not lines[-1].endswith(("\n", "\r")):
            lines[-1] += ending
        lines.append(ending)
    lines.extend(f"{line}{ending}" for line in block)
    return lines


def apply_candidate_judgment(
    text: str,
    state: str,
    judgment: dict[str, Any],
) -> tuple[str, bool, str]:
    """Apply a candidate decision and report whether the file changed."""
    display = STATE_TO_DECISION[state]
    day, origin, _at = _judgment_details(judgment)
    lines = text.splitlines(keepends=True)
    version_starts = [i for i, line in enumerate(lines) if re.match(r"^##\s+版\s*\d+", line.strip())]
    if not version_starts:
        raise ValueError("版 N の見出しがありません")
    latest_version = max(version_starts, key=lambda i: int(re.search(r"版\s*(\d+)", lines[i]).group(1)))
    version_end = len(lines)
    for i in range(latest_version + 1, len(lines)):
        if re.match(r"^##\s+", lines[i]):
            version_end = i
            break
    headings = [i for i in range(latest_version + 1, version_end) if re.match(r"^###\s+判定", lines[i])]
    comment = str(judgment.get("comment") or "")
    if headings:
        heading = headings[-1]
        decision_line = next((i for i in range(heading + 1, version_end) if lines[i].lstrip().startswith("- 判定:")), None)
        if decision_line is not None:
            current = lines[decision_line].split(":", 1)[1].strip()
            if current == display:
                return text, False, "already"
            if not current:
                replacements = {
                    "判定": display,
                    "日付": day,
                    "段階": "候補",
                    "理由(任意)": re.sub(r"\s*\n\s*", " ", comment).strip(),
                }
                for index in range(heading + 1, version_end):
                    stripped = lines[index].strip()
                    for label, value in replacements.items():
                        if stripped.startswith(f"- {label}:"):
                            lines[index] = _replace_markdown_field(lines[index], label, value)
                            if label == "理由(任意)":
                                ending = "\r\n" if lines[index].endswith("\r\n") else "\n" if lines[index].endswith("\n") else ""
                                lines.insert(index + 1, f"- 記録元: ボード({origin}){ending}")
                                version_end += 1
                            break
                updated = _set_state("".join(lines), state)
                return updated, updated != text, "applied"
    block = ["### 判定(ボードでの付け直し)", *_judgment_block(display, day, origin, comment)]
    updated_lines = _append_markdown_block(lines, block)
    updated = _set_state("".join(updated_lines), state)
    return updated, updated != text, "applied"


def apply_video_approval(
    text: str,
    judgment: dict[str, Any],
) -> tuple[str, bool]:
    """Mark a drafting candidate approved and append a video-review block."""
    lines = text.splitlines(keepends=True)
    meta, _start, _end = parse_front_matter_text(text)
    if meta.get("state") != "drafting":
        return text, False
    day, origin, _at = _judgment_details(judgment)
    comment = re.sub(r"\s*\n\s*", " ", str(judgment.get("comment") or "")).strip()
    block = [
        "### 判定(動画レビュー)",
        "- 判定: OK",
        f"- 日付: {day}",
        "- 段階: 完成稿",
        f"- 理由(任意): {comment}",
        f"- 記録元: ボード({origin})",
    ]
    lines = _append_markdown_block(lines, block)
    return _set_state("".join(lines), "approved"), True


def display_path(path: Path) -> str:
    """Format a path for result JSON and CLI output."""
    return repo_relative(path)


def apply_board(
    board_dir: Path,
    out_dir: Path,
    *,
    candidate_root: Path = DEFAULT_CANDIDATES,
    approvals_path: Path = DEFAULT_APPROVALS,
    dry_run: bool = False,
    now: datetime | None = None,
) -> tuple[dict[str, Any], list[tuple[Path, str, str]], list[dict[str, Any]], list[str]]:
    """Apply board judgments and plan hiding candidate items already copied to files."""
    items = read_documents(board_dir / "items")
    judgments = read_documents(board_dir / "judgments")
    approvals = read_approvals(approvals_path)
    approval_stock = {str(row.get("stock_no")) for row in approvals}
    staged: dict[Path, tuple[str, str]] = {}
    staged_approvals: list[dict[str, Any]] = []
    applied: list[dict[str, Any]] = []
    rework: list[dict[str, Any]] = []
    skipped: list[dict[str, str]] = []
    hide: list[dict[str, str]] = []
    errors: list[str] = []
    current_time = now or utc_now()

    for doc_id, item in sorted(items.items()):
        if item.get("hidden_at"):
            continue
        judgment = judgments.get(doc_id)
        if not judgment or judgment.get("decision") is None:
            continue
        lane = item.get("lane")
        decision = judgment.get("decision")
        if lane == "candidate":
            state = {"ok": "ok", "ng": "ng", "hold": "hold"}.get(str(decision))
            if not state:
                skipped.append({"doc_id": doc_id, "reason": f"候補の判定が不正: {decision}"})
                continue
            path = candidate_path_for(doc_id, item, candidate_root)
            if path is None:
                skipped.append({"doc_id": doc_id, "reason": "候補ファイルが見つかりません"})
                continue
            original, meta = read_candidate(path)
            current_state = meta.get("state", "")
            if current_state not in VALID_CANDIDATE_STATES:
                skipped.append({"doc_id": doc_id, "reason": f"保護: state={current_state}"})
                continue
            try:
                changed_text, changed, status = apply_candidate_judgment(original, state, judgment)
            except (ValueError, KeyError) as exc:
                errors.append(f"{path}: {exc}")
                continue
            if changed:
                staged[path] = (original, changed_text)
            applied.append({"doc_id": doc_id, "kind": "candidate", "file": display_path(path), "decision": decision})
            hide.append({"collection": "items", "doc_id": doc_id})
        elif lane == "video":
            stock_no = str(item.get("stock_no", ""))
            if decision == "ng":
                rework.append({"doc_id": doc_id, "stock_no": stock_no, "comment": judgment.get("comment", "")})
                continue
            if decision != "ok":
                skipped.append({"doc_id": doc_id, "reason": f"動画の判定が不正: {decision}"})
                continue
            if stock_no not in approval_stock:
                staged_approvals.append({
                    "stock_no": stock_no,
                    "stock_item_id": item.get("stock_item_id"),
                    "content_key": item.get("content_key"),
                    "question": item.get("question"),
                    "slot": item.get("slot"),
                    "decided_by": judgment.get("by"),
                    "decided_at": judgment.get("at"),
                    "comment": judgment.get("comment", ""),
                    "board_doc": doc_id,
                    "recorded_at": iso_utc(current_time),
                    "placed_at": None,
                })
                approval_stock.add(stock_no)
            path = candidate_path_by_stock(stock_no, candidate_root)
            file_label: str = display_path(approvals_path)
            if path is not None:
                original, _meta = read_candidate(path)
                changed_text, changed = apply_video_approval(original, judgment)
                if changed:
                    staged[path] = (original, changed_text)
                file_label = display_path(path)
            applied.append({"doc_id": doc_id, "kind": "video", "file": file_label, "decision": decision})
        else:
            skipped.append({"doc_id": doc_id, "reason": f"lane が不正: {lane}"})

    if errors:
        return {}, [], [], errors
    result = {"applied": applied, "rework": rework, "skipped": skipped, "hide": hide}
    changes = [(path, old, new) for path, (old, new) in staged.items() if old != new]
    if dry_run:
        return result, changes, staged_approvals, []
    for path, _old, new in changes:
        path.write_bytes(new.encode("utf-8"))
    if staged_approvals:
        write_approvals(approvals_path, approvals + staged_approvals)
    write_json(out_dir / "apply.json", result)
    return result, changes, staged_approvals, []


def approved_text(approvals: list[dict[str, Any]]) -> str:
    """Create the publish.py approved-file format from unplaced approvals."""
    lines: list[str] = []
    for row in approvals:
        if row.get("placed_at") is not None:
            continue
        stock_id = row.get("stock_item_id")
        if stock_id is None:
            continue
        lines.extend((f"# {row.get('stock_no', '')} {row.get('content_key', '')}", str(stock_id)))
    return "\n".join(lines) + ("\n" if lines else "")


def mark_placed(
    stock_numbers: list[str], approvals_path: Path, *, now: datetime | None = None,
) -> tuple[list[dict[str, Any]], list[str]]:
    """Set ``placed_at`` for requested stock numbers, rejecting missing records."""
    rows = read_approvals(approvals_path)
    known = {str(row.get("stock_no")) for row in rows}
    missing = sorted(set(stock_numbers) - known)
    if missing:
        return rows, missing
    timestamp = iso_utc(now)
    requested = set(stock_numbers)
    for row in rows:
        if str(row.get("stock_no")) in requested:
            row["placed_at"] = timestamp
    write_approvals(approvals_path, rows)
    return rows, []


def register_asset(
    stock_no: str,
    asset_id: str,
    video_path: Path,
    assets_path: Path,
    video_build: Path,
    *,
    now: datetime | None = None,
) -> dict[str, Any]:
    """Register a video attachment and its current file digest."""
    if not re.fullmatch(r"[0-9a-fA-F]{32}", asset_id):
        raise ValueError("asset_id は 32 桁の 16 進数で指定してください")
    path = video_path.resolve()
    if not path.is_file():
        raise ValueError(f"動画ファイルがありません: {path}")
    relative = Path(os.path.relpath(path, video_build.resolve())).as_posix()
    assets = read_asset_map(assets_path)
    row = {
        "asset_id": asset_id.lower(),
        "sha256": file_sha256(path),
        "size": path.stat().st_size,
        "video_path": relative,
        "uploaded_at": iso_utc(now),
        "removed_at": None,
    }
    assets[stock_no] = row
    write_json(assets_path, assets)
    return row


def prune_board(
    board_dir: Path,
    out_dir: Path,
    approvals_path: Path,
    assets_path: Path,
    *,
    now: datetime | None = None,
) -> dict[str, Any]:
    """Plan hiding placed video items and mark their assets removed."""
    placed = {
        str(row.get("stock_no")) for row in read_approvals(approvals_path)
        if row.get("placed_at") is not None
    }
    items = read_documents(board_dir / "items")
    assets = read_asset_map(assets_path)
    hide: list[dict[str, str]] = []
    affected: set[str] = set()
    for doc_id, item in items.items():
        stock_no = str(item.get("stock_no", ""))
        if item.get("lane") != "video" or stock_no not in placed:
            continue
        if not item.get("hidden_at"):
            hide.append({"collection": "items", "doc_id": doc_id})
        affected.add(stock_no)
    timestamp = iso_utc(now)
    changed = False
    for stock_no in affected:
        # Keep the first recorded removal time so repeated patrols do not rewrite assets.json.
        if stock_no in assets and assets[stock_no].get("removed_at") is None:
            assets[stock_no]["removed_at"] = timestamp
            changed = True
    if changed:
        write_json(assets_path, assets)
    plan = {"hide": sorted(hide, key=lambda row: row["doc_id"])}
    write_json(out_dir / "prune.json", plan)
    return plan


ASSET_ID_PATTERN = re.compile(r"(?<![0-9a-f])[0-9a-f]{32}(?![0-9a-f])")


def read_asset_list(path: Path) -> set[str]:
    """Read attachment IDs from an Artifact attachment-list text export."""
    text = path.read_text(encoding="utf-8")
    return {match.group(0) for match in ASSET_ID_PATTERN.finditer(text)}


def cleanup_board(
    board_dir: Path,
    asset_list_path: Path,
    out_dir: Path,
    assets_path: Path = DEFAULT_ASSETS,
    *,
    now: datetime | None = None,
) -> dict[str, Any]:
    """Plan deletion of hidden documents and unused Artifact attachments."""
    items = read_documents(board_dir / "items")
    judgments = read_documents(board_dir / "judgments")
    listed_assets = read_asset_list(asset_list_path)
    assets = read_asset_map(assets_path)

    hidden_ids = {doc_id for doc_id, item in items.items() if item.get("hidden_at")}
    delete_docs: list[dict[str, str]] = []
    for doc_id in sorted(hidden_ids | (set(judgments) - set(items))):
        if doc_id in hidden_ids:
            delete_docs.append({"collection": "items", "doc_id": doc_id})
        if doc_id in judgments and (doc_id in hidden_ids or doc_id not in items):
            delete_docs.append({"collection": "judgments", "doc_id": doc_id})

    used_assets: set[str] = set()
    for doc_id, item in items.items():
        if doc_id in hidden_ids:
            continue
        asset_id = item.get("asset_id")
        if isinstance(asset_id, str) and asset_id:
            used_assets.add(asset_id)
        video_url = item.get("video_url")
        if isinstance(video_url, str):
            used_assets.update(match.group(0) for match in ASSET_ID_PATTERN.finditer(video_url))
    used_assets.update(
        str(row["asset_id"])
        for row in assets.values()
        if row.get("removed_at") is None and isinstance(row.get("asset_id"), str) and row.get("asset_id")
    )

    kept_assets = sorted(listed_assets & used_assets)
    delete_assets = sorted(listed_assets - used_assets)
    plan = {
        "generated_at": iso_utc(now),
        "delete_docs": delete_docs,
        "delete_assets": delete_assets,
        "kept_assets": kept_assets,
    }
    write_json(out_dir / "cleanup.json", plan)
    return plan


def _int_value(value: Any) -> int:
    """Parse an inventory count from a database value."""
    if value is None or value == "":
        return 0
    return int(float(value))


def inventory_from_rows(rows: Iterable[dict[str, Any]]) -> dict[str, dict[str, int]]:
    """Sum morning and night unused-built and unbuilt values from DB rows."""
    result = {
        "morning": {"count": 0, "unbuilt": 0},
        "night": {"count": 0, "unbuilt": 0},
    }
    for row in rows:
        quiz_type = str(row.get("quiz_type", ""))
        difficulty = str(row.get("difficulty", ""))
        slot = "morning" if (quiz_type, difficulty) == ("L1", "light") else "night" if (quiz_type, difficulty) == ("L1", "deep") else None
        if slot is None:
            continue
        result[slot]["count"] += _int_value(row.get("unused_built"))
        result[slot]["unbuilt"] += _int_value(row.get("unbuilt"))
    return result


def parse_query_tsv(path: Path) -> list[dict[str, str]]:
    """Read a tab-separated mysql batch output file."""
    with path.open("r", encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream, delimiter="\t"))


def _data_api_value(cell: Any) -> Any:
    """Extract the scalar value from an RDS Data API field object."""
    if not isinstance(cell, dict):
        return cell
    for key in ("stringValue", "longValue", "doubleValue", "booleanValue", "blobValue"):
        if key in cell:
            return cell[key]
    return None


def parse_data_api(path: Path) -> list[dict[str, Any]]:
    """Read RDS Data API output with or without column metadata."""
    data = load_json(path)
    if not isinstance(data, dict) or not isinstance(data.get("records"), list):
        raise ValueError("Data API JSON に records がありません")
    default_columns = ["quiz_type", "difficulty", "unused_built", "unbuilt", "used", "total_uses"]
    metadata = data.get("columnMetadata")
    if isinstance(metadata, list):
        # 別名(AS unused_built 等)の列は name が空で label に入るため、label を先に見る
        columns = [
            str((col.get("label") or col.get("name") or (default_columns[i] if i < len(default_columns) else f"col{i}")))
            if isinstance(col, dict) else (default_columns[i] if i < len(default_columns) else f"col{i}")
            for i, col in enumerate(metadata)
        ]
    else:
        columns = default_columns
    result: list[dict[str, Any]] = []
    for record in data["records"]:
        if not isinstance(record, list):
            continue
        result.append({column: _data_api_value(record[index]) if index < len(record) else None for index, column in enumerate(columns)})
    return result


def inventory_result(
    counts: dict[str, dict[str, int]],
    *,
    now: datetime | None = None,
) -> dict[str, Any]:
    """Calculate days and the last scheduled inventory date for morning/night."""
    current = now or utc_now()
    if current.tzinfo is None:
        current = current.replace(tzinfo=JST)
    local = current.astimezone(JST)
    slots: dict[str, Any] = {}
    for slot, posting_time in (("morning", time(7, 30)), ("night", time(21, 0))):
        row = counts[slot]
        count = max(0, int(row.get("count", 0)))
        first_day = local.date() if local.time().replace(tzinfo=None) < posting_time else local.date() + timedelta(days=1)
        until = first_day + timedelta(days=count - 1) if count else None
        label = f"{count} 問・{until.month}/{until.day} の分まで" if until else "0 問・在庫切れ"
        result: dict[str, Any] = {"count": count, "days": count}
        if "unbuilt" in row:
            result["unbuilt"] = int(row.get("unbuilt", 0))
        result["until"] = until.isoformat() if until else None
        result["label"] = label
        slots[slot] = result
    return {"at": iso_utc(current), **slots}


def inventory_from_args(args: argparse.Namespace) -> dict[str, Any]:
    """Load inventory from the selected CLI input mode and calculate dates."""
    if args.query_tsv:
        counts = inventory_from_rows(parse_query_tsv(args.query_tsv))
    elif args.data_api_json:
        counts = inventory_from_rows(parse_data_api(args.data_api_json))
    else:
        counts = {
            "morning": {"count": args.morning},
            "night": {"count": args.night},
        }
    return inventory_result(counts, now=parse_datetime(args.now) if args.now else utc_now())


def report_data(
    trigger: str,
    lines: list[str],
    next_text: str | None,
    inventory_path: Path | None,
    *,
    now: datetime | None = None,
) -> dict[str, Any]:
    """Build a report document for the board's latest report endpoint."""
    inventory = None
    if inventory_path:
        loaded = load_json(inventory_path)
        if not isinstance(loaded, dict):
            raise ValueError(f"inventory JSON は object である必要があります: {inventory_path}")
        inventory = {key: loaded.get(key) for key in ("at", "morning", "night")}
    return {"at": iso_utc(now), "trigger": trigger, "lines": lines, "next": next_text, "inventory": inventory}


def _make_parser() -> argparse.ArgumentParser:
    """Create the command line parser."""
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)

    export = sub.add_parser("export", help="ダンプ用 items と差分計画を作成")
    export.add_argument("--candidates", nargs="+", required=True, type=Path, metavar="BATCH_DIR")
    export.add_argument("--stock", nargs="+", action="append", type=Path, metavar="STOCK_ITEMS_PY")
    export.add_argument("--manifest", type=Path, default=DEFAULT_MANIFEST)
    export.add_argument("--board", type=Path)
    export.add_argument("--out", required=True, type=Path)
    export.add_argument("--candidate-root", type=Path, default=DEFAULT_CANDIDATES)
    export.add_argument("--video-build", type=Path, default=DEFAULT_VIDEO_BUILD)
    export.add_argument("--approvals", type=Path, default=DEFAULT_APPROVALS)
    export.add_argument("--assets", type=Path, default=DEFAULT_ASSETS)
    export.add_argument("--include-examples", action="store_true")

    apply = sub.add_parser("apply", help="ボード判定を適用し、反映済み候補の非表示計画を作る")
    apply.add_argument("--board", required=True, type=Path)
    apply.add_argument("--out", required=True, type=Path)
    apply.add_argument("--candidate-root", type=Path, default=DEFAULT_CANDIDATES)
    apply.add_argument("--approvals", type=Path, default=DEFAULT_APPROVALS)
    apply.add_argument("--dry-run", action="store_true")

    approved = sub.add_parser("approved-txt", help="未配置承認の publish.py 用テキストを作成")
    approved.add_argument("--out", required=True, type=Path)
    approved.add_argument("--approvals", type=Path, default=DEFAULT_APPROVALS)

    placed = sub.add_parser("mark-placed", help="承認済み stock_no を配置済みにする")
    placed.add_argument("stock_no", nargs="+")
    placed.add_argument("--approvals", type=Path, default=DEFAULT_APPROVALS)
    placed.add_argument("--now")

    asset = sub.add_parser("register-asset", help="アップロード済み動画の添付情報を登録")
    asset.add_argument("stock_no")
    asset.add_argument("asset_id")
    asset.add_argument("--video", required=True, type=Path)
    asset.add_argument("--assets", type=Path, default=DEFAULT_ASSETS)
    asset.add_argument("--video-build", type=Path, default=DEFAULT_VIDEO_BUILD)
    asset.add_argument("--now")

    prune = sub.add_parser("prune", help="配置済み動画 items の非表示計画を作る")
    prune.add_argument("--board", required=True, type=Path)
    prune.add_argument("--out", required=True, type=Path)
    prune.add_argument("--approvals", type=Path, default=DEFAULT_APPROVALS)
    prune.add_argument("--assets", type=Path, default=DEFAULT_ASSETS)
    prune.add_argument("--now")

    cleanup = sub.add_parser("cleanup", help="非表示ドキュメントと未使用添付の削除計画を作る")
    cleanup.add_argument("--board", required=True, type=Path)
    cleanup.add_argument("--asset-list", required=True, type=Path)
    cleanup.add_argument("--out", required=True, type=Path)
    cleanup.add_argument("--assets", type=Path, default=DEFAULT_ASSETS)
    cleanup.add_argument("--now")

    inventory = sub.add_parser("inventory", help="朝夜の動画在庫日数を計算")
    source = inventory.add_mutually_exclusive_group(required=True)
    source.add_argument("--morning", type=int)
    source.add_argument("--query-tsv", type=Path)
    source.add_argument("--data-api-json", type=Path)
    inventory.add_argument("--night", type=int)
    inventory.add_argument("--now")
    inventory.add_argument("--out", type=Path)

    report = sub.add_parser("report", help="ボードの最新レポート JSON を作成")
    report.add_argument("--trigger", choices=("schedule", "relay"), required=True)
    report.add_argument("--line", action="append", nargs="+", required=True)
    report.add_argument("--next")
    report.add_argument("--inventory", type=Path)
    report.add_argument("--now")
    report.add_argument("--out", required=True, type=Path)
    return parser


def main(argv: list[str] | None = None) -> int:
    """Run a bridge subcommand and return its process exit code."""
    parser = _make_parser()
    args = parser.parse_args(argv)
    try:
        if args.command == "export":
            stock_paths = [path for group in (args.stock or []) for path in group]
            plan, errors = export_board(
                args.candidates, args.out, stock_paths=stock_paths, manifest_path=args.manifest,
                board_dir=args.board, candidate_root=args.candidate_root, video_build=args.video_build,
                approvals_path=args.approvals, assets_path=args.assets,
                include_examples=args.include_examples,
            )
            if errors:
                print("呼び名・候補エラー:")
                for error in errors:
                    print(f"  - {error}")
                return 1
            candidate_count = sum(1 for doc_id in plan["set"] if doc_id.startswith("c-"))
            video_count = len(plan["set"]) - candidate_count
            print(
                f"候補 {candidate_count} 件・動画 {video_count} 件・新規 {len(set(plan['set']) - set(plan['existing']))} 件・"
                f"変更 {len(set(plan['existing']) - set(plan['unchanged']))} 件・隠す {len(plan['hide'])} 件・"
                f"片付け待ち {len(plan['hidden'])} 件・"
                f"アップロード待ち {len(plan['needs_upload'])} 件"
            )
            return 0
        if args.command == "apply":
            result, changes, appended, errors = apply_board(
                args.board, args.out, candidate_root=args.candidate_root,
                approvals_path=args.approvals, dry_run=args.dry_run,
            )
            if errors:
                print("適用エラー:", *errors, sep="\n  - ", file=sys.stderr)
                return 1
            if args.dry_run:
                for path, old, new in changes:
                    print("".join(difflib.unified_diff(
                        old.splitlines(keepends=True), new.splitlines(keepends=True),
                        fromfile=f"a/{display_path(path)}", tofile=f"b/{display_path(path)}",
                    )), end="")
                for row in appended:
                    print("承認記録に追記予定: " + json.dumps(row, ensure_ascii=False, separators=(",", ":")))
            else:
                print("変更ファイル:")
                for path, _old, _new in changes:
                    print(f"  {display_path(path)}")
                if appended:
                    print(f"承認記録: {args.approvals} に {len(appended)} 件追記")
            print(
                f"適用 {len(result['applied'])} 件・作り直し {len(result['rework'])} 件・"
                f"スキップ {len(result['skipped'])} 件・隠す {len(result['hide'])} 件"
            )
            return 0
        if args.command == "approved-txt":
            body = approved_text(read_approvals(args.approvals))
            if not body:
                print("配置前の承認はありません")
                return 1
            args.out.parent.mkdir(parents=True, exist_ok=True)
            args.out.write_text(body, encoding="utf-8")
            print(f"承認 {sum(1 for line in body.splitlines() if line and not line.startswith('#'))} 件: {args.out}")
            return 0
        if args.command == "mark-placed":
            _rows, missing = mark_placed(args.stock_no, args.approvals, now=parse_datetime(args.now) if args.now else None)
            if missing:
                print(f"承認記録にありません: {', '.join(missing)}", file=sys.stderr)
                return 1
            print(f"配置済みとして記録: {', '.join(args.stock_no)}")
            return 0
        if args.command == "register-asset":
            row = register_asset(
                args.stock_no, args.asset_id, args.video, args.assets, args.video_build,
                now=parse_datetime(args.now) if args.now else None,
            )
            print(f"添付を登録: {args.stock_no} {row['asset_id']} ({row['size']} bytes)")
            return 0
        if args.command == "prune":
            plan = prune_board(
                args.board, args.out, args.approvals, args.assets,
                now=parse_datetime(args.now) if args.now else None,
            )
            print(f"隠す {len(plan['hide'])} 件")
            return 0
        if args.command == "cleanup":
            plan = cleanup_board(
                args.board, args.asset_list, args.out, args.assets,
                now=parse_datetime(args.now) if args.now else None,
            )
            print(
                f"消すドキュメント {len(plan['delete_docs'])} 件・消す添付 {len(plan['delete_assets'])} 本・"
                f"残す添付 {len(plan['kept_assets'])} 本"
            )
            return 0
        if args.command == "inventory":
            if args.morning is not None and args.night is None:
                parser.error("--morning と --night は両方指定してください")
            if args.morning is None and args.night is not None:
                parser.error("--morning と --night は両方指定してください")
            if (args.query_tsv or args.data_api_json) and args.night is not None:
                parser.error("--night は --morning と組み合わせて指定してください")
            result = inventory_from_args(args)
            body = json.dumps(result, ensure_ascii=False, indent=2) + "\n"
            if args.out:
                args.out.parent.mkdir(parents=True, exist_ok=True)
                args.out.write_text(body, encoding="utf-8")
            else:
                print(body, end="")
            return 0
        if args.command == "report":
            lines = [line for group in args.line for line in group]
            result = report_data(
                args.trigger, lines, args.next, args.inventory,
                now=parse_datetime(args.now) if args.now else None,
            )
            write_json(args.out, result)
            print(f"レポートを作成: {args.out}")
            return 0
    except (OSError, ValueError, json.JSONDecodeError, KeyError) as exc:
        print(f"エラー: {exc}", file=sys.stderr)
        return 1
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
