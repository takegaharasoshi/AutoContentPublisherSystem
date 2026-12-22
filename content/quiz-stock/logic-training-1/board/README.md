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
| `items` | 候補 `c-<batch>-<id>`(例 `c-2026-11-w3-m01`)/ 動画 `v-<stock_no>`(例 `v-A98`) | 見回り(`bridge.py export` の出力) | 候補: `lane=candidate`・`slot`・`ref`・`name`(呼び名)・`q`・`a`・`fig`・`batch`・`cand_id`・`src`・`order`。動画: `lane=video`・清書の全項目・`stock_no`・`stock_item_id`・`content_key`・`asset_id`・`video_url`・`order`。両方とも、カード 1 枚についての見回りの話を `patrol_note`(複数行の文字列。候補は最新の版の「見回りのメモ(候補)」、動画は最後の「見回りのメモ(動画)」の欄)に、動画は候補を OK にしたときの理由欄を `ok_comment` に持つ(空なら欄ごと載せない。改修 R-6)。済んだカードは見回りが `hidden_at`(ISO 8601 UTC)を入れて隠す(改修 R-5) |
| `judgments` | items と同じ | ページ(人間) | `decision`(候補 `ok`/`ng`/`hold`、動画 `ok`/`ng`〔作り直し〕、クリアで `null`)・`comment`・`at`・`by`・`comment_at` |
| `reports/latest` | `latest` | 見回り(`bridge.py report` の出力) | `at`・`trigger`(`schedule` / `relay`)・`lines`・`next`・`inventory`(朝・夜の在庫) |
| `signals/update_status` | `update_status` | ページ(人間の「更新完了」ボタン)/ Muse 側の監視プログラム | `done`(`true` = 判定を付け終えた・見回り待ち)・`at`(ISO 8601 UTC)。ページはボタンで `done: true` を書き、もう一度押すと `done: false` に戻す(誤操作の取り消し)。Muse 側の監視は 1 分おきにこれを読み、`done: true` のときだけ通知して `false` に戻す(判定 1 件ごとの通知をやめるため。2026-12-03)。`bridge.py` は読まない |

- **呼び名(`name`)** は答えを含まない 16 字以内の短い名前。候補ファイルのフロントマターに `name:` で持たせ、動画のカードも同じ候補の `name` を使う。`export` は空・17 字以上・`#` 入り・答えの核(答えの最初の括弧より前)を含むものをエラーにして何も書かない
- ボードに載るのは**判定待ちの候補**(`state: unreviewed`)と**レビュー待ちの動画**(候補が `drafting`・ビルド済み・承認の記録にまだない)だけ。判定を書き写した候補と配置まで終わった動画は、見回りが items に `hidden_at` を入れて隠す(ページは `hidden_at` のあるカードを出さず、件数にも数えない。タブの数字は「残り 未判定 / 全体」、その下の 2 行は開いているタブの朝・夜ごとの未判定・OK・NG・保留〔動画は未レビュー・OK・作り直し〕の件数で、どちらも見回りが取り込む前のカードだけを数える。2026-12-22)。**見回りはボードのデータも添付も消さない**(無人のセッションでは削除が自動の安全判定で断られる〔2026-11-30〕・添付の削除は人の確認が要る)。隠したカードのデータと使い終わった添付(作り直し前の旧版を含む)は、人がいるセッションの片付け(補充スキルの A11)で `cleanup` の計画どおりにまとめて消す
- **カードのメモと注文**(改修 R-6): カード 1 枚についての話は候補ファイルの `### 見回りのメモ(候補)`(最新の版の中・その版の `### 判定` の前)と `### 見回りのメモ(動画)`(ファイル末尾。清書・作り直しのたびに足す)に箇条書きで書き、`export` が `patrol_note` に写す。ページはカードの本文と判定ボタンの間に「見回りのメモ」、動画のカードの本文の上に「候補を OK にしたときの注文」を出す。メモや動画が変わったカードは `export` が書き直しの計画に出し、ページは入力中のコメントを残したまま本文だけ差し替える。書式の正は補充スキルの「カードのメモ」
- 添付の上限は 1 アーティファクトあたり 1 GiB・5,000 ファイル(2026-11-28 にページの使用量から確認)。動画 1 本は約 4.8MB なので、約 220 本まで載る
- 確認用(R-4-1 のスマホでの見た目の確認)の `c-check-*` / `v-check-*` の 5 件と添付 2 本は、2026-11-29 の最初の見回りと R-4-4 の片付けで消した。R-5-1 の `c-check-r5-hidden`(隠した確認用)と R-6-1 の `c-check-r6-memo` / `v-check-r6-memo`(メモと注文の表示の確認用。判定は付けない)は、次の見回りの `export` が隠し、次の片付けで消える

