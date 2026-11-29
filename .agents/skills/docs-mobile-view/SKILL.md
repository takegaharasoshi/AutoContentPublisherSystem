---
name: docs-mobile-view
description: 設計書(docs/)をスマホ・外出先から閲覧できるようにする。WSL で HTTP サーバーを起動し Windows の tailscale serve で tailnet 内に公開する手順・URL の調べ方・停止・トラブルシュート。「スマホで設計書を見たい」「外出先から docs を見たい」「昨日のあれをスマホで開けるようにして」等で使う。
---
> **Claude Code 専用(Codex は起動しない)**。Codex 直接セッションの対象スキルは idea / issue の 2 本(Phase 23-2。quiz-stock-replenish は 2026-11-30 に対象から外した・AGENTS.md「直接セッションのルール」)。

# 設計書のスマホ閲覧スキル(docs-mobile-view)

`docs/` 配下の HTML 設計書を、同じ Tailscale アカウントのスマホから閲覧できるようにする。
実体は 2 ファイルのツールで、**通常はコマンド 1 本で終わる**。

- `tools/serve-docs.sh` — 起動・停止・状態確認(`start` / `stop` / `status` / `restart`)
- `tools/docs_server.py` — 配信サーバー本体(`docs/` をルートに配信。`.md` は `text/plain` で返しブラウザ上で読めるようにする)

## 1. 通常の依頼(「スマホで見たい」)

```bash
./tools/serve-docs.sh start
```

出力される URL をそのままユーザーに伝える(既定ポート 8765)。

```
http://takegaharapc:8765/            ← MagicDNS の短い名前
http://takegaharapc.tailc2aa8e.ts.net:8765/
```

トップは `docs/index.html`(設計書体系ガイド)で、そこからインフラ/アプリ設計書へリンクで辿れる。
スクリプトは冪等なので、既に動いていても `start` を再実行してよい。

### 1.1 自動起動(2026-11-12 導入)

WSL の再起動でサーバーが落ちる事象(10/29・11/7・11/11)への対策として、**Windows のタスク スケジューラ「ACPS docs autostart」**
(ユーザー権限・ログオン時 + 10 分おき)が `conhost.exe --headless wsl.exe -d Ubuntu-20.04 --exec /bin/bash tools/serve-docs-autostart.sh` を起動する。
スクリプトは flock で 1 つだけ常駐し、5 分おきに 4 ポート(2.5 節の一覧。正はスクリプト内の `INSTANCES`)を見て、止まったものだけ `serve-docs.sh start` で起動し直す。
常駐中は wsl.exe のセッションが残るので WSL がアイドルで自動停止しない。WSL が再起動しても、最長 10 分で戻る。
(`/etc/wsl.conf` の `[boot] command` は sudo にパスワードが要るため使っていない)

- 「配信されてる?」と聞かれたら、まず `tail /tmp/acps-docs-autostart.log`(開始・終了・起動し直しを記録)と `pgrep -af '^/bin/bash .*/tools/serve-docs-autostart.sh$'` で見張り役が動いているかを見る。見張り役が居ないのにタスクの結果が 0 のままなら、ロックを握ったままのプロセスを疑う(2026-11-19 にサーバーがロックの fd を受け継いでいて再起動できなかった。修正済み)
- すぐ戻したいときは `schtasks.exe /Run /TN "ACPS docs autostart"`(`/mnt/c` で実行)。手で `start` しても競合しない
- **ポートを増減したら `tools/serve-docs-autostart.sh` の `INSTANCES` も直す**。直さないと、`stop` したポートが見張り役に起動し直される
- 自動起動をやめるときは `schtasks.exe /Delete /TN "ACPS docs autostart" /F` → `pkill -f '^/bin/bash .*/tools/serve-docs-autostart.sh$'`(パターンを先頭一致にしないと、コマンドを包むシェル自身も止めてしまう)

## 2. 仕組み(トラブル時の切り分けに必要)

WSL は NAT で独自の IP を持つため、Windows の Tailscale IP から WSL のサーバーは直接見えない。そこで 2 段構成:

1. WSL: `docs_server.py` が **127.0.0.1:8765 のみ**に bind(LAN には出さない)
2. Windows: `tailscale serve --http=8765 http://127.0.0.1:8765` が tailnet からの接続を Windows の localhost へプロキシ → WSL の localhost 転送で 1 に届く

切り分けの順序 —

| 症状 | 確認 |
|---|---|
| スマホで開けない | `./tools/serve-docs.sh status` で HTTP サーバー稼働 + `tailscale serve` 設定の両方を見る |
| 1 が死んでいる | PC 再起動後は WSL 側だけ落ちる(`tailscale serve` の設定は Windows 側に永続化される)。`start` で復帰 |
| 2 だけ消えている | `tailscale serve status` が空。`start` で再設定 |
| `tailscale status` が「Tailscale is starting」のまま・`start` が `unexpected state: NoState` | Windows の GUI(`tailscale-ipn.exe`)が起動していない(PC 再起動後に 2026-10-02〜10-08 で 5 回発生。サービス `tailscaled` は RUNNING でもこうなる。serve 設定も消える)。下記の手順で GUI を起動 → 接続を待つ → 全ポートで `start` をやり直す。再発防止として 2026-10-08 に **Unattended Mode を有効化**(`tailscale set --unattended`。`tailscale debug prefs` で `"ForceDaemon": true`。GUI が落ちても・ログオフしても接続を維持する)+ スタートアップフォルダーへ `Tailscale.lnk`(→ `tailscale-ipn.exe`)を設置済み。PC は再起動していなかった(画面オフ 1 分でモダンスタンバイに出入りしていた)ので、GUI の消失はスタンバイ復帰かログオフ時と推定・原因は未特定。再発したらまず `ForceDaemon` が true のままかを見る |
| サーバーは生きているのに届かない | Windows から `/mnt/c/Windows/System32/curl.exe -s -o NUL -w "%{http_code}\n" http://localhost:8765/index.html` で 1 の生死、続けて `http://<tailscale名>:8765/index.html` で 2 の生死を確認して層を特定する |
| スマホ側 | Tailscale アプリが接続中か、同じアカウント(`tailscale status` にスマホが並んでいるか)を確認 |

