-- 2026-11-30 問題ストック補充投入(見回りの清書分 2 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-30/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- C106
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '長さも太さもふつうの鉛筆を1本、床に置く。子どもでも楽にまたげるのに、どんな運動選手にもまたげない置き方がある。固定もせず、物もかぶせない。どこに置く?',
        '壁ぎわにぴったり置く(部屋のすみも正解)',
        '{"hook":"鉛筆1本がまたげないぞ!","hint":"またいだ足の着地点を考えろ!","question":"長さも太さもふつうの鉛筆を1本、床に置く。子どもでも楽にまたげるのに、どんな運動選手にもまたげない置き方がある。固定もせず、物もかぶせない。どこに置く?","answer":"壁ぎわにぴったり置く(部屋のすみも正解)","explanation":"またぐには、向こう側に足を下ろす場所が要る。壁ぎわにぴったり置けば、向こう側は壁だ。どんな選手でも、足を下ろせないからまたげない。","coach_comment":"体より先に、頭を使え!","tags":["水平思考","夜の一問","ひらめき"],"summary":"床に置いた鉛筆 1 本を、固定せず物もかぶせずに、どんな運動選手にもまたげなくする置き場所を問う水平思考。答えは壁ぎわ(部屋のすみも正解)。","illustration_scene":"夜の、がらんとした広い部屋。板の床の真ん中に、黄色い鉛筆が1本だけ横向きに置いてある。その手前に、運動着のハードル選手が後ろ姿で立ち、片足を高く上げて、鉛筆をまたごうとしている。天井の明かりが床をまるく照らす。窓に三日月。鉛筆の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: またぐ先の空間がない場所へ置いて不可能にする水平思考(作者不詳。本を床に置く形で流布)。流布例: https://www.neatorama.com/2013/05/07/Brainteaser-Book-on-the-Floor ・ https://www.churchofjesuschrist.org/study/friend/1974/09/fun-n-friendsy/riddles?lang=eng (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C107
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '客は店員に何を伝えたかった? レストランで客が言った。「このスープを一口飲んでみてくれ」。味も温度も量も問題なく、虫も入っていない。',
        'スプーンが付いていない',
        '{"hook":"一口飲めば分かるぞ!","hint":"店員になりきって飲んでみろ!","question":"客は店員に何を伝えたかった? レストランで客が言った。「このスープを一口飲んでみてくれ」。味も温度も量も問題なく、虫も入っていない。","answer":"スプーンが付いていない","explanation":"店員が飲もうとすると、スプーンがないことに気づく。客は文句を言うかわりに、相手に自分で気づかせたわけだ。スープは手では飲めないからな。","coach_comment":"伝え方ひとつで、角は立たんぞ!","tags":["水平思考","夜の一問","発想転換"],"summary":"レストランで客が店員に「このスープを一口飲んでみてくれ」と言った理由を問う水平思考。味・温度・量・虫は問題なし。答えはスプーンが付いていない。","illustration_scene":"夜のレストラン。白いクロスのテーブルに、湯気の立つスープ皿が1つ。席についた客が後ろ姿で、片手で皿を指さしている。そのそばに、黒いベストの店員が後ろ姿で立ち、首をかしげている。テーブルの上は、皿のほかに花びんの花とキャンドルだけ。窓の外に夜景。皿の上に大きな「?」。顔は描かない。「?」以外の文字は描かない。"}',
        '類型: 「飲んでみてくれ」と頼んで、飲む道具がないことに気づかせるレストランの定番の小話を問いの形にしたもの(作者不詳)。流布例: https://barrypopik.com/blog/waiter_taste_the_soup ・ https://aish.com/?p=10738 (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C108
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '妻が夫に頼んだ。「牛乳を1つ買ってきて。卵があったら6つね」。夫は牛乳を6つ買って帰り、卵は買わなかった。店に卵はあった。夫はふざけていない。なぜ?',
        '「卵があれば牛乳を6つ」と受け取った',
        '{"hook":"頼んだとおりに買ったぞ!","hint":"夫は言葉どおりに動いたぞ!","question":"妻が夫に頼んだ。「牛乳を1つ買ってきて。卵があったら6つね」。夫は牛乳を6つ買って帰り、卵は買わなかった。店に卵はあった。夫はふざけていない。なぜ?","answer":"「卵があれば牛乳を6つ」と受け取った","explanation":"「卵があったら6つね」を、夫は「店に卵があったら、牛乳を6つ」と受け取った。卵はあったから、牛乳を6つ買った。言葉どおりに動いただけだ。","coach_comment":"頼みごとは、最後まで言い切れ!","tags":["水平思考","夜の一問","言葉のわな"],"summary":"「牛乳を1つ買ってきて。卵があったら6つね」と頼まれた夫が、牛乳を 6 つ買い卵を買わなかった理由を問う。「卵があれば牛乳を 6 つ」と条件文として受け取った。","illustration_scene":"夜の玄関。ドアをあけて帰ってきた夫が後ろ姿で立ち、両手に、ふくらんだ大きな買い物袋を3つずつさげている。袋の口はしっかり結んであり、中身は見えない。奥のろうかに、妻が黒いシルエットで立ち、両手を腰に当てて首をかしげている。玄関の明かりと、ドアの外に三日月。2人の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 頼みごとの「〜があったら 6 つ」を条件文として受け取る定番の小話を問いの形にしたもの(作者不詳。プログラマーの夫の形で広く流布)。流布例: https://journeys.dartmouth.edu/folklorearchive/?p=7006 ・ https://outsidethebeltway.com/?p=79520 (2026-11-30 に直接開いて確認)。職業は外した。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C109
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '大金持ちが駅前にある銀行で5万円だけ借り、担保に高級車を預けた。2週間後、利子の数百円を払って車を引き取った。お金には少しも困っていない。なぜ借りた?',
        '格安で安全な駐車場がわりにした',
        '{"hook":"金持ちがなぜか借金だ!","hint":"お金のほかの得を探せ!","question":"大金持ちが駅前にある銀行で5万円だけ借り、担保に高級車を預けた。2週間後、利子の数百円を払って車を引き取った。お金には少しも困っていない。なぜ借りた?","answer":"格安で安全な駐車場がわりにした","explanation":"ねらいはお金ではなく、車の預け先だ。銀行は担保の車をしっかり保管してくれる。2週間の駐車料金が、利子の数百円ですんだわけだ。","coach_comment":"ものの使い道は一つじゃないぞ!","tags":["水平思考","夜の一問","発想転換"],"summary":"大金持ちが高級車を担保に 5 万円だけ借りて旅に出て、2 週間後に利子の数百円で車を引き取った理由を問う水平思考。答えは格安で安全な駐車場がわり。","illustration_scene":"夜の銀行の前。石づくりの建物の入口に明かりがともる。入口の前に、つやのある赤い高級車が1台とまっている。そのわきに、スーツの紳士が後ろ姿で立ち、片手で車のかぎを制服の行員に差し出し、もう片方の手は上着のポケットに入れている。行員も後ろ姿。空に三日月と星。車の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 借金の目的がお金ではなく担保の車の保管にある定番の小話を問いの形にしたもの(作者不詳。車種や人物を変えて広く流布)。流布例: https://forums.anandtech.com/threads/free-parking.1500000 ・ https://news.amomama.com/267306-daily-joke-resourceful-millionaire-takes.html (2026-11-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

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

-- A109
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの数字は、ある決まりで集められた仲間だ。「?」に入るのは数字ではなく、数字が化けた漢字1字。なんだ?',
        '士(十一を重ねた字。31日ない月)',
        '{"hook":"偶数かと思ったら9だぞ!","hint":"みんな少しだけ短いぞ!","question":"カードの数字は、ある決まりで集められた仲間だ。「?」に入るのは数字ではなく、数字が化けた漢字1字。なんだ?","answer":"士(十一を重ねた字。31日ない月)","explanation":"2・4・6・9は、31日ない月だ。残る仲間は11月。十と一を重ねると「士」になる。昔からの覚え方「西向く士」だぞ。","coach_comment":"今月は何日まであるか言えるか!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"2・4・6・9・?(カードのイラストで見せる)の「?」に入る漢字 1 字を問う法則発見。31 日ない月の並びで、十一を重ねた「士」(西向く士)。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、横一列に「2・4・6・9・?」とだけ書いてある。数字は算用数字。「?」は赤でひとまわり大きい。カードのわきに鉛筆と消しゴム、湯気の立つマグカップ。窓から朝日。人物と、この1行以外の文字・数字は描かない。"}',
        '類型: 31 日ない月の覚え方「西向く士」を、数字の並びの法則発見にしたもの(作者不詳の古くからの覚え方)。流布例: https://onwainc.co.jp/kinenbi/nishimukusamurai/ ・ https://detail.chiebukuro.yahoo.co.jp/qa/question_detail/q1482206199 (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
