-- 2026-12-14 問題ストック補充投入(見回りの清書分 3 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-14/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A122
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの言葉と数は、日本人がよく使う遊びで結ばれている。最後の1枚は、言いかえないと出てこないぞ。「?」に入る数はいくつだ?',
        '39(ありがとう=サンキュー=3・9)',
        '{"hook":"記念日は2000以上あるらしいぞ!","hint":"耳で考えてみるんだ!","question":"カードの言葉と数は、日本人がよく使う遊びで結ばれている。最後の1枚は、言いかえないと出てこないぞ。「?」に入る数はいくつだ?","answer":"39(ありがとう=サンキュー=3・9)","explanation":"数字の語呂合わせだ。肉は2と9でニク、花は8と7でハナ、良いは4と1でヨイ。ありがとうはサンキューに言いかえて、3と9で39だ。","coach_comment":"今日も1回、サンキューを言ってみろ!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"肉=29・花=87・良い=41・ありがとう=?(カードのイラストで見せる)の「?」を問う法則発見。数字の語呂合わせで、ありがとうをサンキューに言いかえて 39。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、縦に4行「肉=29」「花=87」「良い=41」「ありがとう=?」とだけ書いてある。「?」は赤でひとまわり大きい。カードのわきに無地のマグカップと鉛筆。窓から朝日。人物と、この4行以外の文字・数字は描かない。"}',
        '類型: 数字の語呂合わせ(29=肉・87=花・41=良い・39=サンキュー。作者のいる問題ではなく、広く使われている言葉あそび)を、言葉と数の対応に置きかえた法則発見(カードの組み方と、最後だけ言いかえを挟む形は書き下ろし)。流布例: https://en.wikipedia.org/wiki/Japanese_wordplay ・ https://news.mynavi.jp/article/20240730-2974465/ (2026-12-07 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A123
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '熊・馬・鳥・鹿。この4つの動物だけが入っている、日本の「あるもの」の名前がある。犬や猫は1つも入っていない。何の名前?',
        '都道府県(熊本・群馬・鳥取・鹿児島)',
        '{"hook":"日本にクマは2種類いるらしいぞ!","hint":"動物ではなく、漢字を見ろ!","question":"熊・馬・鳥・鹿。この4つの動物だけが入っている、日本の「あるもの」の名前がある。犬や猫は1つも入っていない。何の名前?","answer":"都道府県(熊本・群馬・鳥取・鹿児島)","explanation":"動物の漢字が入る都道府県は、熊本・群馬・鳥取・鹿児島の4つだけ。47もあるのに、犬も猫も入っていないんだ。","coach_comment":"地図にも動物がかくれているぞ!","tags":["なぞなぞ","朝の一問","ひらめき"],"summary":"熊・馬・鳥・鹿の4つの動物だけが入っている日本の「あるもの」の名前を問う法則発見(カードのイラストで4字を見せる)。答えは都道府県(熊本・群馬・鳥取・鹿児島)。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、横一列に「熊・馬・鳥・鹿」とだけ書いてある。カードの上に赤い大きな「?」。カードのわきに無地のマグカップとノート。窓から朝日。人物と、この4字と「?」以外の文字・数字は描かない。"}',
        '類型: 動物の漢字が入る都道府県は群馬・鳥取・熊本・鹿児島の 4 つという事実(作者のいる問題ではない。同じ趣旨のクイズ記事が流布)を、4 つの動物から領域を当てさせる法則発見にしたもの。流布例: https://yomuno.jp/posts/143615 (2026-12-07 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C117
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '山で2人がクマに出くわした。1人が急いで運動靴にはきかえる。「むだだ、クマより速くは走れないぞ」。それでも男は落ち着いている。なぜ、はきかえた?',
        '仲間より速く走れればいいから',
        '{"hook":"クマは時速50キロで走るらしいぞ!","hint":"勝つ相手を、まちがえるな!","question":"山で2人がクマに出くわした。1人が急いで運動靴にはきかえる。「むだだ、クマより速くは走れないぞ」。それでも男は落ち着いている。なぜ、はきかえた?","answer":"仲間より速く走れればいいから","explanation":"クマに勝つ必要はない。となりの仲間より少しでも速く走れれば、追いつかれるのは自分ではなくなる。比べる相手を替えた、黒い笑い話だ。","coach_comment":"仲間は置いていくなよ。約束だ!","tags":["水平思考","夜の一問","笑い話"],"summary":"山でクマに出くわした2人のうち1人が運動靴にはきかえた。クマより速くは走れないのに、なぜはきかえたかを問う水平思考。答えは、仲間より速く走れればいいから。","illustration_scene":"夜の山道。月明かりの下、手前にしゃがんで運動靴のひもを結ぶ男と、となりで立ちつくす男。2人とも後ろ姿。足もとに脱いだ登山靴が1足。道の奥の木立のあいだに、大きなクマの黒い影が小さく見える。空に満月と星。山道は青みがかった夜の色で、人物と木の形ははっきり見分けられる。2人の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: クマに出くわした 2 人のうち 1 人が運動靴にはきかえる小話(作者不詳。英語圏で広く流布するジョークで、競争のたとえにも使われる)。流布例: https://startsat60.com/media/lifestyle/jokes/daily-joke-hike-woods-bear-shoes-outrun ・ https://wackyscouter.org/resources/Activities-Skits/Campers-and-Bears_3589 (2026-12-03 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
