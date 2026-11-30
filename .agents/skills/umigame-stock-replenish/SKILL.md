---
name: umigame-stock-replenish
description: umigame-soup-1（探偵カメロックのウミガメのスープ）の問題ストック(umigame_stock_items)を補充する運用スキル。改修 R-2 からは補充ボード(カメロック補充ボード・スマホの Artifact ページ)で人が候補の OK / NG / 保留と仕上がり(動画 + 素材 + プローブ結果)の OK / 作り直しを付け、試したいコメントを書く。見回りのセッションが判定の取り込み → OK の候補を素材にする → 機械プローブ(Claude が直せる範囲は直して回し直す)→ 背景・動画ビルド → 仕上がりをボードへ → 試したいコメントを流す → 仕上がり OK の投入・配置 → 候補の追加 → 在庫の数え → 結果をボードに書く、を 1 回の手順で進める(セクション A)。ボードが使えないときは手作業の週次補充(G1a〜G5。セクション B)で回す。週 4 問・在庫水位 8 問以上。「ウミガメの見回り」「ウミガメの週次補充」「umigame の在庫を足す」で使う。1 問だけの書き直しは umigame-problem-writer を直接使う。
---
> **Claude Code 専用(Codex は起動しない)**。Codex 直接セッションの対象スキルは idea / issue の 2 本(Phase 23-2。quiz-stock-replenish は 2026-11-30 に対象から外した・AGENTS.md「直接セッションのルール」)。

# ウミガメストック補充スキル（umigame-stock-replenish）

umigame-soup-1 の問題ストック（`umigame_stock_items`）を補充するための運用スキル（21-8a〔2026-10-12〕で新設、改修 R-2-2〔2026-11-30〕で見回り 1 回の手順と手作業の戻り道の 2 通りに組み直し）。作り方は logic-training-1 の補充（`quiz-stock-replenish`）に倣う。作問の中身（コア宣言の型別の様式・工程 4〜9 の検査）は `/umigame-problem-writer` が正で、本スキルは工程の順番・資材の置き場・人の判断の受け取り方・投入と配置を持つ。

正の所在: 素材 18 項目（#18 核心語 `core_words` を含む）の仕様 = `docs/app/sets/umigame-soup-1.html` セクション 4、補充のペース・作り方の規定・補充ボードと見回り・事前ビルド = `docs/production/umigame-soup-1.html`(生産の詳細設計。ボードと見回りは 7 章)、ボードのデータの形と橋渡しツール `bridge.py` の使い方 = `content/umigame-stock/umigame-soup-1/board/README.md`、候補ファイルの書式 = `content/umigame-stock/umigame-soup-1/candidates/README.md`、作問の手順 = `.claude/skills/umigame-problem-writer/SKILL.md`（候補段階はセクション 1.5、型別の分冊 story.md / misdirection.md）、素材ツール = `content/umigame-stock/umigame-soup-1/README.md`、動画ビルド = `content/video-build/umigame-soup-1/README.md`、計画と記録 = `docs/plans/umigame-soup-1.html` / `umigame-soup-1-log.html`。矛盾したら設計書・ツール > 本スキル。

**前提**: 投稿は夜 20:00 JST の**週 4 回（日・火・木・土）**で消費は**週 4 問**。**型は両型をおおむね同数**（在庫の中で story と misdirection が偏らないようにする）。**在庫水位の目安は未使用ビルド済み 8 問（2 週間分）以上**。

**ツールと核心語の置き場**: プローブ用ツール（`probe_run.py`・`local_trial.py` ほか）とそのテスト・実行環境・出力先は `content/umigame-stock/umigame-soup-1/`（実行はセットのディレクトリの `.venv` から、出力の既定は `work/`〔git 管理外〕。手順はセットの `README.md`「ローカル試行・評価プローブの実行環境」「評価プローブ」）。核心語は素材 #18 `core_words`（`stock_items.py` → DB 列〔V017〕→ スナップショット v4 → 返信 Lambda）で、補充に `services/` の変更・deploy は要らない。

## 起動の形(2 通り。改修 R-2-2〔2026-11-30〕で組み直し)

| 形 | 使うとき | 人の判断の場所 | 手順 |
|---|---|---|---|
| **見回り**(ボード運用・本線) | 「ウミガメの見回りをして」と言われたとき(無人のスケジュールタスク・中継役からの振り分けは R-2-3 で用意する) | カメロック補充ボード https://claude.ai/artifact/HfaqWFStDyiC89qS8x5DBh (候補の OK / NG / 保留・仕上がりの OK / 作り直し・試したいコメント) | セクション A(1 回で溜まった分を進めて終わる。`/goal` は立てない) |
| **手作業の週次補充**(戻す道) | ボードが使えないとき・ユーザーが手作業を選んだとき | チャット(候補の一覧)・素材シート・プローブページ・動画のレビューシート | セクション B(G1a〜G5 の 6 ゴール) |

