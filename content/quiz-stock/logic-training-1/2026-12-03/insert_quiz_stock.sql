-- 2026-12-01 問題ストック補充投入(見回りの清書分 7 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-01/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- C112
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '妻の耳が遠くなったと心配した夫。後ろから「夕飯は何?」と聞いた。返事がない。近づいてもう一度、真後ろで三度目。やっと聞こえた返事で夫は青ざめた。なぜ?',
        '妻は3回とも答えていた(耳が遠いのは夫)',
        '{"hook":"聞こえは40代から落ちるらしいぞ!","hint":"三度目の返事に耳をすませ!","question":"妻の耳が遠くなったと心配した夫。後ろから「夕飯は何?」と聞いた。返事がない。近づいてもう一度、真後ろで三度目。やっと聞こえた返事で夫は青ざめた。なぜ?","answer":"妻は3回とも答えていた(耳が遠いのは夫)","explanation":"妻の返事は「3回目だけど、カレーよ」。妻は最初からずっと答えていた。聞こえていなかったのは、夫の耳のほうだったわけだ。","coach_comment":"人を疑う前に、まず自分を疑え!","tags":["水平思考","夜の一問","思い込み"],"summary":"妻の耳が遠くなったと心配した夫が、近づきながら 3 回「夕飯は何?」と聞き、やっと聞こえた返事で青ざめた理由を問う水平思考。答えは妻は 3 回とも答えていて、耳が遠いのは夫。","illustration_scene":"夜の台所。奥の流し台に向かって立つ妻の後ろ姿。手前から奥へ、同じ緑のセーターの夫の後ろ姿が3つ並ぶ。1つ目は部屋の入口の遠く、2つ目は部屋の中ほど、3つ目は妻の真後ろ。3つとも口に手をそえて声をかけている。窓の外は夜空と月。天井に明かりが1つ。妻の頭の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 相手の耳を心配して距離をつめながら 3 回たずねるが、聞こえていなかったのは自分のほうだったという夫婦の小話(作者不詳。英語圏で名前や献立を変えて広く流布)。流布例: https://faculty.kfupm.edu.sa/COE/gutub/English_Misc/HearingProblem_English.htm ・ https://www.oshonews.com/2012/03/21/chicken/ (2026-12-01 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C113
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '王は新種のイモを開発し、広めるため国民に種芋を渡したが、だれも植えようとしない。そこで王は自分のイモ畑に見張りの兵を立てた。するとイモは国中に広まった。なぜ?',
        '見張りが要るほど貴重なイモと思われ、皆が植えた',
        '{"hook":"ジャガイモは昔、嫌われ者だったぞ!","hint":"兵が守る物は、どう見える?","question":"王は新種のイモを開発し、広めるため国民に種芋を渡したが、だれも植えようとしない。そこで王は自分のイモ畑に見張りの兵を立てた。するとイモは国中に広まった。なぜ?","answer":"見張りが要るほど貴重なイモと思われ、皆が植えた","explanation":"見張りを立てる必要があるくらい貴重なイモだと思われ、農民は自分たちも植えるようになった。すすめるより、守って見せるほうが効くわけだ。","coach_comment":"人は、守られた物ほど欲しくなる!","tags":["水平思考","夜の一問","人の心理"],"summary":"新種のイモを国民に渡しても植えられなかった王が、自分のイモ畑に見張りの兵を立てると国中に広まった理由を問う水平思考。答えは見張りが要るほど貴重なイモだと思われ、皆が植えた。","illustration_scene":"夜の畑。月明かりの下、低い木の柵で囲まれた畑に、緑の葉の作物がうねに沿って並ぶ。柵の四すみに、槍を持ったよろい姿の兵が後ろ姿で立つ。兵のそばにかがり火。遠くの丘に城の影と星空。柵の外の草むらから、農民が数人、後ろ姿で畑をのぞいている。畑の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: すすめても植えられない作物を、畑に見張りを立てて値打ちのある物に見せて広めた王の伝説(作者不詳。プロイセンの王とジャガイモの話として有名で、史実ではないとされる)。流布例: https://www.ksat.com/news/world/2025/07/02/generations-of-germans-believe-frederick-the-great-brought-potatoes-to-germany-its-a-myth/ (2026-12-01 に直接開いて確認)・ https://historynet.com/ask-mhq-king-frederick-ii-of-prussia/ (2026-12-01 に検索結果で確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C114
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '同僚の家に電話すると、子どもがひそひそ声で出た。「パパは?」と聞くと「いそがしい」。ママも、来ているおまわりさんも、みんな忙しいという。みんなは何をしている?',
        'その子を探している(子はかくれている)',
        '{"hook":"家じゅう総出の大さわぎだ!","hint":"なぜその子は小声なんだ?","question":"同僚の家に電話すると、子どもがひそひそ声で出た。「パパは?」と聞くと「いそがしい」。ママも、来ているおまわりさんも、みんな忙しいという。みんなは何をしている?","answer":"その子を探している(子はかくれている)","explanation":"みんなが忙しいのは、電話に出たその子を探しているから。その子はかくれていて、見つからないようにひそひそ声で話していたわけだ。","coach_comment":"答えは、いちばん近くにあるぞ!","tags":["水平思考","夜の一問","会話の謎"],"summary":"同僚の家に電話すると子どもがひそひそ声で出て、パパもママもおまわりさんもみんな忙しいと言う。みんなが何をしているかを問う水平思考。答えはかくれているその子を探している。","illustration_scene":"夜のオフィス。窓の外はビルの明かりと月。机に向かう会社員の後ろ姿。受話器を耳に当て、首をかしげている。机の上には書類の山とスタンドの明かり、コーヒーカップ。受話器から小さな吹き出しが出ていて、中は無地。会社員の頭の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 電話に出た子どもがひそひそ声で「みんな忙しい」と答え、最後にその理由が分かる電話の小話(作者不詳。英語圏で「上司が部下の家に電話する」形で広く流布)。流布例: https://forum.arduino.cc/t/why-parents-go-grey/1048443 (2026-12-01 に直接開いて確認)・ https://news.amomama.com/264446-daily-joke-boss-calls-his-employee-his-c.html (2026-12-01 に検索結果で確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C115
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '口の悪いオウムを、こらしめに冷蔵庫へ1分だけ入れた。出てきたオウムは、別の鳥のように礼儀正しい。寒さにこりたからではない。なぜ?',
        '中でトリ肉を見たから(次は自分)',
        '{"hook":"オウムは50年生きるらしいぞ!","hint":"冷蔵庫の中で何を見たんだ?","question":"口の悪いオウムを、こらしめに冷蔵庫へ1分だけ入れた。出てきたオウムは、別の鳥のように礼儀正しい。寒さにこりたからではない。なぜ?","answer":"中でトリ肉を見たから(次は自分)","explanation":"冷蔵庫の中には、トリ肉が入っていた。オウムはそれを、悪さをして入れられた先客だと思った。次は自分の番だと、ふるえ上がったわけだ。","coach_comment":"見え方ひとつで、人も鳥も変わる!","tags":["水平思考","夜の一問","笑い話"],"summary":"口の悪いオウムをこらしめに冷蔵庫へ 1 分だけ入れると、礼儀正しくなって出てきた理由を問う水平思考。答えは中でトリ肉を見て、次は自分だと思ったから。","illustration_scene":"夜の台所。閉じた大きな冷蔵庫の前に、飼い主が後ろ姿で立つ。飼い主の肩に、緑と赤の羽のオウムが1羽、背すじをのばして気をつけの姿勢でとまっている。オウムも後ろ向き。冷蔵庫の扉は無地で閉じている。窓の外は夜空と三日月。天井に明かりが1つ。オウムの上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 口の悪いオウムを冷たい箱に入れたら礼儀正しくなって出てきて、中にいた鳥が何をしたのかをたずねる動物の小話(作者不詳。英語圏で 1990 年代から広く流布)。流布例: https://web.cs.wpi.edu/~gogo/humor/hum_parrot.html ・ https://www.csun.edu/~vcoao0el/de361/de361s41_folder/swearingparrot.html (2026-12-01 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
