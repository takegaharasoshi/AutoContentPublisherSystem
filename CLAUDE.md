# CLAUDE.md

## プロジェクト概要

AutoContentPublisherSystem — AWS 上で動作するコンテンツ生成（画像・動画）・SNS 自動投稿バッチシステム。
モノリポジトリ構成で、サービスごとにコンテナイメージ・CDK スタック・CI/CD パイプラインを分離する。

## リポジトリ構成

```
AutoContentPublisherSystem/
├── docs/                            # 設計書（下記「設計書体系」参照）
│   ├── index.html                   #   設計書体系ガイド（エントリポイント）
│   ├── assets/                      #   設計書共通スタイル（style.css）・図の初期化（docs-diagrams.js）・同梱ライブラリ（vendor/）
│   ├── _templates/design-page.html  #   設計書ページの雛形（書式の見本。Phase 30-1）
│   ├── strategy/                    #   事業戦略書（収益化戦略・予算・KPI・展開方針）
│   ├── overview/                    #   基本設計（全体 system-overview.html + 機能別の基本設計 functions/〔30-3b・30-3c で作成〕）
│   ├── production/                  #   生産の詳細設計（Phase 30-5・30-6a で新設。セット別 3 ページ〔資材・作り方・事前ビルド・在庫〕。全体像は overview/functions/）
│   ├── infra/                       #   インフラ設計書（HTML）
│   ├── app/                         #   アプリ設計書（共通設計書 + generators/ 方式別 + sets/ セット別の 3 層構造）
│   ├── _archive/                    #   旧 Markdown 設計書（参考資料。現役ではない）
│   ├── ideas/                       #   アイデア体系（意思決定前のアイデアの捕捉・壁打ち・醸成。ルールの正は ideas/index.html。スキル /idea）
│   ├── issues/                      #   課題体系（両レーンの課題をトリガー付きで追う。表 index.html が唯一の正・壁打ち時のみ MD。ルールの正は issues/index.html。スキル /issue・/incident。/step・補充スキル・/idea は起動時に課題表を照合する）
│   └── plans/                       #   計画体系（開発レーン計画・記録 + セット別計画・記録。2 レーン運用ルールの正は plans/index.html）
├── infra/                           # AWS CDK プロジェクト（TypeScript）
├── services/
│   ├── db-readiness-check/          # DB 準備確認（Python）
│   ├── image-batch/                 # 画像生成バッチ（Python）
│   ├── sns-post-batch/              # SNS 投稿バッチ（Python）
│   └── insights-batch/              # インサイト収集バッチ（Python）
├── database/                        # DDL ファイル（スキーマ管理）
├── content/                         # 事業コンテンツ資材（ストックのバッチ別ソース・検証ツール・リサーチ証跡）
│   ├── quiz-stock/                  #   logic-training-1 の問題ストック（運用はスキル quiz-stock-replenish 参照）
│   ├── ranking-stock/               #   pref-ranking-1 のランキングストック（**執筆・レビュー・投入の勘所は pref-ranking-1/WRITING-NOTES.md。作業前に必読**。スキル化は 17-7）
│   ├── umigame-stock/               #   umigame-soup-1 の問題ストック（作問はスキル umigame-problem-writer、補充の運用はスキル umigame-stock-replenish。21-8a）
│   └── insights-analysis/           #   インサイト集計ランナー（読み取り専用。16-5 で新設・KPI 転記に使う。README 参照）
├── poc/                             # PoC 資材（umigame-comment-webhook: コメント自動返信経路の PoC 兼ステージング面。手順は各 README）
├── shared/                          # サービス間共通ライブラリ（Python）
├── CLAUDE.md
└── README.md
```

## 技術スタック

- **言語**: Python（バッチ処理）
- **インフラ定義**: AWS CDK（TypeScript）
- **DB**: Aurora Serverless v2（MySQL 互換）
- **実行基盤**: ECS Fargate RunTask（ECS Service は使用しない）
- **ワークフロー**: Step Functions Standard
- **スケジューラ**: EventBridge Scheduler
- **CI/CD**: CodePipeline → CodeBuild → ECR push → ECS Task Definition 更新（インフラは手動 `cdk deploy`）

## 設計書体系

設計書・計画書・記録はすべて **HTML** で記述する（Phase 18〔2026-08-28〕で計画・記録も Markdown から HTML 化）。体系の全体像・スコープ境界・設計 Fix 基準・**書式ルール**は `docs/index.html` を参照。

