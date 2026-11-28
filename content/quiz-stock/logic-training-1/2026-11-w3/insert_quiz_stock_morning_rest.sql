-- 2026-11-w3 問題ストック補充投入(朝の残り 5 問 A100〜A104。レビュー承認後に実行)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-w3/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A100
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '生まれたときは空を飛び、生きているあいだは寝そべっていて、いなくなるときは流れていく。なんだ?',
        '雪(降って、積もって、とけて流れる)',
        '{"hook":"飛んで、寝て、流れるぞ!","hint":"生き物とはかぎらないぞ!","question":"生まれたときは空を飛び、生きているあいだは寝そべっていて、いなくなるときは流れていく。なんだ?","answer":"雪(降って、積もって、とけて流れる)","explanation":"雪は空から舞いおりて生まれ、地面に積もって寝そべり、最後はとけて水になり流れていく。雨は積もらないから、寝そべるのは雪だけだ。","coach_comment":"とける前に雪だるまを作れ!","tags":["なぞなぞ","朝の一問","発想転換"],"summary":"生まれたときは空を飛び、生きているあいだは寝そべり、いなくなるときは流れていくものを問うなぞなぞ。答えは雪(降る・積もる・とけて流れる)。","illustration_scene":"朝日がのぼる緑の野原と川の、ひとつづきの風景。黄色い服の同じ赤ちゃんを3か所に描く。左上の空では、両手を広げて空を飛んでいる。中央の草の上では、大の字に寝そべっている。右下の川では、大きな葉っぱの舟に乗って流されていく。赤ちゃんは3人とも体全体を描く。空はよく晴れ、中央の上に大きな「?」。「?」以外の文字は描かない。"}',
        '類型: 英語圏の定番 riddle(flies / lies / runs = 雪。作者不詳)。流布例: https://www.barrypopik.com/index.php/new_york_city/entry/what_flies_when_its_born/ ・ https://www.careers360.com/question-what-flies-when-its-born-lies-when-its-alive-and-runs-when-its-dead (2026-11-08 に検索結果で確認)。英単語を使わず日本語だけで成り立つ形にした。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A101
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'ある決まりで、顔の部品に数が決まっている。では、耳はいくつだ?',
        '兆(聴覚の「ちょう」)',
        '{"hook":"数字の正体を見ぬけ!","hint":"それぞれの働きを考えろ!","question":"ある決まりで、顔の部品に数が決まっている。では、耳はいくつだ?","answer":"兆(聴覚の「ちょう」)","explanation":"目は視覚で「し」だから四、鼻は嗅覚で「きゅう」だから九、口は味覚で「み」だから三。耳は聴覚で「ちょう」だから、兆だ。","coach_comment":"耳の桁ちがいの勝ちだな!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"目=四・鼻=九・口=三(黒板のイラストで見せる)のとき耳はいくつかを問う法則発見。視覚・嗅覚・味覚の頭の音を数に読む決まりで、耳は聴覚の「ちょう」= 兆。","illustration_scene":"朝日が差し込む教室。黒板に白いチョークで大きく、上から順に「目=四」「鼻=九」「口=三」「耳=?」の4行だけが、たてにそろえて書いてある。「?」は黄色いチョークでひとまわり大きい。教卓の上にチョークの箱と黒板消し。窓から朝日。人物と、この4行以外の文字・数字は描かない。"}',
        '類型: 五感の熟語(視覚・嗅覚・味覚・聴覚)の頭の音を数に読み替える法則発見(作者不詳)。流布例: https://www.nazo2.net/nanmon/051.html ・ https://nazocchi.com/posts/354 (2026-11-19 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A102
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '生きているあいだは一度も鳴かない。死んだあと、陸に上がり、人の手にわたって初めて、遠くまで響く声で鳴く。なんだ?',
        'ほら貝(大きな巻き貝のから)',
        '{"hook":"生きてるうちは鳴かないぞ!","hint":"鳴かせ方を考えろ!","question":"生きているあいだは一度も鳴かない。死んだあと、陸に上がり、人の手にわたって初めて、遠くまで響く声で鳴く。なんだ?","answer":"ほら貝(大きな巻き貝のから)","explanation":"ほら貝は海にすむ大きな巻き貝で、生きている間は鳴かない。残った貝がらに吹き口をつけて人が吹くと、遠くまで響く。山伏の修行や、昔の合戦の合図に使われた。","coach_comment":"ほらを吹くのは貝だけにしろ!","tags":["なぞなぞ","朝の一問","発想転換"],"summary":"生きているあいだは鳴かず、死んだあと陸に上がり人の手にわたって遠くまで響く声で鳴くものを問うなぞなぞ。答えはほら貝(巻き貝のからを人が吹く)。","illustration_scene":"朝日がのぼる山々の遠景。手前の大きな岩の上に、白い装束の山伏が後ろ姿で立ち、両うでを体の横に下げて山を見わたしている。谷に朝もや、空に鳥が2羽。山の上に大きな「?」。山伏は手に何も持たない。顔は描かない。「?」以外の文字は描かない。"}',
        '類型: 生きている間は鳴かず、からになってから吹き鳴らされる逆説なぞ(作者不詳)。流布例: https://nazoq.com/hardest/Q000713.html (2026-11-19 に直接開いて確認)。要注意: 確認できたのは1ドメインのみ。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A103
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '古ければ古いほど、若い。新しければ新しいほど、年をとっている。なんだ?',
        '写真(古い写真ほど、写る人は若い)',
        '{"hook":"古いのに若いってなんだ!","hint":"古いのは物、若いのは誰だ!","question":"古ければ古いほど、若い。新しければ新しいほど、年をとっている。なんだ?","answer":"写真(古い写真ほど、写る人は若い)","explanation":"古い写真ほど、写っている人は若いころの姿だ。新しい写真ほど、年をとった姿が写る。ビデオや卒業アルバムも正解だぞ。","coach_comment":"今日の君がいちばん若いぞ!","tags":["なぞなぞ","朝の一問","発想転換"],"summary":"古ければ古いほど若く、新しければ新しいほど年をとっているものを問う逆説なぞ。答えは写真(古い写真ほど写る人は若い。ビデオ・卒業アルバムも正解)。","illustration_scene":"朝日が差し込む和室。たたみの上に、おじいさんと小さな孫が後ろ姿で並んで座り、ひざの前に置いた古い木箱をのぞきこんでいる。箱の中は影になっていて見えない。横のおぼんに湯のみが2つとみかん。障子から朝日。木箱の上に大きな「?」。顔は描かない。「?」以外の文字は描かない。"}',
        '類型: 古い写真ほど写っている本人が若い逆説なぞ(作者不詳)。流布例: https://answer-q.com/2013/06/blog-post_9109.html/ (2026-11-12 に直接開いて確認)。要注意: 確認できたのは1ドメインのみ。後半の 1 文は書き下ろしで足した。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A104
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '緑の塀の内側に白い壁、その奥に赤い大広間。広間には、黒い服の子どもがぎっしり座っている。なんだ?',
        'スイカ(皮・白い部分・赤い実・種)',
        '{"hook":"ふしぎな屋敷に招待するぞ!","hint":"色の順番に注目しろ!","question":"緑の塀の内側に白い壁、その奥に赤い大広間。広間には、黒い服の子どもがぎっしり座っている。なんだ?","answer":"スイカ(皮・白い部分・赤い実・種)","explanation":"緑の塀は皮、白い壁は皮の内側の白いところ、赤い大広間は実、黒い服の子どもは種だ。外から中へ、スイカを切ったときの順になっている。","coach_comment":"種まで数える根気を持て!","tags":["なぞなぞ","朝の一問","言葉あそび"],"summary":"緑の塀・白い壁・赤い大広間・ぎっしり座る黒い服の子どもにたとえたものを問うなぞなぞ。答えはスイカ(皮・白い部分・実・種)。","illustration_scene":"朝日の当たる四角い屋敷を、ななめ上から見下ろした絵。いちばん外側を緑色の板塀が四角く囲み、そのすぐ内側を白い壁が四角く囲んでいる。白い壁の中は、屋根のない赤い床の大広間で、黒い服を着た小さな子どもたちが、すき間なくぎっしり並んで座っている。子どもは小さく描き、顔は描かない。塀の外は庭木と石だたみ。空に大きな「?」。「?」以外の文字は描かない。"}',
        '類型: 緑の家・白い家・赤い家・たくさんの子ども(皮・白い部分・果肉・種)の英語圏伝承のなぞなぞ(作者不詳)。流布例: https://riddles.com/232 ・ https://nazocchi.com/kw/%E3%81%99%E3%81%84%E3%81%8B (2026-11-12 に確認。後者は一覧で類型を確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