- **切り替え(R-2-4 の go)までは手作業の週次補充が本線**で、見回りは試運転として回す。試運転の間も在庫を切らさない(足りなくなりそうなら手作業で補う)
- **2 つの形を同時に回さない**: 見回りが動いている間に手作業の週次補充を始めるときは、先に見回りを止め、ボードの判定を一度 `bridge.py apply` で取り込んでから始める。手作業から見回りへ戻すときは、手作業で付けた判定がリポジトリに入っていれば、次の見回りの `export` がボードを合わせる(リポジトリが正)
- **どちらの形でも作問・機械検証・プローブ・ビルド・投入の規定は同じ**(「共通の規定」の節)。違うのは人の判断の受け取り方と、工程の区切り方だけ

## A. 見回り 1 回の手順(ボード運用。Claude Code 専用)

見回りは**その時点でリポジトリとボードに溜まっている分を、上から順に全部進めて終わる**。週の区切り・目標数はない。どこで止まっても、次の見回りがリポジトリの状態(候補ファイルの `state`・承認の記録 `board/approvals.jsonl`・添付の記録 `board/assets.json`・プローブの要約 `board/probe/`・人間プローブの記録 `board/trials.jsonl`・ビルドの `work/manifest.json`・在庫クエリ)を読み直して続きから進める(`STATUS.md` は作らない)。作業用のファイルは `$S=content/umigame-stock/umigame-soup-1/board/work`(gitignore 済み)に置き、コミットしない。以下 `U=content/umigame-stock/umigame-soup-1`、`B=$U/board`、`V=content/video-build/umigame-soup-1`。コマンドはリポジトリのルートから打つ(無人で回すときの許可の一覧と指示文は R-2-3 で `$B/patrol/` に置く)。

**A0. 入口**
1. `git pull --rebase origin main`。作業ツリーに他セッションの変更があっても触らない(`git add` はファイル指定)
2. 照合: `docs/plans/umigame-soup-1.html` の確認待ちリストでトリガーが「次の見回り」「次の補充」の行、`grep -n "umigame" docs/issues/index.html` で同じトリガーの課題を拾う(セクション B の照合と同じ扱い)
3. ボードを読む: ArtifactData の `list` で `items` と `judgments` を `out_dir=$S/board` へダンプし、`reports/latest` を `get` する(書き込み時の `if_version` に使う `version` を控える)
4. **確認用のデータ**(`c-check-s01`・`c-check-m01`・`v-check-U01` と添付 `532658a39d57c90a880a22df83976f89`。R-2-1 で載せたもの)は、ユーザーがスマホでの見た目の確認を OK と言った後の、人がいるセッションの片付け(A12)で消す。それまで見回りは確認用のカードの判定を取り込まない(リポジトリの候補ではないため、`apply` は該当の候補ファイルが無いものとして読み飛ばす。`skipped` に出たら結果の行には書かない)

**A1. 判定の取り込み**
1. `python3 $B/bridge.py apply --board $S/board --out $S/apply --dry-run` で書き写す内容を確かめてから、`--dry-run` を外して本実行する
2. 候補: OK / NG / 保留が候補ファイルの判定欄と `state` に入る。**NG・保留は候補ファイルに残る**(消さない・理由を推測で書かない)。書き写した候補は `apply.json` の `hide` に出るので、ボードの items に ArtifactData の `update` で `hidden_at`(今の時刻。ISO 8601 UTC)を入れて隠す(**見回りは消さない**。logic-training-1 の改修 R-5 と同じ)。judgments は触らない。隠したらボードを読み直す
3. 仕上がり: OK は承認の記録 `approvals.jsonl` に 1 行(誰が・いつ)入り、候補が `approved` になる。**作り直し**は `rework` に出るだけで、A6 で扱う
4. `drafting` 以降の候補への候補の判定の付け直しは `bridge.py` が書かない(`skipped` に出たら結果の行に書く)

**A2. OK の候補を素材にする**
1. `state: ok` の候補をすべて素材にする(在庫が十分でも止めない)。**OK の注文を読む**: 候補ファイルの最新の版で最後の「判定: OK / 段階: 候補」の「理由(任意)」を読み、空でなければ素材にするときの注文として従う。見送りの注文なら素材にせず `ok` のまま残し、見回りのメモ(候補)に「注文のとおり見送った」と書く。注文が作問基準と食い違う・読み取れないときは推測で直さず `ok` のまま残してメモに理由を書く
2. 素材のディレクトリは**素材にした日** `$U/<YYYY-MM-DD>/`(同じ日に 2 回なら同じディレクトリに足す)。資材一式(`stock_items.py`〔問題は空にする〕・`validate.py`・`review_sheet.py`・`generate.py`)は最新の素材のディレクトリからコピーし、固定の参照を直す。`content_key` の 3 桁連番は全ディレクトリ通しで重ねない
3. `/umigame-problem-writer` の工程 4〜9 で 1 問ずつ素材にし(自己検査 10 行は候補ファイルの**見回りのメモ(仕上がり)**に要点を書く)、候補を `state: drafting`・`stock_no` を記録する。`validate.py` 全パス → `review_sheet.py`(素材シート。インデックスも更新される)
4. **素材の 1 問ずつのチャットレビューはしない**(人は A5 の仕上がりのカードで素材の全項目・プローブ結果・動画をまとめて見る)。素材の一次スクリーニング(セクション B の G1b の ①〜④)は Claude が行い、気づきは見回りのメモ(仕上がり)に書く

