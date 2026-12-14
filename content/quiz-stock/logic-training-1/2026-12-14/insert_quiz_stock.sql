-- 2026-12-14 問題ストック補充投入(見回りの清書分 5 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-14/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A122
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの言葉と数はある法則で繋がっている。「?」に入る数はいくつだ?',
        '39(ありがとう=サンキュー=3・9)',
        '{"hook":"記念日は2000以上あるらしいぞ!","hint":"耳で考えてみるんだ!","question":"カードの言葉と数はある法則で繋がっている。「?」に入る数はいくつだ?","answer":"39(ありがとう=サンキュー=3・9)","explanation":"数字の語呂合わせだ。肉は2と9でニク、花は8と7でハナ、良いは4と1でヨイ。ありがとうはサンキューに言いかえて、3と9で39だ。","coach_comment":"今日も1回、サンキューを言ってみろ!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"肉=29・花=87・良い=41・ありがとう=?(カードのイラストで見せる)の「?」を問う法則発見。数字の語呂合わせで、ありがとうをサンキューに言いかえて 39。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、縦に4行「肉=29」「花=87」「良い=41」「ありがとう=?」とだけ書いてある。「?」は赤でひとまわり大きい。カードのわきに無地のマグカップと鉛筆。窓から朝日。人物と、この4行以外の文字・数字は描かない。"}',
        '類型: 数字の語呂合わせ(29=肉・87=花・41=良い・39=サンキュー。作者のいる問題ではなく、広く使われている言葉あそび)を、言葉と数の対応に置きかえた法則発見(カードの組み方と、最後だけ言いかえを挟む形は書き下ろし)。流布例: https://en.wikipedia.org/wiki/Japanese_wordplay ・ https://news.mynavi.jp/article/20240730-2974465/ (2026-12-07 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A123
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'この4つの動物に共通している日本の「あるもの」がある。それは何? 犬や猫にはそれがないぞ!',
        '名前の入った都道府県(熊本・群馬・鳥取・鹿児島)',
        '{"hook":"日本にクマは2種類いるらしいぞ!","hint":"絵ではなく、字で考えてみろ!","question":"この4つの動物に共通している日本の「あるもの」がある。それは何? 犬や猫にはそれがないぞ!","answer":"名前の入った都道府県(熊本・群馬・鳥取・鹿児島)","explanation":"熊本・群馬・鳥取・鹿児島。4匹には、自分の名前の漢字が入った都道府県がある。47もあるのに、犬や猫の字が入るところは1つもないんだ。","coach_comment":"地図にも動物がかくれているぞ!","tags":["なぞなぞ","朝の一問","ひらめき"],"summary":"クマ・ウマ・鳥・シカの4つの動物(イラストで見せる)に共通する日本の「あるもの」を問う法則発見。答えは名前の漢字が入った都道府県(熊本・群馬・鳥取・鹿児島)。","illustration_scene":"朝日がのぼる草原。左から、クマ、ウマ、小鳥、シカが横一列に並んで立っている。4匹は同じくらいの大きさで、ひと目で見分けられる。小鳥は切り株の上にとまっている。4匹の上に赤い大きな「?」。奥に朝日と、なだらかな丘。この4匹以外の動物と人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 動物の漢字が入る都道府県は群馬・鳥取・熊本・鹿児島の 4 つという事実(作者のいる問題ではない。同じ趣旨のクイズ記事が流布)を、4 つの動物から領域を当てさせる法則発見にしたもの。流布例: https://yomuno.jp/posts/143615 (2026-12-07 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C117
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '山で2人がクマに出くわした。1人が急いで運動靴にはきかえる。「むだだ、クマより速くは走れないぞ」。それでも男は落ち着いている。なぜ、はきかえた?',
        '仲間より速く走れればいいから',
        '{"hook":"クマは時速50キロで走るらしいぞ!","hint":"足の速さは、比べるものだ!","question":"山で2人がクマに出くわした。1人が急いで運動靴にはきかえる。「むだだ、クマより速くは走れないぞ」。それでも男は落ち着いている。なぜ、はきかえた?","answer":"仲間より速く走れればいいから","explanation":"クマに勝つ必要はない。となりの仲間より少しでも速く走れれば、追いつかれるのは自分ではなくなる。比べる相手を替えた、黒い笑い話だ。","coach_comment":"仲間は置いていくなよ。約束だ!","tags":["水平思考","夜の一問","笑い話"],"summary":"山でクマに出くわした2人のうち1人が運動靴にはきかえた。クマより速くは走れないのに、なぜはきかえたかを問う水平思考。答えは、仲間より速く走れればいいから。","illustration_scene":"夜の山の中の、アスファルトの峠道。白い線とガードレール。月明かりの下、手前にしゃがんで運動靴のひもを結ぶ男と、となりで立ちつくす男。2人とも後ろ姿。立つ男はごつごつした重い登山靴。しゃがむ男のわきにも、脱いだごつごつした登山靴が1足。少し先の道の真ん中に、大きなクマがはっきり見える。道は青みがかった夜の色で、人物の形ははっきり見える。2人の上に大きな「?」。顔と、「?」以外の文字・数字は描かない。"}',
        '類型: クマに出くわした 2 人のうち 1 人が運動靴にはきかえる小話(作者不詳。英語圏で広く流布するジョークで、競争のたとえにも使われる)。流布例: https://startsat60.com/media/lifestyle/jokes/daily-joke-hike-woods-bear-shoes-outrun ・ https://wackyscouter.org/resources/Activities-Skits/Campers-and-Bears_3589 (2026-12-03 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C118
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '門に大きく「犬に注意」の札。出てきたのは、手のひらに乗るほどの子犬で、ほえもかみもしない。「何に注意するんです?」。主人は札を出したわけを答えた。何と言った?',
        '「踏まれないように出している」',
        '{"hook":"犬の鼻は人の100万倍きくらしいぞ!","hint":"危ないのは、だれのほうだ?","question":"門に大きく「犬に注意」の札。出てきたのは、手のひらに乗るほどの子犬で、ほえもかみもしない。「何に注意するんです?」。主人は札を出したわけを答えた。何と言った?","answer":"「踏まれないように出している」","explanation":"札は客を守るためではなく、子犬を守るためのもの。小さすぎて、足もとにいても気づかれない。踏まないように注意してくれ、という意味だったわけだ。","coach_comment":"小さな相手ほど、よく見てやれ!","tags":["水平思考","夜の一問","笑い話"],"summary":"門に「犬に注意」の札があるのに、出てきたのはおとなしい小さな子犬。主人が札を出したわけを問う水平思考。答えは、子犬が踏まれないように。","illustration_scene":"夜の家の門。門柱の明かりがともっている。門に白い札がかかり、黒い太い字で大きく「犬に注意」とだけ書いてある。門の足もとに、手のひらに乗るほど小さな子犬が1匹、ちょこんと座っている。手前に、門の前に立つ客のひざから下だけが見える。空に三日月。子犬の上に大きな「?」。人物の顔は描かない。札の4字と「?」以外の文字・数字は描かない。"}',
        '類型: 「犬に注意」の札を出した家の犬がおとなしく、札は犬を人の足から守るためだったという小話(作者不詳。英語圏で広く流布する看板のジョーク。流布している形は老犬に客がつまずく話で、子犬にしたのは書き下ろしの言いかえ)。流布例: https://www.biblestudytools.com/pastor-resources/illustrations/illustration-dangers-11649397.html ・ https://startsat60.com/media/lifestyle/jokes/stranger-noticed-warning-sign-dog-joke (2026-12-03 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C119
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '2人の木こりが、1日で切った木の数を競った。1人は休まず切り続け、もう1人は1時間ごとに腰を下ろした。勝ったのは休んだ男だ。休むたびに何をしていた?',
        '斧をといでいた',
        '{"hook":"日本の国土の3分の2は森らしいぞ!","hint":"休むのも、仕事のうちだ!","question":"2人の木こりが、1日で切った木の数を競った。1人は休まず切り続け、もう1人は1時間ごとに腰を下ろした。勝ったのは休んだ男だ。休むたびに何をしていた?","answer":"斧をといでいた","explanation":"休むたびに、斧をといでいた。切れ味の落ちた斧で休まず切るより、よく切れる斧で切るほうが速い。休みは、次に進むための準備だったわけだ。","coach_comment":"がんばる前に、道具を整えろ!","tags":["水平思考","夜の一問","たとえ話"],"summary":"2人の木こりが1日で切った木の数を競い、休まず切り続けた男より、1時間ごとに休んだ男が勝った。休むたびに何をしていたかを問う水平思考。答えは、斧をといでいた。","illustration_scene":"夕暮れの森。手前の切り株に腰かけて休む木こりの後ろ姿。ひざの上に斧を横にして置いている。わきに、切った丸太が高く積んである。奥では、もう1人の木こりが斧をふり上げて木を切り続けている(後ろ姿)。そちらの丸太の山は低い。空は夕焼け。休む木こりの上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 2 人の木こりが競争し、休んでいるように見えたほうが休みのたびに斧をといでいて勝つというたとえ話(作者不詳。英語圏で古い話として流布)。流布例: https://www.velaction.com/?p=33376 (2026-12-14 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