Windows 側 Tailscale CLI: `/mnt/c/Program Files/Tailscale/tailscale.exe`(WSL からそのまま実行できる。管理者権限は不要)。

GUI が落ちているときの復旧(`tasklist.exe | grep -i tailscale-ipn` が空なら該当):

```bash
# 1. GUI を起動する。cmd.exe の start は WSL 側に終わらないプロセスを残すため、必ず Bash の run_in_background で起動する
cd /mnt/c && /mnt/c/Windows/System32/cmd.exe /c start "" "C:\Program Files\Tailscale\tailscale-ipn.exe"
# 2. 接続を待つ(自機が 100.x の IP 付きで並べば OK。通常 10〜30 秒)
T="/mnt/c/Program Files/Tailscale/tailscale.exe"; timeout 90 bash -c "until \"$T\" status 2>&1 | grep -q '^100\..*takegaharapc'; do sleep 5; done"
# 3. 使用中の全ポートで start をやり直す(serve 設定が消えているため。ポートと配信ルートは 2.5 の一覧)
```

残った WSL 側のプロセス(`ps aux | grep "cmd.exe /c start"`)は kill してよい。GUI(`tailscale-ipn.exe`)は Windows 側の別プロセスなので巻き込まれない(2026-10-05 確認)。

## 2.5 レビュー HTML をスマホで見る(`content/` 配下)

`content/**/work/review.html` 等の**レビュー資材は docs 配信を止めずに別ポートで出す**(`serve-docs.sh` は
`DOCS_ROOT` + `DOCS_PORT` の上書きに対応済み。配信ルートは増やさない)。使用中のポート: 8765 = `docs/`、
8766 = `content/video-build/logic-training-1/work`、8767 = `content/umigame-stock/umigame-soup-1/batch-01`、8768 = `content/video-build/umigame-soup-1/work`（21-5a の動画レビュー）。
動画（MP4）は `docs_server.py` が単一 Range 要求に 206 で応えるので iPhone の Safari でも再生できる（2026-09-24 に対応。それ以前は 200 の全量返しで iOS が再生しなかった）。

```bash
DOCS_PORT=8767 DOCS_ROOT="$PWD/content/umigame-stock/umigame-soup-1/batch-01" tools/serve-docs.sh start
# → http://takegaharapc:8767/work/review.html （ルート / はディレクトリ一覧。STATUS.md も text/plain で読める）
```

- **配信ルートはバッチディレクトリにする**(`work/` 単体にしない)。レビュー中に `STATUS.md`(申し送り)・`research.md` を
  同じポートで開けるため
- サーバーはリクエストごとにディスクを読むので、`review_sheet.py` で再生成した内容は**リロードだけで反映される**
- **スタイル・スクリプトが古いまま見える場合はブラウザーのキャッシュ**。`docs_server.py` は 2026-09-21 から
  `Cache-Control: no-store` を返すが、**それ以前にキャッシュされた `style.css` は残る**ため、
  サーバーを再起動(`stop` → `start`)したうえで端末側を再読み込みする。直らなければ端末のキャッシュを消す
  (課題・アイデア一覧では、狭い幅で表のままなら `docs-cards.js` が警告を出す)
- 停止・状態確認も同じ環境変数を付ける(`DOCS_PORT=8767 tools/serve-docs.sh stop`)
- レビュー HTML 自体は**スマホ縦持ちを既定にした 1 カラム**で書く(表を使わない・ダークモード対応・タップ領域 44px 以上)。
  参照実装は `content/umigame-stock/umigame-soup-1/batch-01/review_sheet.py` の `REVIEW_CSS` / `write_review`

## 3. 停止

```bash
./tools/serve-docs.sh stop
```

HTTP サーバーを止め、`tailscale serve` の公開設定も解除する。
外出が終わったら止める運用でよいが、**tailnet 内限定公開なので付けっぱなしでも外部からは見えない**。

## 4. 制約・禁止事項

- **Funnel(`tailscale funnel`)は使わない**。インターネット全体に設計書が公開される。ユーザーが明示的に求めた場合のみ、リスクを説明した上で検討する
- 外出先から見るには**自宅 PC が起動していて WSL とサーバーが動いている**必要がある。スリープすると切れる
- ポートを変えたい場合は `DOCS_PORT=9000 ./tools/serve-docs.sh start`(stop / status も同じ環境変数を付ける)
- 既定の配信対象は `docs/` のみ。`content/` の動画やレビュー HTML はセクション 2.5 の別ポート方式で出す(`docs_server.py` の配信ルートは増やさない)