**A3. 機械プローブ**(素材にした問題すべて)
1. 問題ごとにプローブ用のコメントと正解ラベルを作り(観点はセクション B の G2)、評価データ `$U/judge-trial/data/eval_problems.json` に足す。**コメントの人のレビューはしない**(人は A5 のカードでケースごとの判定と正解ラベルを見る)。バッチのプローブページ(`docs/app/sets/umigame-soup-1-probe-*.html`)は**作らない**(ボードのカードが置き換える)
2. `probe_run.py --problems <no...>` を回し、`bridge.py probe-summary --results <results.json> --pattern <id> --problems <no...> --notes <notes.json>` で `$B/probe/<stock_no>.json` を作る
3. **不一致を Claude が直してよい範囲**: ①正解ラベルの誤り(ラベルを直す)②判定の揺れ(再実行で確かめる)③確定事実シートの穴(事実を足す。`validate.py` を回し直す)。**問題文・真相・題名を変える直しは Claude がしない**(動画に響くため)。そのケースは `notes.json` で `open` にしてカードに出し、人の判断(作り直しのコメント)を待つ
4. **回し直しの上限は 1 問 2 回**(初回 + 直して 2 回まで)。2 回目でも残る不一致は `open` にしてカードに出す。上限に達した問題も A4 に進めてよい(人が仕上がりのカードで判断する)

**A4. 背景・動画ビルド**(セクション B の G4 と同じコマンド。`--batch` には素材のディレクトリ名 `<YYYY-MM-DD>` を渡す)
1. `export_prompts.py` → 背景生成(`scripts/gen_backgrounds.sh`。Codex の imagegen。**並行させない**)→ `intake.py` → `background_sheet.py`(Claude が全数を見る: 文字の混入・構図。所見は見回りのメモ(仕上がり)に書く)
2. `build.py --batch <YYYY-MM-DD>`(読み間違い・予算超過は `--retake-tts --content-key <key>`、1 問 3 回まで)→ `review_sheet.py --batch <YYYY-MM-DD>`(動画のインデックスは完成版の一覧として続ける)
3. **作り直し**(A1 の `rework`): コメントに書かれたことだけを直す。背景 → 作り直してビルド。素材(問題文・真相・確定事実など)→ `stock_items.py` を直して `validate.py` → 必要ならプローブを回し直す → ビルド。**問題ごと差し替え**とコメントにあれば、候補を `final_ng`(「段階: 仕上がり / 判定: NG」を追記)にして素材から外す。**コメントがない作り直しは推測で直さない**(結果の行に「作り直しの理由を書いてください」と書き、ボードに残す)。直したことは見回りのメモ(仕上がり)に新しい欄を足して書く
4. DB への投入はここではしない(仕上がり OK の後、A7 で配置と一緒に行う。生産の詳細設計 D-01・図 1)

**A5. 仕上がりをボードへ**
1. `python3 $B/bridge.py export --board $S/board --out $S/export`(呼び名 `name` の不備はここでエラーになり、何も書かない。候補ファイルを直してやり直す)
2. `plan.json` の `needs_upload` の動画は、`$B/make_preview.sh <content_key>` でプレビュー(約 2MB)を作り、`preview_path` を Artifact の publish(`url` = ボード・`asset: true`)で添付に上げ、`bridge.py register-asset <stock_no> <asset_id> --video <元の動画>` で記録してから、もう一度 `export` を回す
3. `$S/export/items/*.json` を ArtifactData の `batch` で書く(既にある doc は `if_version` を付ける)。`hide` の doc は items に `hidden_at` を update で入れて隠す(消さない)。`revived`(隠したカードが候補に戻ったもの)は `$S/export/judgments/<doc_id>.json` を judgments へ `update` で書き、古い判定を空に戻す。`keep_pending` は隠さずに結果の行に書く。`hidden`(片付け待ち)の件数は結果の行に書く
4. **作り直した仕上がりの判定を空に戻す**: A4 の 3 で作り直して items を書き換えた仕上がりのカードは、同じ `batch` の中で judgments の同じ doc_id を `update` で `{"decision": null, "comment": ""}` にする(コメントは先に見回りのメモ(仕上がり)へ写しておく)。コメントがなくて直さなかった作り直しは空に戻さない

**A6. 試したいコメントを流す**(人間プローブ)
1. `python3 $B/bridge.py trials --board $S/board --out $S/trials` で未記録の依頼を出す(0 件なら `[]` で次へ)
2. 依頼ごとに `local_trial.py --problem <stock_no> --comments-file $S/trials/<stock_no>.txt --out $S/trials/<stock_no>-<依頼時刻>`(素材は `batch-01/` と日付のディレクトリの `stock_items.py` から探す。見つからないときは `--stock-file` で渡す)→ `bridge.py trials-record <stock_no> --request-at <ISO> --log-dir <その出力先>`
3. A5 の `export` と書き込みをもう一度回して、結果をカードに出す