- **2 面と 3 段で描く**（Phase 30・I-040）。システムを生産面（スキルで事前に作ってレビューし配置する）と配信面（AWS のバッチが選んで投稿する）の 2 面で描き、設計書は**基本設計（全体。`docs/overview/system-overview.html`）→ 機能別の基本設計（`docs/overview/functions/`。配信面 5 = 投稿・インサイト収集・コメント自動返信・トークン更新・脳みそコーチの正解返信〔Phase 31〕 / 生産 = 共通 + セット別 3）→ 詳細設計（`docs/infra/` `docs/app/` `docs/production/`）**の 3 段で読めるようにする。章末の「さらに詳しく」は 1 段下だけを指す。生産ラインの工程の細部は SKILL.md を正とし、設計書には全体像・関所・受け渡しの契約・スキル一覧だけを書く。正は `docs/index.html` セクション 2.1
- **設計書の書式**（Phase 30-1。正は `docs/index.html` セクション 5、見本は `docs/_templates/design-page.html`）: 冒頭に図と表の要約（`section.page-summary`）、本文は事実だけ、理由はページ末尾の「判断の記録」（`section#decisions`・D-01 から採番）に書き、本文からは `a.decision-ref`「→ 理由 D-xx」で片方向にリンクする。図は Mermaid で文字で書く。既存ページは Phase 30 の各ステップで順に移す（移すまでは従来の書き方のまま）

- **インフラ設計とアプリ設計を明確に分離する**。インフラ設計は `docs/infra/`、アプリ設計は `docs/app/`（Phase 9 で詳細化・Phase 10-1 で最終 Fix 済み）
- **事業とシステムを分離する**。事業の意思決定（収益化戦略・予算・KPI・プラットフォーム展開方針）は `docs/strategy/business-strategy.html` に書き、システム設計書には書かない
- **インフラ設計書にアプリ仕様を書かない**。作業中にアプリの論点（処理ロジック・テーブル設計等）が出たら `docs/app/index.html` の検討メモに記録する
- HTML 設計書は外部 CDN・Web フォントに依存せず、**外部ライブラリは `docs/assets/vendor/` に版を固定して同梱したもの（`docs/index.html` セクション 5.4 の一覧）だけを使う**（ネットなしで `file://` で直接開いても読めること。Phase 30-1 で「外部 CDN に依存しない」から改めた）。共通スタイルは `docs/assets/style.css`。閲覧はローカルブラウザまたは VS Code の Live Preview で行う（GitHub 上ではソース表示になる）

| ディレクトリ | 目的 | ドキュメント |
|---|---|---|
| `docs/strategy/` | 事業戦略（収益化戦略・予算・KPI・展開方針・セットポートフォリオ） | `business-strategy.html` |
| `docs/overview/` | 基本設計（生産面 / 配信面の 2 面の構成・配信面の 5 系統・受け渡しの契約・構成要素の一覧・主な判断。Phase 30-3） | `system-overview.html`（全体）+ `functions/*.html`（機能別の基本設計 9 本 = 配信面 5〔投稿・インサイト収集・コメント自動返信・トークン更新・脳みそコーチの正解返信〕+ 生産 4〔共通 + セット別 3〕） |
| `docs/infra/` | インフラ設計（現役の設計書） | `architecture.html`, `stacks.html`, `workflow.html`, `security.html`, `cicd.html`, `operation.html` |
| `docs/production/` | 生産の詳細設計（Phase 30-5・30-6a で新設。セット別の生産の詳細〔資材の置き場・作り方の規定・事前ビルド・在庫の数え方〕。生産の全体像・関所・スキル一覧は機能別の基本設計 `docs/overview/functions/` が持つ。工程の細部は SKILL.md が正） | `index.html`（目次）+ セット別の生産の詳細 |
| `docs/app/` | アプリ設計（3 層構造。共通設計書は変更せず、セット追加で `sets/` に 1 本・生成方式の本採用で `generators/` に 1 本増える） | `index.html`（目次・検討メモ・セット一覧）, `design-outline.html`（全体方針・親ページ）, `batch-flow.html`（方式の契約・方式カタログ含む）, `data-model.html`, `operation.html`, `generators/*.html`, `sets/*.html`（umigame-soup-1 はコメント自動返信の分冊 `sets/umigame-soup-1-comment-reply.html` と調査・試験の記録ページを持つ）, `requirements-notes*.html`（壁打ち記録） |
| `docs/plans/` | 計画体系（開発レーン + セット別の計画・記録。並行作業ルール） | `index.html`（レーン振り分け・並行作業ルールの正）, `development-plan.html` / `development-log.html`（開発レーン）, `<set_code>.html` / `<set_code>-log.html`（セットレーン × 4 セット） |
| `docs/ideas/` | アイデア体系（意思決定前の事業アイデアの捕捉・壁打ち・醸成。6 ステータス管理） | `index.html`（ダッシュボード・運用ルールの正）, `<slug>.md`（記録層・正）, `<slug>.html`（深化したアイデアの詳細） |
| `docs/issues/` | 課題体系（開発・運用で見つかった課題を両レーン横断で追う。4 ステータス・据え置きはトリガー必須・2 回目の発生で据え置き不可。Phase 22〔2026-09-19〕で新設。旧設計課題リスト・セットバックログ・トラブルシューティングログの後継） | `index.html`（レーン別 live 表 + クローズ節 + 運用ルールの正。表が唯一の正）, `_template.md`（壁打ち雛形）, `<slug>.md`（壁打ちを始めた課題だけ） |
| `docs/assets/` `docs/_templates/` | 共通スタイル・図の初期化・同梱ライブラリ / 設計書ページの雛形 | `style.css`, `docs-diagrams.js`, `vendor/`（Mermaid・svg-pan-zoom・AWS Architecture Icons）, `_templates/design-page.html` |
| `docs/_archive/` | 旧 Markdown 設計書（アプリ設計の参考資料。現役ではない） | 過去の検討経緯の参照用 |

