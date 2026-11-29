# カメロック補充ボード（umigame-soup-1）

本番のボード: **カメロック補充ボード** https://claude.ai/artifact/HfaqWFStDyiC89qS8x5DBh （非公開・`db`・`user`・`assets`。2026-11-30 に R-2-1 で公開。出し直すときは同じ URL へ publish する）。計画は `docs/plans/umigame-soup-1.html` の改修 R-2。見回り 1 回の手順は R-2-2 で補充スキル `umigame-stock-replenish` に書く。

確認用（R-2-1 のスマホでの見た目の確認）の `c-check-s01`・`c-check-m01`・`v-check-U01` と添付 `532658a39d57c90a880a22df83976f89` は、確認の後に消す。

スマホから候補と仕上がりをレビューする。原記録は[候補ファイル](../candidates/README.md)の `state` と `approvals.jsonl` に置く。

## 1. 置き方

| パス | 用途 |
|---|---|
| `index.html` | Artifact に載せる単一 HTML |
| `bridge.py` | ダンプとリポジトリをつなぐ Python 3.8 / 3.12 対応のツール |
| `make_preview.sh` | ボードに載せるプレビュー動画を作る（720 幅・CRF 28・約 2MB。Docker の ffmpeg）。元の動画は 19〜29MB で添付の上限 20 MiB を超えるため、ボードにはプレビューを上げ、配置は元の動画で行う |
| `approvals.jsonl` | 仕上がりの承認・配置台帳。最初の承認で生成 |
| `assets.json` | 動画の添付 ID・ファイルの SHA-256・登録時刻・削除計画時刻。最初の添付登録で生成 |
| `probe/<stock_no>.json` | 機械プローブの要約。Git で管理 |
| `trials.jsonl` | 人間プローブの依頼ごとの結果。最初の記録で生成 |
| `work/` | ダンプ・書き込み計画などの作業領域 |
| `tests/` | セット直下から `python3 -m pytest -q board/tests` |

## 2. ボードのデータ（Artifact の db）

| コレクション | ID | 中身 |
|---|---|---|
| `items` | `c-<batch>-<id>`（例 `c-2026-12-s01`） | `lane=candidate`、`puzzle_type`、`name`、`core`、`problem`、`correct`、`match_note`、`batch`、`cand_id`、`src`、`order` |
| `items` | `v-<stock_no>`（例 `v-U29`） | `lane=review`、`name`、`stock_no`、`content_key`、`puzzle_type`、レビュー用の素材一式、`asset_id`、`video_url`、`probe`、`trials`、`order` |
| `judgments` | 対応する item と同じ ID | ページが `decision`（候補 `ok` / `ng` / `hold`、仕上がり `ok` / `ng`、クリアは `null`）、`comment`、`at`、`by`、`comment_at` を書く。仕上がりの依頼を保存すると `trial_text` と `trial_at` が入る |
| `reports` | `latest` | `at`、`trigger`（`schedule` / `relay`）、`lines`、`next`、`inventory` |

候補は `unreviewed`、仕上がりは `drafting` で審査対象の動画があり承認台帳に載っていないもの。仕上がりは全 `batch-*/stock_items.py` を探索し、`content_key` を video-build の `work/manifest.json` に照合する。動画パスはその `work/` から解決する。添付登録後は `/_blob/<asset_id>` を動画に使う。

呼び名は 16 字以内で `#` と真相の語を含まない。照合は NFKC で正規化し、ひらがなとカタカナを同一視する。仕上がりの呼び名は `core_terms` と `core_words.words`、題名は `core_words.words` で検査する。検査エラーがある回の `export` は出力を書き込まず終了する。

機械プローブはケースごとの判定と、原因・対応を記した `notes` を保持する。未解決のケース ID を `unresolved` に置く。未実行のケースは取得結果が空の不一致として出る。人間プローブは依頼時刻の新しい結果から表示する。

## 3. 橋渡しツール（bridge.py）

ArtifactData の `list` で `items` と `judgments` を同じ `out_dir` にダンプする。橋渡しツールは `<dump>/items/<doc_id>.json` と `<dump>/judgments/<doc_id>.json` を読む。ArtifactData の更新・削除には読み取り時の `version` を `if_version` として渡す。競合があればボードを読み直して計画を作り直す。ページの判定保存でも SDK が版を返す場合は `if_version` を使う。

| サブコマンド | すること |
|---|---|
| `export [--board <dump>] --out <dir>` | `items/<doc_id>.json` と `plan.json` を作る。書き込みには `set` から `unchanged` を除いた ID だけを使う。 `existing` は既存文書、`delete` は不要な文書、`keep_pending` は判定・プローブ依頼や承認の処理待ち、`needs_upload` は添付待ち |
| `apply --board <dump> --out <dir> [--dry-run]` | 候補の判定を最新版に転記し、`state` を更新する。仕上がり OK は承認台帳と候補に記録し、「作り直し」は `apply.json` の `rework` に出す。 `delete` は転記済みの候補。 `--dry-run` は差分と計画を標準出力へ出す |
| `probe-summary --results <results.json> --pattern <id> --problems U29 [U30 ...] [--notes <notes.json>] [--out-dir <dir>]` | 動作確認に使ったケースと判定を突き合わせ、問題別の JSON を生成する。 `notes.json` はケース ID ごとの `{cause, action}`。 `label` / `wobble` / `fact_sheet` は対応済み、`open` とメモのない不一致は未解決 |
| `trials --board <dump> --out <dir>` | 未記録の依頼を `<stock_no>.txt`（1 行 1 コメント）と `trials.json` に書く。依頼が 0 件なら `[]` |
| `trials-record <stock_no> --request-at <ISO> --log-dir <dir>` | `local_trial.py` の `comment-log` を読み、同じ問題番号・依頼時刻・コメントにつき 1 件を記録する。 `--log-dir` はその依頼の出力先を渡す。複数モードを含む場合はコメントごとに判定時刻が最新の結果を使う |
| `register-asset <stock_no> <asset_id> --video <path>` | 添付の ID と動画の SHA-256 を登録する。`--video` には**元の動画**を渡す（作り直しの検知は元の動画の SHA-256 で行う）。上げるのは `needs_upload` の `preview_path`（`make_preview.sh <content_key>` で作る）。動画内容が変わると `needs_upload` に戻る |
| `approved-txt --out <path>` | 未配置の `content_key` を 1 行ずつ書く。先頭のコメント行も含めて `publish.py --approved` の入力に使える |
| `mark-placed <stock_no>...` | 配置が済んだ承認に `placed_at` を記録する |
| `prune --board <dump> --out <dir>` | 配置が済んだ `items`、`judgments` と添付 ID を `prune.json` に出す。添付台帳の `removed_at` は削除計画に載せた時刻 |
| `inventory (--unused-built N \| --query-tsv <file> \| --data-api-json <file>) [--now <ISO>] [--out <path>]` | 日・火・木・土の 20:00 JST で在庫の最終投稿日を計算する。 `posts` は残りの投稿回数、`days` は今日を含めた最終投稿日までの暦日数 |
| `report --trigger schedule\|relay --line <text>... [--next <text>] [--inventory <file>] --out <file>` | `reports/latest` に書く JSON を作る |

全コマンドで `--set-dir`（素材の探索元）、`--candidate-root`、`--video-work`、`--approvals`、`--assets`、`--probe-dir`、`--trials` を指定できる。候補と台帳は既定で `--set-dir` の `candidates/` と `board/` を使う。 `bridge.py` の入出力はローカルファイルで完結し、添付アップロード・文書の書き込み・削除は Artifact 側で行う。
