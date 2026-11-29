-- 2026-11-29 問題ストック補充投入(見回りの清書分 2 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-29/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A105
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '漢字の「木」に、1画だけ書き足してできる漢字はいくつ思いつく? 4つ見つけたら合格だ。',
        '本・末・未・札 など',
        '{"hook":"小1で習う字が化けるぞ!","hint":"上にも下にも右にも足せ!","question":"漢字の「木」に、1画だけ書き足してできる漢字はいくつ思いつく? 4つ見つけたら合格だ。","answer":"本・末・未・札 など","explanation":"下に横線で「本」、上に長い横線で「末」、短い横線で「未」、右に1画で「札」。のぎへんの形の「禾」も正解だぞ。","coach_comment":"たった一画で別人になれるぞ!","tags":["なぞなぞ","朝の一問","漢字パズル"],"summary":"漢字の「木」に 1 画だけ書き足してできる漢字を 4 つ探す漢字パズル。答えは本・末・未・札など(禾も正解)。","illustration_scene":"朝日が差し込む教室。黒板の中央に白いチョークで大きく、漢字の「木」の1文字だけが書いてある。その右どなりに黄色いチョークで大きな「?」。黒板の前の教卓の上に、白いチョークと黒板消し。窓から朝日、窓辺に鉢植えの花。人物と、「木」「?」以外の文字・数字は描かない。"}',
        '類型: 漢字の画足しの定番(木に一画。作者不詳)。流布例: https://jinshirakuma.hatenablog.com/entry/2025/12/07/001049 (2026-10-25 に直接開いて確認)。要注意: 確認できたのは1ドメインのみ。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C105
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '花びんを割ったのは4人のうち1人。A「Bだ」B「Dだ」C「ぼくじゃない」D「Bはうそをついている」。本当のことを言ったのは1人だけ。犯人は?',
        'C(本当を言ったのはDだけ)',
        '{"hook":"正直者は1人だけだ!","hint":"犯人を1人ずつ仮定しろ!","question":"花びんを割ったのは4人のうち1人。A「Bだ」B「Dだ」C「ぼくじゃない」D「Bはうそをついている」。本当のことを言ったのは1人だけ。犯人は?","answer":"C(本当を言ったのはDだけ)","explanation":"犯人を1人ずつ仮定する。AかDが犯人なら本当は2人、Bなら3人になる。Cが犯人のときだけ、本当を言ったのはDの1人になる。","coach_comment":"仮定して確かめる。それが推理だ!","tags":["論理パズル","夜の一問","推理"],"summary":"花びんを割った 1 人を 4 人の発言(A「Bだ」B「Dだ」C「ぼくじゃない」D「Bはうそ」)から問う。本当は 1 人だけ。全列挙で犯人は C(本当は D だけ)。","illustration_scene":"夜の洋間。ランプの明かりの下、手前の床に割れた花びんのかけらと花が散らばる。その奥に、色ちがいの服の子ども4人が後ろ姿で横一列に等しい間をあけて並び、背中に左から大きく「A」「B」「C」「D」。4人とも両手を体の横に下ろした同じ姿勢で立つ。窓に三日月。4人の上に大きな「?」。顔は描かない。「A」「B」「C」「D」「?」以外の文字は描かない。"}',
        '類型: 4 人の発言のうち本当が 1 つだけの条件から犯人を決める論理パズル(作者不詳。型は各所に流布)。流布例: https://undergroundmathematics.org/counting-and-binomials/r5344 ・ https://geekdad.com/2009/08/geekdad-puzzle-of-the-week-the-case-of-the-shattered-window-solution/ (2026-11-19 に直接開いて確認)。この発言の組は 2011 年のオックスフォード大の入試問題にも使われている(問いは別)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