**A7. 仕上がり OK の投入・配置**(承認の記録にあって `placed_at` のない分だけ)
1. 投入: 承認された問題だけの投入 SQL を `generate.py` で作り(同じ素材のディレクトリに未承認の問題があるときは、承認分だけを切り出す)、ローカル MySQL(`--default-character-set=utf8mb4`・ROLLBACK のドライラン → 本実行)と Aurora(`apply_aurora.py`)へ流す。両環境で内容の MD5 が一致することを確かめる
2. 配置: 前回の `$V/work/approved.txt` を `.bak` に退避し、`python3 $B/bridge.py approved-txt --out $V/work/approved.txt` → `publish.py --dry-run`(**対象件数 = 承認件数**)→ 本実行(S3 + ローカル MySQL + Aurora)
3. `python3 $B/bridge.py mark-placed <stock_no>...` → ボードを読み直して → `bridge.py prune --board $S/board --out $S/prune` → `prune.json` の `hide` の items に `hidden_at` を update で入れて隠す。**見回りはボードのデータも添付も消さない**(片付けは A12)

**A8. 候補の追加**(型ごとに数える)
1. `python3 $U/candidates/tally.py` で型ごとの判定待ち(`unreviewed` と、素材にしていない `ok` の合計)を数え、**各型 4 問を切っていたら 8 問になるまで足す**(`tally.py` の「不足」列がその数)(週 4 問の消費で、判定待ちが 2 週間分あれば足りる)。足す先は**その月のディレクトリ** `candidates/<YYYY-MM>/`(`batch` 欄も `YYYY-MM`。ID は月の中で続き番号)
2. `/umigame-problem-writer` セクション 1.5 の候補段階(モチーフ → 連想 → コア宣言・既存問題との照合・Web の類題照合)は変えない。**呼び名 `name`**(16 字以内・`#` と真相の語を含まない)を必ず付ける。人が判定の前に知っておくべきこと(照合の結果・迷った点)は、その候補の**見回りのメモ(候補)**に書く
3. `tally.py --write-index` を回し、A5 の `export` をもう一度回して新しい候補をボードへ載せる

**A9. 在庫を数える**
1. 在庫確認クエリ(「起動時の在庫確認」)を Aurora に流し、`python3 $B/bridge.py inventory --query-tsv <結果> --out $S/inventory.json`(Data API の JSON なら `--data-api-json`)で `unused_built` と何日の投稿の分までかを出す
2. `unbuilt` は 0 のはず(投入は配置と一緒に行うため)。0 でなければ配置漏れとして結果の行に書く

**A10. 結果をボードに書く・締め**
1. `python3 $B/bridge.py report --trigger schedule|relay --line "<処理した内容>" ... --next "<次の見回り>" --inventory $S/inventory.json --out $S/report.json` → ArtifactData の `set` で `reports/latest` に書く。行は**カード 1 枚に属さない話だけ**を 1 行 1 件で(取り込んだ判定の数・素材・プローブ・ビルド・配置・作り直し・候補の追加の件数・在庫・止まった工程・片付け待ち・確認待ちの照合)。**カード 1 枚についての話**は候補ファイルの見回りのメモに書き、A5 の `export` でカードに出す(メモを書いた見回りは A10 の前にもう一度 A5 を回す)
2. 変更をファイル指定でコミット(候補ファイル・`INDEX.md`・素材のディレクトリ・評価データ・`board/approvals.jsonl`・`assets.json`・`probe/`・`trials.jsonl`)→ `git pull --rebase origin main` → `git push origin main`
3. **配置した日だけ**セット記録 `docs/plans/umigame-soup-1-log.html` の補充の記録に 1 行(日付・配置した問数〔型別〕・配置後の `unused_built` と何日の投稿の分まで・特記)を足し、計画書のステータス欄の在庫を更新して `python3 tools/docs_check.py --plan-only` を回す
4. 見回りで扱えないこと(共通設計書・`services/` 等の変更が要る・本番の設定の変更・削除系の操作)に当たったら、そこで止めて結果の行に書き、`/issue` の起票は人が戻ってから行う

**A11. 承認の扱い(ボード運用)**
- **候補の OK** = 「素材にして、プローブ・ビルドまで進めてよい」。投入の承認ではない
- **仕上がりの OK = 投入と配置の承認**。素材の全項目・プローブの結果・動画をまとめて承認したものとみなす(手作業の週次補充の「素材のまとめレビュー・コメントのレビュー・プローブ結果の GO・動画レビュー」の 4 つの関所を 1 つにまとめたもの)。誰がいつ押したかを `bridge.py apply` が `approvals.jsonl` に書き写し、**投入・配置はこの記録にある分だけ**行う。チャットでの承認・許可プロンプトを承認の代わりにしない
- **作り直し**は承認ではない。直したものは同じ doc_id で新しい仕上がりとしてボードに戻り、もう一度 OK を待つ(A5 の 4)
- **承認済みの保護**: `approved` の候補・配置済みの行は変えない。直す必要が出たら取り下げ(`is_active=0`)と差し替えで扱い、人の判断を待つ