### ドキュメント参照ガイド（タスク別）

タスクに必要なドキュメントだけを読み、コンテキストを節約すること。

| タスク | 読むべきドキュメント |
|---|---|
| プロジェクトの全体像を把握 | `docs/overview/system-overview.html` |
| 機能（投稿・インサイト収集・コメント自動返信・トークン更新・脳みそコーチの正解返信・生産）ごとの全体像を把握 | `docs/overview/functions/` の該当ページ（章末の「さらに詳しく」から詳細設計へ下りる） |
| 設計書を新しく書く・新しい書式へ移す・図を描く | `docs/index.html` セクション 5（書式ルール・使ってよいライブラリ）+ 見本 `docs/_templates/design-page.html`。検査は `python3 tools/docs_check.py --widths 360,390,768,1280` |
| 収益化戦略・予算・KPI・プラットフォーム展開方針を確認する | `docs/strategy/business-strategy.html` |
| CDK コードを書く・修正する | `docs/infra/stacks.html`（前提知識が必要なら `docs/infra/architecture.html`） |
| Step Functions 定義を書く・修正する | `docs/infra/workflow.html` |
| DB 準備確認タスクを実装・修正する | `docs/infra/workflow.html` セクション 2 |
| CI/CD パイプラインを構築する | `docs/infra/cicd.html` |
| 監視・通知を設定する | `docs/infra/workflow.html` セクション 7〜10 + `docs/infra/operation.html` |
| 認証・秘密情報の設定を変更する | `docs/infra/security.html` |
| コメント自動返信（判定・返信文・評価・運用）を修正する | `docs/overview/functions/comment-reply.html`（全体像）+ `docs/app/sets/umigame-soup-1-comment-reply.html`（アプリの詳細）+ `docs/infra/stacks.html` セクション 3.6（AWS の定義） |
| 脳みそコーチの正解返信（定時の判定・返信・スイッチ・運用）を修正する | `docs/overview/functions/coach-reply.html`（全体像）+ `docs/app/sets/logic-training-1-coach-reply.html`（アプリの詳細）+ `docs/infra/stacks.html` セクション 3.7（AWS の定義） |
| アプリ設計の大枠（全体方針・骨子）を確認する | `docs/app/design-outline.html`（親ページ）+ 分冊 `batch-flow.html` / `data-model.html` / `operation.html` |
| セットを追加・廃止する | `docs/app/operation.html` セクション 2 + `docs/app/design-outline.html` セクション 1.1（セット別設計書ルール） |
| 生成方式を追加・変更する | `docs/app/batch-flow.html` セクション 2.1（契約・方式カタログ）+ `docs/app/generators/` の該当方式設計書 |
| クイズストック（`logic-training-1`）を補充する | スキル `/quiz-stock-replenish`（運用の正。補充ボードと毎日の見回り）+ `content/quiz-stock/logic-training-1/board/README.md`（補充ボードのデータの形・橋渡しツール）+ `docs/production/logic-training-1.html`（生産の詳細設計。補充ボードと見回りは 6 章）+ `docs/app/sets/logic-training-1.html`（セット別設計書） |
| ランキングストック（`pref-ranking-1`）を執筆・レビュー・投入する | `content/ranking-stock/pref-ranking-1/WRITING-NOTES.md`（実務の勘所）+ `docs/production/pref-ranking-1.html`（生産の詳細設計。手順の正） |
| ウミガメのストック（`umigame-soup-1`）を補充する（作問・投入・ビルド・配置） | スキル `/umigame-stock-replenish`（運用の正。作問は `/umigame-problem-writer`）+ `docs/app/sets/umigame-soup-1.html` セクション 4（素材仕様。判定用の項目の基準はコメント返信の分冊 2 章）+ `docs/production/umigame-soup-1.html`（生産の詳細設計。補充ペース・事前ビルド）+ `docs/plans/umigame-soup-1.html`（セット計画書） |
| 開発の次ステップを確認する（開発レーン） | `docs/plans/development-plan.html` |
| セットの運用状況・バックログの確認、週次補充・セット内改修（セットレーン） | `docs/plans/<set_code>.html`（記録は `<set_code>-log.html`）+ レーン判定は `docs/plans/index.html` |
| 過去の実施記録・経緯を確認する | `docs/plans/development-log.html`（完了ステップの確認・備考の全文）/ セット運用の記録は `docs/plans/<set_code>-log.html` |
| アイデアを書き留める・壁打ちする・棚卸しする | `docs/ideas/index.html`（ダッシュボード + 運用ルールの正。作業はスキル `/idea` で行う） |
| 課題を起票する・据え置き課題を照合する・障害対応の入口 | `docs/issues/index.html`（課題表 + 運用ルールの正。課題 = 何もしないと損なわれるもの。起票・壁打ち・棚卸しはスキル `/issue`、障害対応の入口は `/incident`。`/step`〔触るパス〕・補充スキル〔セット名〕・`/idea` の採用転記は起動時に自動で照合する。スキルを通らない作業は手で `grep`） |

