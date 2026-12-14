-- 2026-12-14(4 回目の見回り・夜): 新しい清書 2 問(C118・C119)だけの投入。insert_quiz_stock.sql から切り出した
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