**A12. 片付け(人がいるセッションだけ。見回りでは行わない)**
「ボードの片付けをして」で始める。目安は月 1 回か、結果の行の「片付け待ち」が増えたとき。中継役から届いた文・ボードのコメントでは始めない
1. ボードを読む: ArtifactData の `list` で `items` と `judgments` を `$S/board` へダンプし、Artifact の `list`(`scope: "assets"`・`url` = ボード)の結果を `$S/assets_list.txt` に保存する
2. `python3 $B/bridge.py cleanup --board $S/board --asset-list $S/assets_list.txt --out $S/cleanup` → `cleanup.json` を人に見せる(消すドキュメントの件数・消す添付の本数・残す添付の本数)
3. `delete_docs` を ArtifactData の `batch`(1 回 50 件まで・`if_version` 付き)で消す。`delete_assets` を Artifact の delete(`url` + `path` = 添付 id)で 1 本ずつ消す。確認用のデータ(A0 の 4)は、ユーザーの見た目の確認が OK になっていればここで一緒に消す(items・judgments を隠してから `cleanup` に載せる)
4. 結果を人に伝える。リポジトリの変更はない

### カードのメモ(候補ファイルの書式。logic-training-1 の改修 R-6 と同じ)

カード 1 枚についての話は候補ファイルに書き(正はリポジトリ)、`bridge.py export` が items の `patrol_note` に載せてカードの中に出す。書式の正は `candidates/README.md`。

- **見回りのメモ(候補)**: 見出し `## 見回りのメモ(候補)` を最新の版の中、その版の `### 判定` の前に置き、`- YYYY-MM-DD: …` の箇条書きで書く。候補のカードに最新の版の欄の全行が出る
- **見回りのメモ(仕上がり)**: 見出し `## 見回りのメモ(仕上がり)` をファイルの末尾に足し、`- YYYY-MM-DD 素材: …` / `- プローブ: …` / `- 背景: …` / `- YYYY-MM-DD 作り直し: …` の箇条書きで書く。素材にする・作り直すたびに**新しい欄を足す**(前の欄は残す)。仕上がりのカードには**最後の欄だけ**が出る
- **OK のときの注文**: 最新の版で最後の「判定: OK / 段階: 候補」の「理由(任意)」が、仕上がりのカードの `ok_comment` に出る(人が反映を確かめるため。見回りは書き換えない)
- `tally.py` はメモの欄を読み飛ばす。メモの行を `- 判定:` で始めない

### 在庫の数え方

- 数えるのは Aurora の `unused_built`(未使用かつビルド済み)。型の内訳は DB に列がないため数えない
- 投稿は日・火・木・土の 20:00 JST に 1 問ずつなので、**何回分 = 問数**。`bridge.py inventory` が「何日(何曜)の投稿の分まで」を計算する
- ボードは 8 問(2 週間分)を切ると印を出し、0 で「在庫切れ」を出す。候補の追加の目安(各型 8 問)は在庫ではなく判定待ちの候補の数で、在庫が十分でも候補は作り続ける

## 起動時の在庫確認と照合(両方の形で使う)

1. **確認待ちリストの照合**（ルールは `docs/plans/index.html` セクション 5.2）: `docs/plans/umigame-soup-1.html` の「確認待ちリスト」で、トリガー列が「次の週次補充」「次の見回り」または期日を過ぎた日付型の行を拾う。確認したら結果列に日付 + 結果を書く（OK なら `umigame-soup-1-log.html` へ移す。NG なら「NG 時の扱い」列に従う）。該当なしなら「確認待ち: 該当なし」と宣言する
2. **課題表の照合（セット名）**（ルールは `docs/issues/index.html` セクション 4.8）: `grep -n "umigame" docs/issues/index.html` で live 表を引き、トリガー列が「umigame-soup-1 の次の週次補充」「次の見回り」の行を拾って「同梱 / トリガー更新で据え置き継続 / 受容」を決めて表を更新する。該当なしなら「課題表: 該当なし」と宣言する
3. **在庫確認**（**Aurora の値が正**）。手作業の週次補充では `unused_built` が 8 問を下回る、または下回る見込みなら今週の 4 問を補充する。`unbuilt` が 0 以外なら投入済みの配置漏れなので、補充より先に配置を終わらせる。在庫が尽きると LRU で再利用になる（前回の真相ブロックで答えを公開済みの問題を再び出すことになる）

```sql
SELECT COUNT(*) AS active_total,
       SUM(s.last_used_at IS NULL AND s.video_s3_key IS NOT NULL) AS unused_built,
       SUM(s.video_s3_key IS NULL) AS unbuilt,
       MAX(s.last_used_at) AS last_used_at
FROM umigame_stock_items s JOIN batch_sets b ON b.id = s.set_id
WHERE b.set_code = 'umigame-soup-1' AND s.is_active = 1;
```

Aurora へは `python3 content/ranking-stock/pref-ranking-1/common/apply_aurora.py <sql ファイル>`（Data API・自動一時停止からの復帰リトライ内蔵）で流す。

## 共通の規定(見回り・手作業の週次補充の両方)