### 設計 Fix・レビューの運用ルール

設計が Fix しない問題の再発防止ルール（詳細は `docs/index.html` セクション 4）:

- 設計書は「次フェーズの作業に着手できる」水準で一時 Fix とする。「生成 AI の指摘ゼロ」を目指さない
- 設計レビューは観点を限定して行い、最大 2 巡まで。指摘は blocker（誤り・矛盾・欠落）と改善提案に分類し、**blocker のみ修正**する
- 改善提案・持ち越し論点は課題体系 `docs/issues/index.html` に据え置き課題（トリガー付き）として起票する（旧「設計課題リスト」は Phase 22〔2026-09-19〕で課題体系へ移設済み）

## 開発計画（2 レーン体制）

- **プロジェクト管理は 2 レーン体制**（Phase 18・2026-08-28 導入）: 開発レーン（フェーズ制の新規開発・基盤改修）は `docs/plans/development-plan.html`、セット別の保守運用・セット内で閉じる改修はセット計画書 `docs/plans/<set_code>.html` で管理する。**レーン振り分け（パス基準）・並行作業ルールの正は `docs/plans/index.html`**
- ステップ・作業の完了時は、**計画書の状態・完了日・要点・作業記録の更新を最優先**で行う（記録ファイルへの詳細転記が済んでいなくても遅らせない）。計画整理のタイミングで作業記録の本文を記録ファイル（`development-log.html` / `<set_code>-log.html`）へ移し、**計画書側はリンクに置き換える**（移した本文を計画書に残さない。計画書の肥大化防止）。**記録の分担・移管の時期・完了済みの配置・ステップの記載様式の正は `docs/plans/index.html` セクション 4・5**（ここに重複して書かない）
- **計画書を更新したら構造検査を行う**（Phase 25 で導入。25-5〔2026-09-22〕で**開発計画とセット計画書 3 本すべてが移行済み**になった）: 新様式の雛形は `docs/plans/_templates/step.html` をコピーし、更新後に `python3 tools/docs_check.py --plan-only`（構造 + 参照のみ・ブラウザー不要）を実行する。CSS・テンプレートを変えたとき、または新しい計画書を移行・新設したときは `python3 tools/docs_check.py --widths 360,390,768,1280` も回す。**新しいセット計画書（umigame-soup-1 等）は最初から新様式で作り、`REGISTERED_PAGES` に登録する**（`docs/plans/index.html` セクション 5.0）
- **完了済みフェーズ**: Phase D〜35（設計 → インフラ構築 → アプリ実装 → 動画対応 → 勝負セット → インサイト収集と KPI 運用 → 第 3 セット pref-ranking-1 → 2 レーン化 → `/goal` 組み込み → fantasy-animals-1 の停止 → 課題体系の新設 → Codex 直接セッションの導入 → 設計書 HTML のスマホ閲覧対応〔2026-09-21。一般表の列幅対策・課題 / アイデア一覧のカード化・検証ツール `tools/docs_check.py`〕→ 計画書の記載様式の定着〔2026-09-22。開発計画 + セット計画書 3 本を新様式へ移行し構造検査を有効化〕→ 第 4 セット umigame-soup-1〔Phase 21・2026-10-13。コメント自動返信・核心語の DB 化まで。以後の運用はセット計画書〕→ SNS 投稿バッチの当回固定〔Phase 26・2026-10-13。I-014 の展開 + Instagram クライアントの shared 載せ替え・Graph API v25.0 化・コンテナ ERROR の理由記録〕→ follows_and_unfollows の取り直し〔Phase 27・2026-10-17。I-039〕→ 投稿の一過性エラーの段階別の扱い〔Phase 28・2026-10-17。I-024〕→ umigame の尺の宣言値を 29 秒へ〔Phase 29・2026-10-17。I-041〕→ 設計書の 2 面化と基本 / 詳細設計の段階化〔Phase 30・2026-10-19。I-040。機能別の基本設計 8 本・`docs/production/`・コメント返信の分冊を新設し、全設計書を新しい書式へ〕→ 脳みそコーチの正解コメントへの定時の自動返信〔Phase 31・2026-10-25。`services/coach-reply/`・`CoachReplyStack`。ウミガメのコメント返信とは別系統で Aurora を起こさない〕→ DB 準備確認の起動失敗を SFN でやり直す〔Phase 32・2026-11-14。I-049。3 本の SFN の `WaitForDbReady` に Retry・失敗は `HandleDbReadyError` へ〕→ 脳みそコーチの正解判定を「わかっているコメントなら正解」へ〔Phase 33・2026-11-15。I-050。high のまま correct なら自信低も返す〕→ アカウント成長ノートをクラウドの定期実行で届ける〔Phase 34・2026-11-15。読み取り専用の DB ユーザー `report_ro` と手作りの IAM ユーザーのキーで、毎週火曜 7:55 に集計・ページ更新・LINE 送信。手順は `poc/account-growth-dashboard/README.md`〕→ logic-training-1 の補充ボード化に合わせて基本設計 3 ページを直す〔Phase 35・2026-11-29。補充ボードと毎日の見回りの流れへ。コードの変更なし〕）。要点は `docs/plans/development-plan.html` の「完了フェーズのサマリ」、経緯の全文は `development-log.html`。稼働中のセットは logic-training-1・pref-ranking-1・umigame-soup-1（2026-10-12 稼働開始・セット計画書は 21-8a で新設）の 3 本。月次 KPI 転記の手順は `docs/app/operation.html` セクション 6.3
- **進行中の開発レーンのフェーズは Phase 36**（2026-12-28 起票・I-057。公開済みを確認できたリールのメディア ID を自動で補う）。直前の Phase 35 まではすべて完了（2026-11-29 に Phase 35 が完了し、計画整理で完了フェーズのサマリへ畳んだ。同じ計画整理で、セット計画書 logic-training-1・umigame-soup-1 の完了した改修もサマリへ畳み、原文をセット記録へ移した。2026-11-15 に Phase 33・34 が完了。33-3・34-3 の確認待ちは 2026-11-29 にどちらも OK で開発記録へ移した）。直前の Phase 31 の要点:（Phase 31〔脳みそコーチ〔logic-training-1〕の正解コメントへの定時の自動返信〕は 2026-10-25 に完了。設計書は `docs/overview/functions/coach-reply.html`・`docs/app/sets/logic-training-1-coach-reply.html`、返信開始 2 週間後の観察は開発計画の確認待ちリスト〔2026-11-08〕）。Phase 30〔設計書を生産面と配信面の 2 面で描き直し、基本設計と詳細設計に段階化 = I-040〕は 2026-10-19 に完了。Phase 21（ウミガメのスープ参加型セット・探偵カメロック）は 2026-10-13 に完了し、設計書は `docs/app/sets/umigame-soup-1.html`（コメント返信は分冊 `sets/umigame-soup-1-comment-reply.html`）・`docs/app/generators/umigame-prebuilt.html`、コメント返信のコードは `services/comment-reply/`（`CommentReplyStack`）、運用はセット計画書 `docs/plans/umigame-soup-1.html`。次のフェーズの入口・ステップ単位の進捗は `docs/plans/development-plan.html` を見る（ここには重複して書かない）
- プラットフォーム展開（旧 Phase XX）はアイデア体系 `docs/ideas/platform-expansion-tiktok.md` へ移管し再醸成待ち（条件: 勝負セットで KPI M2 到達の目安）
- 各ステップは「Claude Code でコード作成 → ユーザーが AWS 上で稼働確認 → 次へ」の流れで進める
- 作業開始時はレーンを確認し、開発レーンなら `docs/plans/development-plan.html`、セットレーンなら該当セット計画書を読んでから着手する
- **計画書のステップ着手は `/step <識別子>` から行う**（両レーン共通。Phase 19-2 で導入）。起動がレーン宣言と `/goal` 完了条件の宣言を兼ねる（`/step 16-12` = 開発レーン、`/step logic-training-1 R-1-2` = セットレーン）。手順・テンプレは `.claude/skills/step/SKILL.md`。goal が立つまで工程に着手しない