## 3. 橋渡しツール(bridge.py)

ボードの読み書きは Claude のセッションが ArtifactData ツールで行い、`bridge.py` はそのダンプ(`list` の `out_dir` = `<dir>/items/*.json`・`<dir>/judgments/*.json`)と書き込み用の JSON ファイルを相手にする。

| サブコマンド | すること |
|---|---|
| `export --candidates <batch dir>... [--stock <stock_items.py>...] [--board <dump>] --out <dir>` | 候補ファイル・完成稿 → ボードの items(`<out>/items/<doc_id>.json`)と差分の計画 `plan.json`(`set`・既にあるもの `existing`・同一で書かない `unchanged`・隠す `hide`・片付け待ち `hidden`・隠したカードが候補に戻った `revived`〔`<out>/judgments/<doc_id>.json` で判定を空に戻す〕・判定の書き写し待ち `keep_pending`・添付が必要な `needs_upload`) |
| `apply --board <dump> --out <dir> [--dry-run]` | ボードの判定 → 候補ファイル(判定欄・`state`・記録元の行)と承認の記録。書き写した候補はボードで隠す分を `apply.json` の `hide` に出す。隠したカードは読み飛ばす。`drafting` 以降の候補は書かない(保護)。作り直しは `rework` に出すだけ |
| `register-asset <stock_no> <asset_id> --video <path>` | ボードへ上げた動画の添付 id と sha256 を記録(作り直して sha256 が変わると `export` が `needs_upload` に戻す) |
| `approved-txt --out <path>` | 承認の記録のうち未配置の分を `publish.py --approved-file` の形式で書く |
| `mark-placed <stock_no>...` | 配置まで終わった承認に `placed_at` を入れる |
| `prune --board <dump> --out <dir>` | 配置済みの動画の items を隠す計画を `prune.json` の `hide` に出し、`assets.json` に `removed_at` を入れる |
| `cleanup --board <dump> --asset-list <file> --out <dir>` | 人がいるセッションの片付け用。隠したカードの items・judgments(と items のない judgments)を `delete_docs`、添付の一覧(Artifact の `list` の `scope: "assets"` を保存したテキスト)のうち使われていない添付を `delete_assets`、使われている添付を `kept_assets` として `cleanup.json` に出す。使われている = 隠していないカードの `asset_id` / `video_url`、または `assets.json` で `removed_at` のないもの |
| `inventory (--morning N --night M \| --query-tsv <file> \| --data-api-json <file>) [--now <ISO>]` | 在庫確認クエリの `unused_built`(朝 = L1/light・夜 = L1/deep)から何日分・何日の分までかを出す。投稿時刻(朝 7:30・夜 21:00)より前なら当日の分から数える |
| `report --trigger schedule\|relay --line <text>... [--next <text>] [--inventory <file>] --out <file>` | `reports/latest` に書く JSON を作る |

- 全サブコマンドが候補ルート・台帳・video-build の場所をオプションで差し替えられる(試すときはスクラッチへコピーして `--candidate-root` `--approvals` を渡す)
- ボードへの書き込み・削除は Claude のセッションが行う(`bridge.py` は計画を出すだけ)。削除(`cleanup` の計画)は人がいるセッションだけが行う。ArtifactData の書き込みは読んだときの `version` を `if_version` に付ける(人が判定を付け直した直後なら書き込みが失敗するので、読み直してやり直す)