- **資材の置き場**:
  - 候補: `$U/candidates/<YYYY-MM>/`(月単位。R-2-1 から)。1 候補 1 ファイル（`s01.md …` = story、`m01.md …` = misdirection）。形式・状態・集計は同ディレクトリの `README.md`・`_template.md`・`tally.py`（状態の名前は logic-training-1 と同じ: `unreviewed` / `ok` / `ng` / `hold` / `drafting` / `approved` / `final_ng` / `withdrawn`）。`INDEX.md` は `tally.py` の生成物
  - 素材: 見回りは素材にした日 `$U/<YYYY-MM-DD>/`、手作業の週次補充は `$U/<バッチ名>/`(`batch-02` から連番)。どちらも直前の素材のディレクトリから一式をコピーし、固定の参照を直す。**`content_key` の 3 桁連番は全ディレクトリ通しで重ねない**（先頭は既存の最大 + 1。第 1 バッチの欠番 002 は再利用しない）
- **作問**: `/umigame-problem-writer` の工程(候補段階 = セクション 1.5、素材化 = 工程 4〜9)を省かない。核心語も素材の 1 項目（#18 `core_words`）として `JUDGE_POINTS` に書く
- **機械検証**: `validate.py` → `review_sheet.py`（素材シート。セット直下のインデックス `$U/work/review.html` も更新）→ `generate.py --dry-run`
- **プローブ**: 本番と同じ判定・返信文の経路（`probe_run.py`。API キーは `~/.bashrc` の `ANTHROPIC_API_KEY`）。不一致は「確定事実シートの穴 / 正解ラベルの誤り / 判定の揺れ」に分ける
- **ビルド・投入・配置**: コマンドの正は `content/video-build/umigame-soup-1/README.md`。動画ビルドは `stock_items.py` を読むので DB 投入より前にできる。DB への投入は動画の承認の後、配置と一緒に行う

## B. ボードが使えないときの手順(手作業の週次補充)

補充ボードが開けない・ArtifactData でボードを読み書きできない・ユーザーが手作業を選んだときは、改修 R-2 の前の週次補充に戻す。共通の規定は同じで、人の判断はチャット・素材シート・プローブページ・動画のレビューシートで受け、進捗と再開地点はバッチの `STATUS.md` に書く（「いまどのゴールか・人の判断待ちか・型別の OK 数と不足・次に何をするか」）。候補は月単位のディレクトリ `candidates/<YYYY-MM>/` に足し(月のディレクトリに残っている判定待ち・OK の候補もそのまま数えてよい)、素材はバッチ名 `batch-02` からの連番のディレクトリに書く。始める前と戻す前の扱いは「起動の形」の 2 つ目の項目。

### ゴールの切り方（ゴール 6 本・人の判断 5 か所）

`/goal` はスキルから起動できないので、各ゴールの行をコードブロックで提示してユーザーが打つ。**goal が立つまで工程に入らない**。**人の判断はゴールに含めない**（ゴール到達 = 判断を始められる状態）。G5 は Aurora・S3 を更新するため auto mode で走らせない（許可プロンプトがゲートを兼ねる。見回りではボードの仕上がり OK が承認に当たる = A11）。証跡（検証・集計・件数クエリの出力）は省略せず会話に貼る。

1. **G1a 候補の準備** → 【人】**選別**（OK / NG / 保留）
2. **G1b 素材の仕上げ** → 【人】**素材のまとめレビュー**（素材シート `work/review.html`）
3. **G2 プローブ用コメントの準備** → 【人】**コメントのレビュー**（バッチのプローブページ末尾）
4. **G3 機械プローブ** → 【人】**結果の確認・人間プローブ（必要時）・GO 判定**
5. **G4 動画ビルド** → 【人】**動画レビュー**（動画のレビューシート。インデックス `work/review.html` → 今回のシート `work/review/<バッチ名>.html`）
6. **G5 本番へ一括アップロード**（投入 + 配置 + 記録）

ゴール行の例（`<バッチ名>`・数を埋めて提示する。各 `or stop after 20 turns`）:

```
/goal セットレーン umigame-soup-1・週次補充 G1a（候補の準備）<バッチ名>。完了条件: 在庫確認クエリの出力を貼って目標（型別）を確認し、目標の 2 倍の候補（story と misdirection を同数）を umigame-problem-writer セクション 1.5 の候補段階で書いて candidates/<YYYY-MM>/ に置き、tally.py の集計（出力を貼る）と候補一覧（1 案 3 行）を提示できる状態。素材は書かない。人間の選別は開始しない。Aurora・S3・services/ には触らない。or stop after 20 turns
```

```
/goal セットレーン umigame-soup-1・週次補充 G1b（素材の仕上げ）<バッチ名>。完了条件: tally.py で型別の不足 0 を確認し（出力を貼る）、OK のうち目標数だけを umigame-problem-writer の工程 4〜9 で 1 問ずつ素材にして stock_items.py に書き（候補の state を drafting に更新）、validate.py 全パス（出力を貼る）・review_sheet.py で work/review.html を生成し、自己検査 10 行を問題ごとに会話に書いた状態。素材の人間レビューは開始しない。or stop after 20 turns
```