## 並行作業ルール

- セッション開始時にレーンを宣言する。**開発レーン（`services/` `shared/` `infra/` `database/`・共通設計書に触れる作業）は常に 1 セッションのみ**。セットレーン（`content/<set>/` + セット別・専用方式設計書 + セット計画書で閉じる作業）は**セットごとに並行可**。補充スキルの起動はセットレーン宣言を兼ね、計画書ステップの着手は `/step` の起動がレーン宣言を兼ねる（Phase 19-2）
- **アイデアレーン**（`docs/ideas/` 配下 + スキル `.agents/skills/idea/` で閉じる作業）は常に並行可・宣言不要（`/idea` スキル起動が宣言を兼ねる）。「待機 → 採用」の転記のみ開発レーンで行う
- **課題レーン**（`docs/issues/` 配下 + スキル `.agents/skills/issue/` `.agents/skills/incident/` で閉じる作業）は常に並行可・宣言不要（Phase 22 で導入）。課題の展開（ステップ起票）だけは展開先の計画書のレーンで行う。ルールの正は `docs/issues/index.html`
- 判定は `docs/plans/index.html` セクション 2 のパス基準判定表に従う。開発レーン対象のパスが 1 つでも入る作業は開発レーン行き（軽微に見えても）
- レーンをまたぐ気づきは自分で直さず、課題体系 `docs/issues/index.html` の相手レーンの節に課題として起票する（課題レーンは並行可のため見つけた場で書ける。起票はスキル `/issue`）
- `docs/plans/` 自体の整理・ルール変更は、他セッションが動いていないフリーズ窓で単独実施する

