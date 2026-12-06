-- 2026-12-07 問題ストック補充投入(見回りの清書分 3 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-07/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A118
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの数と絵は、昔から伝わる縁起のいい順番だ。「3」のとなりに入る絵はなんだ?',
        'なす(一富士二鷹三茄子)',
        '{"hook":"この続きは四と五まであるらしいぞ!","hint":"初夢を思い出してみろ!","question":"カードの数と絵は、昔から伝わる縁起のいい順番だ。「3」のとなりに入る絵はなんだ?","answer":"なす(一富士二鷹三茄子)","explanation":"初夢に見ると縁起がいいとされる順番は、一富士二鷹三茄子。山は富士、鳥は鷹だ。だから3のとなりは、なすになるぞ。","coach_comment":"いい夢を見た日は、朝から全力だ!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"1=山・2=鳥・3=?(カードのイラストで見せる)の「?」に入る絵を問う法則発見。初夢の縁起物の順番「一富士二鷹三茄子」に当てはめ、答えはなす。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには縦に3行。1行目は黒い太い字の「1=」の右に、てっぺんが白い青い山の小さな絵。2行目は「2=」の右に、つばさを広げた茶色い鳥の小さな絵。3行目は「3=」の右に赤い大きな「?」。カードのわきに湯のみと鉛筆。窓から朝日。人物と、この3行以外の文字・数字は描かない。"}',
        '類型: 初夢の縁起物を順に並べたことわざ(一富士二鷹三茄子。作者不詳の言い伝え)を、数と絵の対応に置きかえた法則発見(山・鳥とぼかしたカードの並べ方は書き下ろし)。流布例: https://hugkum.sho.jp/306638 (2026-12-01 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A119
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '「蚊」の字は、虫へんに「文」。ブーンと飛ぶからだ、と言われる。同じ決まりで、クークー鳴く鳥の字は「鳥」に何を足す?',
        '九(九+鳥=鳩。鳴き声のク)',
        '{"hook":"蚊は1秒に500回も羽ばたくらしいぞ!","hint":"鳴き声を数字で書いてみろ!","question":"「蚊」の字は、虫へんに「文」。ブーンと飛ぶからだ、と言われる。同じ決まりで、クークー鳴く鳥の字は「鳥」に何を足す?","answer":"九(九+鳥=鳩。鳴き声のク)","explanation":"蚊は虫に文。ブンと飛ぶ音を字にしたと言われる。同じようにクーと鳴く鳥は、九に鳥で鳩。鳴き声が字の中にかくれているわけだ。","coach_comment":"字の中の音に、耳をすませてみろ!","tags":["なぞなぞ","朝の一問","漢字"],"summary":"蚊=虫+文(ブーンと飛ぶ音)の例から、クークー鳴く鳥の字は鳥に何を足すかを問う漢字なぞ(黒板のイラストで式を見せる)。答えは九(九+鳥=鳩)。","illustration_scene":"朝日が差す教室の黒板。黒板には白いチョークの太い字で大きく、縦に2行「虫+文=蚊」「?+鳥=クークー」とだけ書いてある。「?」は赤いチョークでひとまわり大きい。黒板の下にチョークと黒板消し。手前に木の机といすが並ぶ。窓から朝日。人物・生き物と、この2行以外の文字・数字は描かない。"}',
        '類型: 鳴き声・羽音を表す部品が字に入っているという漢字の雑学(蚊 = 虫 + 文〔ブン〕・鳩 = 九〔ク〕+ 鳥。作者不詳。字源としては諸説あるため問題文は「と言われる」とした)を、部品を伏せた漢字なぞにしたもの。流布例: https://www.tofugu.com/japanese/japanese-animal-kanji/ (2026-12-01 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C116
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        'タクシーの客が、道を聞こうと後ろから運転手の肩を軽くたたいた。運転手は悲鳴を上げ、車は急停止。「すみません、タクシーは今日が初日で」。前の仕事は何だった?',
        '霊柩車の運転手(後ろの客は動かない)',
        '{"hook":"日本のタクシーは約20万台らしいぞ!","hint":"前の仕事の客を想像してみろ!","question":"タクシーの客が、道を聞こうと後ろから運転手の肩を軽くたたいた。運転手は悲鳴を上げ、車は急停止。「すみません、タクシーは今日が初日で」。前の仕事は何だった?","answer":"霊柩車の運転手(後ろの客は動かない)","explanation":"前の仕事は霊柩車の運転手。25年のあいだ、後ろに乗せた相手が肩をたたいてくることは一度もなかった。だから悲鳴を上げたわけだ。","coach_comment":"長年の慣れは、すぐには抜けないぞ!","tags":["水平思考","夜の一問","笑い話"],"summary":"客に後ろから肩を軽くたたかれたタクシーの運転手が悲鳴を上げて急停止した。タクシーは初日だという運転手の前の仕事を問う水平思考。答えは霊柩車の運転手。","illustration_scene":"夜の街の道路。黄色いタクシーが1台、急ブレーキで止まったところを真後ろから見た絵。タイヤのわきに白いけむり、赤いブレーキランプが光る。後ろの窓ごしに、運転席の運転手と後ろの席の客の後ろ姿。客は片手を前へのばしている。屋根の表示灯とナンバープレートは無地。街灯と三日月。タクシーの上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: タクシーの初日の運転手が、後ろから肩をたたかれて悲鳴を上げる小話(作者不詳。英語圏で広く流布するタクシーのジョーク)。流布例: https://kjpearce100.github.io/mathwebsite/jokes1/joke-173.html ・ https://www.biblestudytools.com/pastor-resources/illustrations/illustration-habits-11643009.html (2026-12-03 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