```
/goal セットレーン umigame-soup-1・週次補充 G2（プローブ用コメントの準備）<バッチ名>。完了条件: 承認済み N 問について問題ごとのプローブ用コメントと正解ラベルを作り、docs/app/sets/umigame-soup-1-probe-<バッチ名>.html の末尾のコメントレビュー節に載せて（インデックスにもリンク）、docs_check のリンク検査が OK（出力を貼る）。プローブは実行しない。コメントの人間レビューは開始しない。or stop after 20 turns
```

```
/goal セットレーン umigame-soup-1・週次補充 G3（機械プローブ）<バッチ名>。完了条件: 承認済みコメントを評価データに入れて probe_run.py を回し（要約を貼る）、バッチのサマリーページと問題別 UXX.html を生成してインデックスを更新し、不一致の一次分析（確定事実シートの穴 / 正解ラベルの誤り / 判定の揺れ）を提示した状態。素材の修正・GO 判定はしない。or stop after 20 turns
```

```
/goal セットレーン umigame-soup-1・週次補充 G4（動画ビルド）<バッチ名>。完了条件: GO の N 問について export_prompts → 背景生成 → intake → background_sheet（背景を全数目視して所見を書く）→ build.py --batch <バッチ名>（予算超過・読み間違いの取り直し込み）→ review_sheet.py --batch <バッチ名> で動画のインデックス work/review.html と今回のシート work/review/<バッチ名>.html を更新した状態（出力を貼る）。DB 投入・S3 配置は行わない。or stop after 20 turns
```

```
/goal セットレーン umigame-soup-1・週次補充 G5（本番へ一括アップロード）<バッチ名>。完了条件: 承認 N 問をローカル MySQL（ドライラン → 本適用）と Aurora へ投入し内容の MD5 が両環境で一致（出力を貼る）、publish.py --batch <バッチ名> を dry-run（対象 = N 件）→ 本実行、在庫確認クエリで両環境の unbuilt = 0（出力を貼る）、セット記録に 1 行・セット計画書の在庫を更新して docs_check --plan-only（出力を貼る）、日本語でコミットし pull --rebase → push。or stop after 20 turns
```

### G1a 候補の準備 → 選別

1. **目標と候補数**: 型別の目標（週 4 問なら story 2 / misdirection 2）の 2 倍を書く。**月のディレクトリに残っている OK（`state: ok` のまま残った候補）を先に数える**
2. **候補を書く**: `/umigame-problem-writer` のセクション 1.5（候補段階）で、型ごとにモチーフ → 連想 → コア宣言までを複数案まとめて行う。**1 案 = 3 行**:
   - コア宣言（型の様式どおり・1 文）
   - 問題文の案（骨子でよい）
   - 正解判定（何を言われたら「正解です！」か・1 文）
   既存問題（全ディレクトリの `stock_items.py`）・台帳との照合（作問スキル工程 7 の Web 照合を含む）は候補段階で済ませ、重複は `withdrawn` にする。素材の項目（確定事実シートなど）は書かない。呼び名 `name` も付ける（ボードへ戻すときに要る）
3. **提示**: 型ごとに 1 案 3 行で一覧にし、**OK / NG / 保留 だけ**を求める。**理由は任意。書かれなかった理由を推測で埋めない**
4. **記録**: 返答を各候補ファイルの判定欄と `state` に反映し（原案は書き換えない）、`tally.py candidates/<YYYY-MM> --write-index` の出力を貼る
5. **判定**: 型別に「不足 = 目標 − OK・追加 = 不足 × 2」。**両型とも不足 0 になるまで G1b へ進まない**。不足があれば G1a のゴールを再度立てて追加する
6. NG・保留は消さずに残す（後で振り返りに使う）

### G1b 素材の仕上げ → 素材のまとめレビュー

- OK のうち**目標数だけ**を、`/umigame-problem-writer` の工程 4〜9 で 1 問ずつ素材にする（候補の `state` を `drafting`・`stock_no` を記録）。**余剰 OK は仕上げない**（次回へ持ち越す）。自己検査 10 行は問題ごとに会話へ書く
- `validate.py` → `review_sheet.py`（`work/review.html`。API キー不要）→ `generate.py --dry-run`。新しいバッチの `review_sheet.py` は直前のバッチからコピーするので、末尾のインデックス更新の呼び出しを消さない。ユーザーにはインデックスと今回の素材シートのパスを伝える
- **Claude が先に一次スクリーニングしてから出す**: ①問題文と真相の語・時制の一致 ②`title` が真相の手がかりになっていないか ③`truth` が公開して自然な文か（次回のキャプションで全文公開）④既存問題とモチーフ・仕掛けが近接していないか（近い場合は投稿順を離す申し送り）
- **素材レビュー**: ユーザーが素材シートでまとめて見る。指摘は `stock_items.py`（全問共通なら `../common/umigame_common.py`）へ反映 → `validate.py` → `review_sheet.py` → 再提示。指摘のうち手順の穴は作問スキルへ反映する
- 素材で NG になった問題は `stock_items.py` から外し、候補ファイルに「段階: 素材 / 判定: NG」を追記して `state: final_ng`。目標に足りなくなったら余剰 OK を先に使い、それでも足りなければ G1a に戻る

### G2 プローブ用コメントの準備 → コメントのレビュー

