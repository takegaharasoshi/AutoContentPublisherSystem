-- 2026-11-30 見回り 6 回目の清書分 C110・C111 だけの投入 SQL(C106〜C109・A109 は投入済み)
-- C110
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '数百人が受ける試験。時間を過ぎた学生の答案を、教授は受け取らない。学生「私がだれか知っていますか」教授「知らん」。学生はどうやって答案を出した?',
        '答案の山の途中に差し込んで立ち去った',
        '{"hook":"時間切れでも出せたぞ!","hint":"教授の手元をよく見ろ!","question":"数百人が受ける試験。時間を過ぎた学生の答案を、教授は受け取らない。学生「私がだれか知っていますか」教授「知らん」。学生はどうやって答案を出した?","answer":"答案の山の途中に差し込んで立ち去った","explanation":"教授は学生の顔も名前も知らない。集めた答案の山の途中に自分の1枚を差し込めば、どれが遅れた答案か、もうだれにも分からないわけだ。","coach_comment":"まねはするなよ!時間は守れ!","tags":["水平思考","夜の一問","発想転換"],"summary":"数百人の試験で時間切れの答案を受け取らない教授に、学生が「私がだれか知っているか」と確かめてから答案を出した方法を問う水平思考。答えは答案の山の途中に差し込む。","illustration_scene":"夜の大きな階段教室。教壇のわきに、答案の束をわきに抱えた教授が後ろ姿で立ち、片手を前に出して断っている。その前に、答案を1枚手にした学生が後ろ姿で立つ。うしろには空になった机の列。天井の明かりと、窓の外に三日月。学生の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 「私がだれか知っているか」と確かめてから、集め終わった答案にまぎれ込ませる大学の都市伝説風の小話を問いの形にしたもの(作者不詳)。流布例: https://www.et.byu.edu/~tom/jokes/Final_Exam.html ・ https://math.huji.ac.il/hart/humor/exams.html (2026-11-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C111
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '学校のトイレの鏡に、口紅でキスの跡をつけるいたずらが流行した。校長は生徒たちの前で、用務員に鏡を1回ふかせただけで、ぴたりと止めた。どうふいた?',
        '便器の水にモップをひたしてふいた',
        '{"hook":"叱らずにぴたりと止めたぞ!","hint":"ふいた道具に注目だ!","question":"学校のトイレの鏡に、口紅でキスの跡をつけるいたずらが流行した。校長は生徒たちの前で、用務員に鏡を1回ふかせただけで、ぴたりと止めた。どうふいた?","answer":"便器の水にモップをひたしてふいた","explanation":"用務員はモップを便器の水にひたして、鏡をふいて見せた。その鏡に口をつけたい生徒は、もういない。叱るより、見せるほうが効くわけだ。","coach_comment":"人を動かすのは、説教より工夫だ!","tags":["水平思考","夜の一問","発想転換"],"summary":"学校のトイレの鏡に口紅でキスの跡をつけるいたずらを、校長が用務員に鏡を 1 回ふかせただけで止めた方法を問う水平思考。答えは便器の水にひたしたモップでふいた。","illustration_scene":"夜の学校の洗面所。壁の大きな鏡に、赤い口紅のキスの跡がたくさん付いている。鏡の前に、制服の生徒が3人、後ろ姿で並んで立つ。鏡は白く光っていて、天井の明かりだけが映る。鏡の下に洗面台と蛇口が並ぶ。小さな窓に三日月。鏡の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 叱る代わりに、鏡が何でふかれているかを目の前で見せていたずらを止める都市伝説風の小話を問いの形にしたもの(作者不詳)。流布例: https://freeology.com/teacher-humor/lipstick-on-the-mirror/ ・ https://reliabilityweb.com/amp/lipstick-in-school-2656030848 (2026-11-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