## ドキュメント更新ルール

コードやインフラに変更を加えた際は、関連ドキュメントも同時に更新する。

- 設計と異なる実装をした場合は、実装に合わせてドキュメントを修正する（実態の記録を優先）。変更理由はページ末尾の「判断の記録」（D-xx。`docs/index.html` セクション 5.2）に残す（新しい書式へ移す前のページは従来の `decision` コールアウト）
- 同じ情報を複数ドキュメントに書かない。詳細は 1 箇所に書き、他からは参照リンクを張る
- 将来の拡張予定として記載している項目は、実装開始時にドキュメントを具体化する

## コーディング規約

- Python コードは PEP 8 に準拠する
- 型ヒントを使用する
- docstring は Google スタイルを使用する

## Codex 連携（実装ワーカー）

Claude のトークン消費を抑えるため、以下のタスクは Codex CLI に委譲する（ラッパー `tools/codex_delegate.sh` で `codex exec` を直接実行し、Claude 自身は作業しない。2026-09-26 に MCP 経由から切替 — Codex CLI 0.157 系で `codex mcp-server` が廃止されたため。`.mcp.json` は削除済み）。

- **まとまったコード生成**: 仕様が確定していて自己完結した実装タスク（新規モジュール・関数の実装、テスト雛形、定型的なボイラープレート。Python / CDK TypeScript とも）
- **テスト修正ループ**: 実装とテストを書かせ、pytest がパスするまで Codex 側で反復させる（委譲指示の完了条件に「pytest 全パス」を含める）
- **ログの一次解析**: 長いエラーログ・コマンド出力はファイルに保存し、`sandbox: read-only` で委譲して原因の要約のみ受け取る（Claude はログ全文を読まない）
- **レビューの一次スクリーニング**: Codex 以外が書いた変更の一次レビュー。指摘の妥当性判断は Claude が行う。Codex 自身の成果物のレビューは Claude が担当する（自己レビュー禁止）
- **機械的な横展開修正**: 同一パターンの一括適用・書式統一など判断を伴わない修正