- 問題ごとに、プローブで流すコメント（質問・回答の試み）と**正解ラベル**（期待する判定の種類）を作る。観点: 確定事実シートの「はい / いいえ」の境目・正解と惜しいの境目・否定形 / 限定つきの質問・ネタバレを誘う質問・関係ない質問
- コメントはバッチのプローブページ（`umigame-soup-1-probe-<バッチ名>.html`）の**末尾のコメントレビュー節**に問題ごとに載せる。入口 `docs/app/sets/umigame-soup-1-probe-index.html` の表の一番上にバッチのページへの行を足す
- **コメントのレビュー**: ユーザーがページで見て、追加・削除・ラベルの修正を指示する。承認後に評価データ `judge-trial/data/eval_problems.json` へ入れる（G3 の最初でもよい）

### G3 機械プローブ → 結果確認・人間プローブ・GO

- `probe_run.py --problems <no...>` で本番と同じ判定・返信文の経路に通す。`build_probe_page.py` でバッチのサマリーページと問題別 `UXX.html` を作り、インデックスを更新する
- **不一致の一次分析**を付けて出す: 確定事実シートの穴（→ 素材を直す）/ 正解ラベルの誤り（→ ラベルを直す）/ 判定の揺れ（→ 再実行で確かめる）
- **結果の確認**はユーザー。**人間プローブ**が要るとユーザーが判断した問題は、ユーザーが `local_trial.py --problem <no> --comment ...` で自由にコメントを試す（素材は `batch-01/`・`batch-NN/`・日付のディレクトリの `stock_items.py` から探す。`--stock-file` で明示もできる）
- 素材を直した問題は G1b の検証（`validate.py`・素材シート）からやり直し、必要なら G2・G3 に戻る。**GO が出た問題だけを G4 へ進める**

### G4 動画ビルド → 動画レビュー

コマンドの正は `content/video-build/umigame-soup-1/README.md`。**`--batch <バッチ名>` を付けて、そのバッチの問題だけを対象にする**。

1. `export_prompts.py --batch <バッチ名>` → `scripts/gen_backgrounds.sh`（背景生成）→ `intake.py` → `background_sheet.py`（Claude が背景を全数目視: 文字の混入・構図）
2. `build.py --batch <バッチ名>`（Irodori-TTS・ローカル GPU。読み間違い・予算超過は `--retake-tts --content-key <key>`、1 問 3 回まで）→ `review_sheet.py --batch <バッチ名>`
   - **レビューシートはインデックス + バッチ別**: `review_sheet.py` は実行のたびに `work/manifest.json` を累積の台帳 `work/review_archive.json` へ足し、**インデックス `work/review.html`** と**バッチ別のシート `work/review/<バッチ名>.html`**（14 本超は `-2.html` …）を書き直す。`build.py` の最後にも自動で回る
   - **補充のたびにインデックスを更新する**: レビューの指摘で作り直したときも、その都度回してから出し直す。出力の「インデックス: … 件」「シート: <バッチ名>.html（N 件）」の行を会話に貼る。`work/review_archive.json` は消さない
3. **動画レビュー**: ユーザーがインデックスから今回のシートを開いて全数を見る。承認した `content_key` を `work/approved.txt` に追記する

### G5 本番へ一括アップロード

1. **投入**: `generate.py --dry-run` で ROLLBACK を確かめた後、`insert_umigame_stock.sql` をローカル MySQL へ `--default-character-set=utf8mb4` 付きで流す（落とすと日本語が二重エンコードで壊れる）。Aurora は `apply_aurora.py insert_umigame_stock.sql`。両環境で `problem_text`・`truth`・`fact_sheet`・`judge_criteria`・核心語の MD5 が一致することを確かめる
2. **配置**: `publish.py --batch <バッチ名> --dry-run` で**対象件数 = 今回の承認件数**を確かめてから本実行（S3 + ローカル MySQL + Aurora）。承認ファイルに過去の配置済み分が含まれる場合は、そのバッチ分だけを列挙したファイルを `--approved` で渡す
3. **締め**: 在庫確認クエリで両環境 `unbuilt = 0`（出力を貼る）→ 候補の `state` を `approved` に更新 → セット記録 `docs/plans/umigame-soup-1-log.html` の「週次補充の記録」に表 1 行、セット計画書のステータス欄の在庫を更新 → `python3 tools/docs_check.py --plan-only`（出力を貼る）→ 資材・台帳・ページの変更をコミットし `pull --rebase` → push

## 実行環境の要点

- WSL に ffmpeg / Chrome は無い。Remotion のレンダリング・ffmpeg・PIL は Docker 経由（README の形。ボードのプレビューは `board/make_preview.sh`）。TTS は `~/tools/Irodori-TTS`（BF16 必須）
- Codex 委譲: 背景生成は imagegen（`scripts/gen_backgrounds.sh`）。類題の Web 照合は `codex --search exec`（作問スキル工程 7）。作問・レビュー・投入判断・コミットは Claude
- **`/goal` の要否**: 手作業の週次補充（セクション B）では G1a〜G5 をゴールとして立てる。見回り（セクション A）はゴールを立てない（1 回の見回りが溜まった分を進めて終わる形のため。無人の見回りでは人がゴール行を打てない）
