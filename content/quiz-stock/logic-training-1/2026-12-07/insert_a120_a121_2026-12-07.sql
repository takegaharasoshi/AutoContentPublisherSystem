-- 2026-12-07(2 回目の見回り): 新しい清書 2 問(A120・A121)だけの投入。insert_quiz_stock.sql から切り出した
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードのひらがなと数字は、いまこの動画を見ている道具と深い関係がある。「?」に入る数字はいくつだ? 10ではないぞ。',
        '0(スマホの文字入力。わのキー=0)',
        '{"hook":"フリック入力は日本生まれらしいぞ!","hint":"文字を打つ画面を思い出せ!","question":"カードのひらがなと数字は、いまこの動画を見ている道具と深い関係がある。「?」に入る数字はいくつだ? 10ではないぞ。","answer":"0(スマホの文字入力。わのキー=0)","explanation":"スマホの文字入力で、「あ」のキーは数字に切りかえると1。「さ」は3、「は」は6、「ら」は9。「わ」のキーは0になるぞ。","coach_comment":"毎日さわる物ほど、見ていないものだ!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"あ=1・さ=3・は=6・ら=9・わ=?(カードのイラストで見せる)の「?」を問う法則発見。スマホの文字入力(電話のボタン)の並びで、わのキーは 0。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、縦に5行「あ=1」「さ=3」「は=6」「ら=9」「わ=?」とだけ書いてある。「?」は赤でひとまわり大きい。カードのわきに無地のマグカップとノート。窓から朝日。人物と、この5行以外の文字・数字は描かない。"}',
        '類型: 電話のボタン・スマホの文字入力で、数字の 1〜0 が あ・か・さ・た・な・は・ま・や・ら・わ の行に当たるという並び(事実。作者のいる問題ではない)を、ひらがなと数字の対応に置きかえた法則発見(カードの組み方は書き下ろし)。確認: https://ja.wikipedia.org/wiki/ポケベル打ち (2026-12-07 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '生きていないのに、食べさせれば大きく育つ。口も鼻もないのに、空気がないと息たえる。水を飲ませると、いなくなる。なんだ?',
        '火',
        '{"hook":"人間は100万年前から使ってるらしいぞ!","hint":"台所にも、こいつはいるぞ!","question":"生きていないのに、食べさせれば大きく育つ。口も鼻もないのに、空気がないと息たえる。水を飲ませると、いなくなる。なんだ?","answer":"火","explanation":"まきや紙をくべれば大きくなり、空気がなければ消え、水をかけても消える。生きていないのに生き物のようにふるまうもの、それが火だ。","coach_comment":"心の中のやる気は、絶やすなよ!","tags":["なぞなぞ","朝の一問","ひらめき"],"summary":"生きていないのに食べさせれば育ち、空気がないと息たえ、水を飲ませるといなくなるものを問うなぞなぞ。答えは火。","illustration_scene":"朝日が差す食卓。目だけがあって口も鼻もない、紫色の丸いふしぎな生き物が3体、左から小・中・大の順に並ぶ。同じ生き物が育っていく様子。それぞれの前に皿があり、右へ行くほど空の皿が高く積み重なる。左から白い手袋の手がパンをさし出している。テーブルのはしに水の入ったコップ。生き物の上に大きな「?」。人物の顔と、「?」以外の文字・数字は描かない。"}',
        '類型: 「生きていないのに育つ・空気が要る・水でいなくなる」と手がかりを重ねるなぞなぞ(作者不詳。英語圏で広く流布。言葉あそびではなく、日本語に書き下ろしても成り立つ)。流布例: https://www.riddles.com/post/66/fire-riddles (2026-12-07 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
