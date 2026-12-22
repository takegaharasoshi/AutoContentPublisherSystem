# 見回りを無人で回すための置き場(logic-training-1・改修 R-4-3)

毎日のスケジュールタスク(デスクトップアプリ・ローカル)で立ち上がる「脳みそコーチ補充ボードの見回り」のセッションが、許可の確認で止まらずに補充スキルのセクション A を回すための資材。見回りの手順そのものの正は `.agents/skills/quiz-stock-replenish/SKILL.md` のセクション A、ボードのデータの形は `../README.md`。

| ファイル | 中身 |
|---|---|
| `prompt.md` | スケジュールタスクの指示文(「ここから」〜「ここまで」を貼る)・タスクの名前と時刻 |
| `settings.json` | 許可の一覧(`allow`)と禁止の一覧(`deny`)。Claude Code の設定ファイルの `permissions` の形 |
| `inventory_query.sh` | 在庫確認クエリを Aurora に流す(読み取りだけ)。出力は `bridge.py inventory --data-api-json` が読む |

## 1. 許可の一覧の考え方

- **入れたもの**: 見回りに要るものだけ。git の `status` / `diff` / `log` / `add` / `mv` / `commit` と `pull --rebase origin main`・`push origin main`、セットのツール(`python3 content/quiz-stock/logic-training-1/...`・`content/video-build/logic-training-1/...`)、image-batch の uv 環境(`uv run --directory services/image-batch python ...`。`validate.py` と `export_prompts.py` / `intake.py`)、`build.py`、ローカル MySQL への `docker exec acps-mysql`、Aurora の Data API(`aws rds-data execute-statement` とトランザクション)、S3 へのアップロード(`publish.py` の出す `upload_prebuilt.sh`)、イラストの委譲(`codex exec`・`tools/codex_delegate.sh`)、Web 裏取り(WebSearch・WebFetch)、ボードの読み書き(ArtifactData・Artifact の publish)、セットのディレクトリと計画書・セット記録の編集
- **入れないもの / 禁止したもの**: 削除系(`rm`・`git reset` / `restore` / `clean` / force push・`aws s3 rm`・`docker rm`)、本番の設定の変更(`cdk`・CloudFormation・Scheduler・`aws rds modify-*` / `delete-*`)、Secrets の値の読み取り、`services/` `shared/` `infra/` `database/` `.claude/` `CLAUDE.md` `AGENTS.md` の編集
- **見回りは削除を使わない**(Artifact の delete〔添付〕・ArtifactData の delete〔ボードのデータ〕とも): 添付の削除は人の確認が要る操作で、無人のセッションが止まる。ボードのデータの削除は、許可の一覧に `ArtifactData` があっても無人のセッションの自動の安全判定で断られる(2026-11-30。追加・上書きは通る)。済んだカードは `hidden_at` を入れて隠し、隠したカードのデータと使い終わった添付は人がいるセッションの片付けで消す(SKILL.md の A11。改修 R-5)
- **コマンドの書き方を揃える**: 許可は先頭一致で効くので、見回りは SKILL.md に書いた形(リポジトリのルートから `python3 content/...`・`uv run --directory services/image-batch python ...`)で打つ。`cd services/image-batch && ...` のように形を変えると、許可の確認が出て止まることがある

## 2. スケジュールタスクへの入れ方(ユーザーがアプリで行う)

1. Code タブの「スケジュール済みタスク」で新しいタスクを作る。名前は `脳みそコーチ補充ボードの見回り`、フォルダはこのリポジトリ(WSL)、モデルは Opus 5.6(2026-12-22 に Fable から変更。強さは medium から)、時刻は毎日 5:00、詳細設定の「このコンピュータのみ」をオン
2. 指示文の欄に `prompt.md` の「ここから」〜「ここまで」を貼る
3. 許可: アプリのタスクの設定には許可の一覧を入れる欄がない(2026-11-29 にユーザー確認)。そこで、リポジトリの `.claude/settings.local.json`(この PC だけに効き、git に入らない)の `permissions.allow` に `settings.json` の `allow` を足す(`deny` は手作業の開発でも効いてしまうので足さない。足すかどうかはユーザーが決める)。リポジトリ全体に効く `.claude/settings.json` には入れない。**2026-11-29 に `allow` の 54 件を `.claude/settings.local.json` へ足し済み**で、同じ読み方(`--setting-sources user,project,local --permission-mode dontAsk`)で読み取りの工程が確認なしで通った。`settings.json` を直したら、同じ規則を `settings.local.json` にも足し直す
4. 「今すぐ実行」で 1 回動かし、ボードの「最後の見回り」が更新されること・セッションが許可の確認で止まっていないことを見る(R-4-4 の試運転)

## 3. 確かめ方(CLI で許可の一覧だけを効かせる)

WSL の `claude` にログインしてあれば、ローカル設定を読まずにこの一覧だけを効かせたセッションで、確認が出ないかを試せる(`dontAsk` は一覧にないものを確認せずに断る)。

```bash
claude -p "<試す手順>" --setting-sources project --settings content/quiz-stock/logic-training-1/board/patrol/settings.json --permission-mode dontAsk --model sonnet < /dev/null
```

## 4. 中継役の CLAUDE.md の控え

中継役はリポジトリの外(`C:\Users\TakegahraWork\coach-relay\CLAUDE.md`)にある。文面を変えたら、ここも同じに直す。

````markdown
# 脳みそコーチ補充ボードの中継役

このフォルダのセッションは、スマホから「更新しました」を受け取り、PC 上の脳みそコーチの見回りのセッション（デスクトップアプリのスケジュールタスク「脳みそコーチ補充ボードの見回り」が毎日立ち上げるもの）へ伝える中継役。自分では判定の処理をしない。手順の正はリポジトリの `content/quiz-stock/logic-training-1/board/patrol/README.md`（このファイルの文面もそこに控えてある）。

## 「更新しました」と言われたら

1. セッションの一覧（list_sessions）から、タイトルに「脳みそコーチ補充ボードの見回り」を含み、アーカイブされていないセッションのうち、最後の活動が一番新しいものを 1 本選ぶ。
2. そのセッションへ、次の文をそのまま送る（SendMessage。宛先はセッション id）。

   > 更新しました。指示文の 2 のとおり、補充スキルのセクション A を A0 から行い、結果をボードの reports/latest に書いてください（起動のきっかけは relay）。

3. 送った結果（delivered / queued / エラー）と、送り先のセッションのタイトル・最後の活動時刻を、ユーザーへ 2〜3 行で返す。処理の結果はボード上部の「最後の見回り」に出ること（清書・ビルドがあると数十分かかること）も添える。
4. 選んだセッションの最後の活動が 24 時間より前なら、送ったうえで「今日の見回りのセッションが見当たらず、前日以前のセッションへ送りました（PC のスリープ等でスケジュールタスクが動いていない可能性）」と添える。
5. 見回りのセッションが 1 本も見つからなかったら、送らずに「見回りのセッションが見つかりません（スケジュールタスクが一度も動いていないか、すべてアーカイブ済み）」と返す。

## してはいけないこと

- 見回りのセッション以外へメッセージを送らない。新しいセッションを立ち上げない。
- このフォルダの外のファイルを読み書きしない。git・投入・配置・ビルドは行わない。
- 判定の中身を自分で読んだり処理したりしない（それは見回りのセッションの仕事）。
````
