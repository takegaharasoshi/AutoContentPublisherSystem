# 2026-11-29 補充(見回りの清書分): stock_items.py から review.md(人間レビュー用)と insert_quiz_stock.sql(投入用)を生成
import json
import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from content_fields import content_fields_of
from stock_items import ITEMS

BASE = __file__.rsplit("/", 1)[0]

# 昼(L3 / standard)は 16-4d(2026-08-24)で停止中のため本バッチの対象外
GROUPS = [
    ("L1", "light", "朝 7:30(morning)L1 なぞなぞ・言葉あそび / light"),
    ("L1", "deep", "夜 21:00(night)L1 とんち・水平思考・ひっかけ / deep"),
]

# content_key の採番用: quiz_type × difficulty → slot_code(V007 で導入。data-model.html セクション 4.10)
SLOT_CODES = {("L1", "light"): "morning", ("L3", "standard"): "noon", ("L1", "deep"): "night"}

# ---------- review.md ----------
lines = [
    "# 2026-11-29 問題ストック補充(見回りの清書分): 2 問の控え",
    "",
    "改修 R-4 の見回りで清書した分の控え(generate.py の派生物)。人のレビューは補充ボードの動画のカードで行う(動画 OK = 配置の承認)。",
    "手作業の週次補充(2026-11-w3)から残った余剰 OK の朝 m23・夜 n23 を仕上げた。",
    "",
    "- verify_logic.py は A105 の答えの字の画数(木 + 1 画)と C105 の全列挙(犯人が一意に C)、情景文に答えの名前がないことを検証した",
    "- 文字数上限・tags 数・出典 URL は validate.py で機械検証済み",
    "",
]

for qt, diff, title in GROUPS:
    lines.append(f"## {title}")
    lines.append("")
    for it in ITEMS:
        if it["quiz_type"] != qt or it["difficulty"] != diff:
            continue
        lines += [
            f"### {it['no']}",
            "",
            f"- **つかみ**(キャプション1行目のみ): {it['hook']}",
            f"- **ヒント**(動画3カット目の吹き出し・カウントダウンと同時表示): {it['hint']}",
            f"- **問題文**(動画に常時表示): {it['question']}",
            f"- **答え**(動画には出さずキャプションで開示): {it['answer']}",
            f"- **解説**(キャプションで開示): {it['explanation']}",
            f"- **コーチの一言**(キャプション末尾): {it['coach_comment']}",
            f"- **タグ**(記録用): {' / '.join(it['tags'])}",
            f"- **出題要旨**(記録用・重複管理の単位): {it['summary']}",
            f"- **イラストの情景**(問題文の下に配置するイラストの生成指示文): {it['illustration_scene']}",
            f"- **出典メモ**(著作権の証跡): {it['source_note']}",
            "",
        ]

lines += [
    "## 投入時の注意(今回の作業範囲外。別途G2以降で実施)",
    "",
    "- INSERT は `insert_quiz_stock.sql` を使用(set_id は `set_code='logic-training-1'` のサブクエリで解決するためローカル/Aurora 共通)",
    "- ローカルは `docker exec` + `--default-character-set=utf8mb4`(15-10 の知見)",
    "- Aurora は Data API 経由。別途投入の承認を得て実施する。",
    "- 投入前に Aurora の `quiz_items` の summary 全件を取得し、既出題との重複がないか最終確認する",
    "- 投入直後は未ビルド件数の増分を確認し、ビルド・配置後に未使用ビルド済み在庫を確認する(operation.html セクション 3)",
    "- 投入しただけでは出題候補にならない。手順 5(イラスト生成 → ビルド → 全数レビュー → S3 配置)まで完了させ `unbuilt` = 0 にする",
]

with open(f"{BASE}/review.md", "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")

# ---------- insert_quiz_stock.sql ----------


def esc(s: str) -> str:
    return s.replace("\\", "\\\\").replace("'", "''")


def next_content_key_expr(slot_code: str) -> str:
    """スロット内の既存最大連番 + 1 を適用時に解決する SQL 式を返す。

    両環境が同一の content_key 集合を持つ(投入運用の不変条件)前提で、
    ローカル / Aurora のどちらで実行しても同じ値に解決される。
    派生テーブルを挟むのは INSERT 対象と同じテーブルの参照(ERROR 1093)を避けるため。
    """
    return (
        f"(SELECT CONCAT('{slot_code}-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0'))"
        f" FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id"
        f" WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE '{slot_code}-%') t)"
    )


sql = [
    "-- 2026-11-29 問題ストック補充投入(見回りの清書分 2 問。動画 OK まで video_s3_key IS NULL で出題されない)",
    "-- 生成元: content/quiz-stock/logic-training-1/2026-11-29/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)",
    "-- set_id は set_code から解決するため両環境共通で実行できる。",
    "-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。",
    "",
]
for it in ITEMS:
    cf = content_fields_of(it)  # validate.py の実行時同等検証と同じ dict(I-033)
    cf_json = json.dumps(cf, ensure_ascii=False, separators=(",", ":"))
    slot_code = SLOT_CODES[(it["quiz_type"], it["difficulty"])]
    sql += [
        f"-- {it['no']}",
        "INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)",
        f"VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),",
        f"        {next_content_key_expr(slot_code)},",
        f"        '{it['quiz_type']}', '{it['difficulty']}',",
        f"        '{esc(it['question'])}',",
        f"        '{esc(it['answer'])}',",
        f"        '{esc(cf_json)}',",
        f"        '{esc(it['source_note'])}', 1);",
        "",
    ]

with open(f"{BASE}/insert_quiz_stock.sql", "w", encoding="utf-8") as f:
    f.write("\n".join(sql))

print(f"review.md: {len(ITEMS)} 問 / insert_quiz_stock.sql: {len(ITEMS)} INSERT 文を生成")