**Claude が行う**: タスク分解と指示書作成、設計判断、設計書（`docs/`）の作成・更新、Codex 成果物のレビュー、数行で済む小修正（委譲のオーバーヘッドの方が大きいもの）、git コミット

### 委譲時のパラメータ・運用

- 指示文はファイルに書き（スクラッチパッド等）、`tools/codex_delegate.sh new [-s read-only] [-m <model>] [-e <effort>] [-n <name>] <指示文ファイル>` で渡す。既定は `workspace-write`・cwd はリポジトリルート。同じタスクへの追加指示は `tools/codex_delegate.sh resume <session_id> <指示文ファイル>` で同一セッションに出す（`session_id` は実行結果の先頭行）
- ラッパーは指示文の先頭に「【委譲ワーカー】」行を付け（AGENTS.md の起動判定に使う）、標準出力には session id・終了コード・Codex の最終メッセージだけを返す。実行ログ全文は `/tmp/codex-delegate/` に残るので、必要時だけ tail / grep で読む
- Bash ツールの上限は 10 分のため、実装・テスト修正ループのように長くなる委譲は `run_in_background` で起動し完了通知を待つ
- モデルの既定は `gpt-6-luna` / reasoning effort `max`（WSL の `~/.codex/config.toml` で設定。Windows 側の Codex アプリは対象外）。2026-09-26 に GPT-5.6 terra / high から切替（Codex CLI 0.157.1 以上が必要。根拠は DeepSWE v1.1 で Luna max が Sol の中間エフォート並みのスコアをタスクあたり数分の 1 のコストで出すこと = サブスク利用枠の節約。経緯は `docs/ideas/codex-model-gpt6-luna.md`）。per-call の使い分け（GPT-6 の序列は astra > sol > luna。2026-10-08 に上位モデルを GPT-6.1 Sol へ更新 — 単価は旧 Sol と同じで Astra 並みの性能。Codex CLI 0.161.0 以上が必要。6.1 の Luna はないため既定は据え置き。経緯は `docs/ideas/codex-model-gpt61-sol.md`。2026-11-29 に上位モデルを GPT-6.2 Sol へ更新 — 2026-11-17 公開・単価は 6.1 Sol と同じ〔$2 / $10〕で、6.1 Sol は「前の世代」扱いになった。WSL の Codex CLI を 0.172.0 へ上げて呼び出しを確認済み〔0.161.0 では `model_not_in_accessible_catalog` で拒否される〕。6.2 の Luna はないため既定は据え置き。GPT-6.2 Astra〔$8 / $40〕は 6.2 Sol で詰まったときの奥の手）:
  - **機械的な横展開・書式統一**: 既定のまま（`gpt-6-luna` / `max`）
  - **14-7 級の大型・新規性の高い実装**（新モジュール新設・依存追加・複数コンポーネント横断）: `-m gpt-6.2-sol -e max` に上げる（詰まった場合は `-e ultra`）
- プロジェクト規約は `AGENTS.md` に記載済みで Codex が自動で読む。指示文には規約を重複記載せず、タスク固有の要件（対象ファイル・仕様・完了条件）のみ書く
- **委譲指示文には必ず「`docs/` は触らない」を含める**（Phase 23・2026-09-20 で導入。AGENTS.md の docs 書き込みは「スキル起動時 or 指示文で明示」の条件付きに緩めたため、プロンプトが AGENTS.md より優先される仕様を使って 委譲ワーカー時は明示的に閉じる。docs の更新を Codex に任せる場合だけ対象ファイルを名指しする）

### Codex 直接セッション（ユーザーが `codex` を起動して単独で回す運用）

