# 補充ボード(logic-training-1・改修 R-4)

脳みそコーチの在庫補充の判定を、スマホの Artifact ページ（**脳みそコーチ補充ボード** https://claude.ai/artifact/XA11FMxSzM3QBej5sdMfTF ）で付け、毎日の見回りのセッションがリポジトリへ書き写すための置き場。計画は `docs/plans/logic-training-1.html` の改修 R-4、方針の経緯は `docs/ideas/logic-training-replenish-artifact-workspace.md`。見回り 1 回の手順（どの順にコマンドを回すか）は補充スキル `quiz-stock-replenish` のセクション A（R-4-2 で整備）が正。本書はボードのデータの形と橋渡しツールの使い方だけを持つ。

**正はリポジトリ**（候補ファイルの `state`・承認の記録 `approvals.jsonl`）。ボードは見せる・判定を入れる窓口で、ボードのデータが消えても在庫は壊れない。

## 1. 置き方

```
board/
├── README.md        # 本書
├── index.html       # ボードのページのソース(Artifact へ公開する。同じ URL へ出し直す)
├── bridge.py        # 橋渡しツール(標準ライブラリのみ。ボードの DB には自分で接続しない)
├── approvals.jsonl  # 承認の記録(動画 OK = 配置の承認。初回の apply で作られる。手で編集しない)
├── assets.json      # 添付の記録(stock_no → ボードの添付 id・動画の sha256。初回の register-asset で作られる)
└── tests/           # python3 -m pytest -q(DB・ネットワーク不要)
```

## 2. ボードのデータ(Artifact の db)

| コレクション | doc_id | 書く人 | 中身 |
|---|---|---|---|
| `items` | 候補 `c-<batch>-<id>`(例 `c-2026-11-w3-m01`)/ 動画 `v-<stock_no>`(例 `v-A98`) | 見回り(`bridge.py export` の出力) | 候補: `lane=candidate`・`slot`・`ref`・`name`(呼び名)・`q`・`a`・`fig`・`batch`・`cand_id`・`src`・`order`。動画: `lane=video`・清書の全項目・`stock_no`・`stock_item_id`・`content_key`・`asset_id`・`video_url`・`order` |
| `judgments` | items と同じ | ページ(人間) | `decision`(候補 `ok`/`ng`/`hold`、動画 `ok`/`ng`〔作り直し〕、クリアで `null`)・`comment`・`at`・`by`・`comment_at` |
| `reports/latest` | `latest` | 見回り(`bridge.py report` の出力) | `at`・`trigger`(`schedule` / `relay`)・`lines`・`next`・`inventory`(朝・夜の在庫) |

- **呼び名(`name`)** は答えを含まない 16 字以内の短い名前。候補ファイルのフロントマターに `name:` で持たせ、動画のカードも同じ候補の `name` を使う。`export` は空・17 字以上・`#` 入り・答えの核(答えの最初の括弧より前)を含むものをエラーにして何も書かない
- ボードに載るのは**判定待ちの候補**(`state: unreviewed`)と**レビュー待ちの動画**(候補が `drafting`・ビルド済み・承認の記録にまだない)だけ。判定を書き写した候補はボードから消し、動画は配置まで終わったら添付ごと消す
- 添付の上限は 1 アーティファクトあたり 1 GiB・5,000 ファイル(2026-11-28 にページの使用量から確認)。動画 1 本は約 4.8MB なので、約 220 本まで載る
- 確認用(R-4-1 のスマホでの見た目の確認)に `c-check-*` / `v-check-*` の 5 件と添付 2 本を載せている。最初の見回り(R-4-4 の試運転。補充スキルのセクション A0 の 4)で消す

## 3. 橋渡しツール(bridge.py)

ボードの読み書きは Claude のセッションが ArtifactData ツールで行い、`bridge.py` はそのダンプ(`list` の `out_dir` = `<dir>/items/*.json`・`<dir>/judgments/*.json`)と書き込み用の JSON ファイルを相手にする。

| サブコマンド | すること |
|---|---|
| `export --candidates <batch dir>... [--stock <stock_items.py>...] [--board <dump>] --out <dir>` | 候補ファイル・完成稿 → ボードの items(`<out>/items/<doc_id>.json`)と差分の計画 `plan.json`(`set`・既にあるもの `existing`・同一で書かない `unchanged`・消す `delete`・判定の書き写し待ち `keep_pending`・添付が必要な `needs_upload`) |
| `apply --board <dump> --out <dir> [--dry-run]` | ボードの判定 → 候補ファイル(判定欄・`state`・記録元の行)と承認の記録。候補は書き写したらボードから消す分を `apply.json` の `delete` に出す。`drafting` 以降の候補は書かない(保護)。作り直しは `rework` に出すだけ |
| `register-asset <stock_no> <asset_id> --video <path>` | ボードへ上げた動画の添付 id と sha256 を記録(作り直して sha256 が変わると `export` が `needs_upload` に戻す) |
| `approved-txt --out <path>` | 承認の記録のうち未配置の分を `publish.py --approved-file` の形式で書く |
| `mark-placed <stock_no>...` | 配置まで終わった承認に `placed_at` を入れる |
| `prune --board <dump> --out <dir>` | 配置済みの動画の items・judgments と添付 id を `prune.json` に出す |
| `inventory (--morning N --night M \| --query-tsv <file> \| --data-api-json <file>) [--now <ISO>]` | 在庫確認クエリの `unused_built`(朝 = L1/light・夜 = L1/deep)から何日分・何日の分までかを出す。投稿時刻(朝 7:30・夜 21:00)より前なら当日の分から数える |
| `report --trigger schedule\|relay --line <text>... [--next <text>] [--inventory <file>] --out <file>` | `reports/latest` に書く JSON を作る |

- 全サブコマンドが候補ルート・台帳・video-build の場所をオプションで差し替えられる(試すときはスクラッチへコピーして `--candidate-root` `--approvals` を渡す)
- ボードからの削除・添付の削除は Claude のセッションが行う(`bridge.py` は計画を出すだけ)。ArtifactData の書き込みは読んだときの `version` を `if_version` に付ける(人が判定を付け直した直後なら書き込みが失敗するので、読み直してやり直す)
