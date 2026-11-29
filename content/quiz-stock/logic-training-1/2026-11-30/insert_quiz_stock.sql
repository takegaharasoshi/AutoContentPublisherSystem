-- 2026-11-30 問題ストック補充投入(見回りの清書分 2 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-30/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- C106
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '床に鉛筆を1本置く。子どもでも楽にまたげる細さだ。なのに、どんな運動選手にもまたげない置き方がある。固定もしないし、物もかぶせない。どこに置く?',
        '壁ぎわにぴったり置く(部屋のすみも正解)',
        '{"hook":"鉛筆1本がまたげないぞ!","hint":"またいだ足の着地点を考えろ!","question":"床に鉛筆を1本置く。子どもでも楽にまたげる細さだ。なのに、どんな運動選手にもまたげない置き方がある。固定もしないし、物もかぶせない。どこに置く?","answer":"壁ぎわにぴったり置く(部屋のすみも正解)","explanation":"またぐには、向こう側に足を下ろす場所が要る。壁ぎわにぴったり置けば、向こう側は壁だ。どんな選手でも、足を下ろせないからまたげない。","coach_comment":"体より先に、頭を使え!","tags":["水平思考","夜の一問","ひらめき"],"summary":"床に置いた鉛筆 1 本を、固定せず物もかぶせずに、どんな運動選手にもまたげなくする置き場所を問う水平思考。答えは壁ぎわ(部屋のすみも正解)。","illustration_scene":"夜の、がらんとした広い部屋。板の床の真ん中に、黄色い鉛筆が1本だけ横向きに置いてある。その手前に、運動着のハードル選手が後ろ姿で立ち、片足を高く上げて、鉛筆をまたごうとしている。天井の明かりが床をまるく照らす。窓に三日月。鉛筆の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: またぐ先の空間がない場所へ置いて不可能にする水平思考(作者不詳。本を床に置く形で流布)。流布例: https://www.neatorama.com/2013/05/07/Brainteaser-Book-on-the-Floor ・ https://www.churchofjesuschrist.org/study/friend/1974/09/fun-n-friendsy/riddles?lang=eng (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C107
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        'レストランで客が店員に言った。「このスープを一口飲んでみてくれ」。味も温度も量も問題なく、虫も入っていない。客は何を伝えたかった?',
        'スプーンが付いていない',
        '{"hook":"一口飲めば分かるぞ!","hint":"店員になりきって飲んでみろ!","question":"レストランで客が店員に言った。「このスープを一口飲んでみてくれ」。味も温度も量も問題なく、虫も入っていない。客は何を伝えたかった?","answer":"スプーンが付いていない","explanation":"店員が飲もうとすると、スプーンがないことに気づく。客は文句を言うかわりに、相手に自分で気づかせたわけだ。スープは手では飲めないからな。","coach_comment":"伝え方ひとつで、角は立たんぞ!","tags":["水平思考","夜の一問","発想転換"],"summary":"レストランで客が店員に「このスープを一口飲んでみてくれ」と言った理由を問う水平思考。味・温度・量・虫は問題なし。答えはスプーンが付いていない。","illustration_scene":"夜のレストラン。白いクロスのテーブルに、湯気の立つスープ皿が1つ。席についた客が後ろ姿で、片手で皿を指さしている。そのそばに、黒いベストの店員が後ろ姿で立ち、首をかしげている。テーブルの上は、皿のほかに花びんの花とキャンドルだけ。窓の外に夜景。皿の上に大きな「?」。顔は描かない。「?」以外の文字は描かない。"}',
        '類型: 「飲んでみてくれ」と頼んで、飲む道具がないことに気づかせるレストランの定番の小話を問いの形にしたもの(作者不詳)。流布例: https://barrypopik.com/blog/waiter_taste_the_soup ・ https://aish.com/?p=10738 (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