Phase 23（2026-09-20 起票・2026-09-21 完了）で導入。ユーザーが `codex` を起動し、スキル `$idea` `$issue` で**アイデアレーンと課題レーン**の定型作業を単独で回す（2026-11-30 に `$quiz-stock-replenish` を対象から外した — logic-training-1 の補充は補充ボードと見回りに移り、Codex では回さないと決めたため。以後、補充スキルはすべて Claude Code 専用）。**開発レーンとセットレーンは Codex 直接セッション禁止**（Claude 側の並行作業ルールは変えない）。許可 / 禁止パス・スキルの起動方法・Git 運用の正は `AGENTS.md`「直接セッションのルール」、レーンの定義は `docs/plans/index.html` セクション 2。スキルの実体は `.agents/skills/` に集約し `.claude/skills/` は相対シンボリックリンク（Claude Code は `/<name>`、Codex は `$<name>` で同じ実体を起動する）。**禁止パスにも、ユーザーが指示文でファイルを名指しして指示した場合だけは書いてよい**（指示された範囲のみ）。**Codex 直接セッションでは `/goal` を必須にしない**（自己申告で完了しターン上限も効かないため。Claude Code 側は従来どおりゴールを立てる）。

### トークン節約の作業ルール

- 成果物レビューは `git diff` の差分のみを読む。変更されていないファイルを再読しない
- コードベース・設計書の広い調査は Explore サブエージェントに委ね、本会話に生ファイルを持ち込まない
- 長いコマンド出力（cdk diff・deploy ログ等）は全文を読まず、tail / grep で必要部分のみ取得する

## 開発上の注意事項

- Aurora Serverless v2 の自動一時停止を利用するため、Step Functions ワークフローの最初のステートとして DB 準備確認 ECS タスクを実行する（FoundationStack で定義）。バッチアプリケーション（ECS タスク）は DB が利用可能な状態を前提とする
- 外部 API 呼び出し失敗時は Step Functions の Retry / Catch でハンドリングする
- デプロイは Blue/Green なし、ECS Service なし。Docker イメージを ECR に push し、新しいタスク定義リビジョンを登録する方式
- 将来の複数セット運用を前提とする（詳細なデータ設計は Phase 9 のアプリ設計で定義する）

## CDK スタック

デプロイ順序: FoundationStack → SnsPostBatchStack → ImageBatchStack → InsightsBatchStack → MonitoringStack

- **FoundationStack**: 共通基盤（VPC、S3、Aurora、Secrets Manager、ECS Cluster、ECR、DB 準備確認 ECS タスク）
- **ImageBatchStack**: 画像生成バッチ実行基盤
- **SnsPostBatchStack**: SNS 投稿バッチ実行基盤
- **InsightsBatchStack**: インサイト収集バッチ実行基盤（TaskDef・insights-collection-sfn・Scheduler セット × 2 件・CI/CD。Phase 16-10 で実装）
- **MonitoringStack**: 監視・通知
- **AdminApiStack**（将来拡張）: 管理画面バックエンド API
- **AdminWebStack**（将来拡張）: 管理画面フロントエンド

## Git 運用ルール

- コミットメッセージは必ず**日本語**で記述する
- **push の前に必ず `git pull --rebase origin main` を挟む**（複数セッションの並行運用のため。Phase 18 で導入）
- **コミットしたら必ずその場で `git push origin main` まで行う**（すべての作業で。コミットだけで止めない）。push 忘れで本番イメージが古いまま稼働確認が失敗した事故（17-5c、2026-08-26。origin/main が 35 コミット遅れ）の再発防止
- `services/` / `shared/` に触れた push の後は、CodePipeline の完走（3 本のうち該当分が Succeeded）とタスク定義の新リビジョン登録まで確認してからステップ完了とする
  - **確認は `/goal` に任せる**（Phase 19-1 で導入）。`services/` / `shared/` を触った push の**直後に Claude が下記の定型行を（`<sha>` を実際のコミットハッシュに置換して）提示し、ユーザーがそれを打つ**。`/goal` は Claude・スキル・フックからは起動できずユーザー入力でのみ起動するため、提示までが Claude の責務。ゴール到達（または停止）を待ってからステップ完了とする

    ```
    /goal push したコミット <sha> について、触ったサービスの CodePipeline が Succeeded になり、対応するタスク定義の新リビジョンが登録されたことを aws cli の出力を貼って確認する。失敗した場合は失敗ステージとログ要約を提示して停止する（自分で修正・再 push しない）。or stop after 15 turns
    ```

## よく使うコマンド

```bash
# Python テスト実行（各サービスディレクトリ内で）
pytest

# CDK 差分確認
cd infra && cdk diff -c env=prod <StackName>

# CDK デプロイ
cd infra && cdk deploy -c env=prod <StackName>

# Docker ビルド（リポジトリルートから。shared/ を COPY するためルートをビルドコンテキストにする）
docker build -f services/<service-name>/Dockerfile -t <service-name> .
# ※ db-readiness-check のみ従来方式（サービスディレクトリ内で docker build -t db-readiness-check .）
```
