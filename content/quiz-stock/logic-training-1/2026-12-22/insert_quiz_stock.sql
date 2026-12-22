-- 2026-12-22 問題ストック補充投入(見回りの清書分 3 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-22/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A129
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'ここにいる全員が、早くぬけ出したいと思っている。そう思う仲間が増えれば増えるほど、だれもぬけ出せなくなる。なんだ?',
        '渋滞(行列・満員電車でも正解)',
        '{"hook":"アリは、これに困らないらしいぞ!","hint":"じゃまをしているのは、自分たちだぞ!","question":"ここにいる全員が、早くぬけ出したいと思っている。そう思う仲間が増えれば増えるほど、だれもぬけ出せなくなる。なんだ?","answer":"渋滞(行列・満員電車でも正解)","explanation":"みんなが早く進みたくて、同じ道に車が集まる。集まるほど道はつまり、だれも進めない。ぬけ出したい人が増えるほど、ぬけ出せなくなるわけだ。","coach_comment":"あせるな! 深呼吸して、一歩ずつだ!","tags":["なぞなぞ","朝の一問","あべこべ"],"summary":"全員が早くぬけ出したいと思っているのに、そう思う仲間が増えるほどだれもぬけ出せなくなるものを問うなぞなぞ。答えは渋滞(行列・満員電車でも正解)。","illustration_scene":"朝日が差す草の野原。丸みのある大きな灰色の無地の重りが、どっしりとのっている。重りの下から、うつぶせの人が3人、横にならんで上半身だけ出ている。3人とも両手で草をつかみ、汗を飛ばし、前へはい出ようともがく元気でコミカルな姿。頭は後ろ頭だけが見え、顔は描かない。重りの上に大きな「?」。まわりは草と空だけ。「?」以外の文字・数字は描かない。"}',
        '類型: あべこべを言うなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは言葉の意味(道が通せる量をこえる車が集まると起きる、のろのろの車の列であること): https://ja.wikipedia.org/wiki/渋滞 (2026-12-20 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C124
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '工場の汽笛係は毎朝、時計屋の大時計に時計を合わせ、正午に汽笛を鳴らす。町じゅうが汽笛で時計を合わせる。こわれた時計はないのに、町の時刻はずれていく。なぜ?',
        '時計屋も、汽笛で大時計を合わせていた',
        '{"hook":"昔の東京は大砲で正午を知らせたらしいぞ!","hint":"「町じゅう」の顔ぶれを数えてみろ!","question":"工場の汽笛係は毎朝、時計屋の大時計に時計を合わせ、正午に汽笛を鳴らす。町じゅうが汽笛で時計を合わせる。こわれた時計はないのに、町の時刻はずれていく。なぜ?","answer":"時計屋も、汽笛で大時計を合わせていた","explanation":"汽笛係は大時計を、時計屋は汽笛を信じていた。たがいに相手が頼りで、正しい時刻を知る人がいない。小さなずれが、直されないまま積もっていくのだ。","coach_comment":"うのみにするな、もとをたどれ!","tags":["水平思考","夜の一問","堂々めぐり"],"summary":"工場の汽笛係が時計屋の大時計に時計を合わせ、町じゅうが汽笛で時計を合わせる町で、時刻がずれていく理由を問う。答えは、時計屋も汽笛で大時計を合わせていたから。","illustration_scene":"夜の町。左に時計屋、その屋根の上に町でいちばん高い石の時計台。巨大な丸い大時計が1つ、文字盤は明るい白の無地で、黒い針が2本だけ。右に、屋根の筒から白い湯気をふき出す大きな工場。あいだと奥には、窓にあかりのともる低い家が何軒もびっしり建ちならぶ。家はどれも時計台よりずっと低い。手前は石だたみの通り。中央の夜空に大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 水平思考(たがいに相手を当てにする堂々めぐり。英語圏の小話として流布)。流布例: https://boards.straightdope.com/t/noon-whistle/700659 (2026-12-21 に開いて確認。正午の汽笛を鳴らす男は時計店の時計に合わせ、店主は正午の汽笛で店の時計を合わせていた、という話の紹介)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C125
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        'だれにでも効く眠り薬を、同じ量ずつ入れた冷たいお茶が2杯。一気に飲みほした男は最後まで平気で、ゆっくり飲みほした男は薬で眠った。底に沈んだ薬はなかった。なぜ?',
        '薬は氷の中。一気に飲むと、まだとけていない',
        '{"hook":"早飲みが身を助けることもあるぞ!","hint":"ゆっくり飲む間に、何かが変わるぞ!","question":"だれにでも効く眠り薬を、同じ量ずつ入れた冷たいお茶が2杯。一気に飲みほした男は最後まで平気で、ゆっくり飲みほした男は薬で眠った。底に沈んだ薬はなかった。なぜ?","answer":"薬は氷の中。一気に飲むと、まだとけていない","explanation":"一気に飲んだ男のときは、氷がまだとけていなかった。ゆっくり飲んだ男のお茶には、とけた氷から眠り薬が少しずつまざっていったのだ。","coach_comment":"冷たさの正体まで、考えぬけ!","tags":["水平思考","夜の一問","時間の差"],"summary":"同じ眠り薬が入った冷たいお茶2杯で、一気に飲んだ男は平気、ゆっくり飲んだ男だけ眠った。その理由を問う水平思考。答えは、薬が氷の中にあり、とける前に飲みほしたから。","illustration_scene":"夜の喫茶店。手前の木のテーブルに、中の見えない銀色の金属のコップが2つ、間をあけてならぶ。真横から見た高さで、コップのふちの中は見えない。奥のいすに、背もたれによりかかって眠る男の後ろ姿。窓の外は夜の町。天井のランプがあたたかく照らす。コップの上の空間に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 水平思考(英語圏の定番。毒を眠り薬に書きかえた)。流布例: https://scratch.mit.edu/discuss/post/149645 (2026-12-22 に開いて確認。同じ飲み物を早く飲んだ人は助かり、ゆっくり飲んだ人が死んだ、という問題と「氷に毒」の答え)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
