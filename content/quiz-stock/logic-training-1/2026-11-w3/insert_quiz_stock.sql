-- 2026-11-w3 問題ストック補充投入(15 問。レビュー承認後に実行)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-w3/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A98
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'ある決まりで数が並んでいる。?に入る数はいくつだ?',
        '2000(日本のお金の額面。二千円札)',
        '{"hook":"算数が得意でも解けないぞ!","hint":"計算をやめて身の回りを見ろ!","question":"ある決まりで数が並んでいる。?に入る数はいくつだ?","answer":"2000(日本のお金の額面。二千円札)","explanation":"1円玉から1万円札まで、いま使える日本の硬貨とお札を金額の小さい順に並べた列だ。1000と5000の間には、二千円札がある。","coach_comment":"見かけたらラッキーだぞ!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"1・5・10・50・100・500・1000・?・5000・10000 の ? を問う法則発見。答えは 2000(日本の硬貨とお札の額面を小さい順に並べた列で、忘れがちな二千円札が入る)。","illustration_scene":"朝日が差し込む教室。黒板に白いチョークで大きく、上の行に「1・5・10・50・100」、下の行に「500・1000・?・5000・10000」とだけ書いてある。「?」は黄色いチョークでひとまわり大きい。教卓の上に木のそろばんと鉛筆が2本。窓から朝日。人物と、この2行以外の文字・数字は描かない。"}',
        '類型: 数列に見えて日本の硬貨とお札の額面(作者不詳のなぞなぞ)。流布例: https://www.nazo2.net/jyoukyuu/039.html ・ https://nazoq.com/normal/Q000339.html (2026-11-19 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A99
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'わがままな王が、魔法で動物にされた。頭に角が2本、おしりにしっぽが1本生えたという。何になった?',
        '羊(「王」に角2本としっぽで「羊」)',
        '{"hook":"王様、わがままがすぎたな!","hint":"絵ではなく、文字で考えろ!","question":"わがままな王が、魔法で動物にされた。頭に角が2本、おしりにしっぽが1本生えたという。何になった?","answer":"羊(「王」に角2本としっぽで「羊」)","explanation":"「王」の字の頭に、角のように点を2つ書き足し、たての線を下へしっぽのようにのばすと「羊」の字になる。漢字で解く問題だった。","coach_comment":"メエ答だったな!","tags":["なぞなぞ","朝の一問","漢字パズル"],"summary":"王が魔法で角2本としっぽ1本を生やされ何の動物になったかを問う漢字なぞ。答えは羊(「王」の字の上に点を2つ足し、縦棒を下へ伸ばすと「羊」)。","illustration_scene":"朝日が差し込む城の大広間。赤いじゅうたんの先の玉座の前に、金の王冠と赤いマントの王が後ろ姿で立つ。右どなりに、とんがり帽子と紺のローブの魔法使いが後ろ姿で立ち、片手に持った杖の先から星の形の光が王へ飛んでいる。王の頭上に大きな「?」。高い窓から朝日。顔は描かない。「?」以外の文字は描かない。"}',
        '類型: 「王」の字に点 2 つと縦棒の延長を足すと「羊」になる漢字なぞ(作者不詳)。流布例: https://www.nazo2.net/nanmon/107.html ・ https://hukumusume.com/nazonazo/kanji2.html (2026-11-19 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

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

-- C98
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        'ある男のいびきは、いつもはただうるさいだけ。ところが今日は、いびきが聞こえたとたん、まわりの全員が青ざめて叫んだ。なぜ?',
        '男はバスの運転手で、運転中に眠ったから',
        '{"hook":"いびきで全員が青ざめた!","hint":"男がどこで寝たか考えろ!","question":"ある男のいびきは、いつもはただうるさいだけ。ところが今日は、いびきが聞こえたとたん、まわりの全員が青ざめて叫んだ。なぜ?","answer":"男はバスの運転手で、運転中に眠ったから","explanation":"男はバスの運転手。走っている最中にいびきが聞こえ、乗客が青ざめた。叫び声で目を覚まして無事だ。電車や飛行機の運転中でも正解だぞ。","coach_comment":"眠いときはハンドルを握るな!","tags":["水平思考","夜の一問","発想転換"],"summary":"いつもはうるさいだけの男のいびきに、今日はまわりの全員が青ざめて叫んだ理由を問う水平思考。男はバスの運転手で、運転中に眠った(電車・飛行機でも正解)。","illustration_scene":"夜。画面の中央に大きな「Zzz」の文字が浮かぶ。そのまわりに、目を見開き口を大きく開けて青ざめた男女4人が上半身で描かれ、両手をほおに当てたり、頭をかかえたりしている。4人の視線は画面の奥の同じ1点に集まる。背景は暗い紺色に、街の明かりの点が横に流れてにじむ。4人の上に大きな「?」。4人のほかの人物と、「Zzz」「?」以外の文字は描かない。"}',
        '類型: いびきの主が全員の乗る乗り物の運転手だったと読み替える水平思考(作者不詳)。流布例: https://assets.nationbuilder.com/serviceyear/pages/5787/attachments/original/1655311592/S7-Resource-LateralThinkingActivity-AnswerKey.pdf ・ https://2.boredpanda.com/lateral-thinking-puzzles-21/ (2026-11-19 に直接開いて確認)。事故は起きない形にした。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C99
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '「太郎」という名前しか分からない男が、ある家にいると通報があった。中では大工・運転手・整備士・消防士がトランプ中。警察は一目で太郎を捕まえた。なぜ分かった?',
        '4人のうち男は1人だけ。3人は女性だった',
        '{"hook":"名前だけで見抜いたぞ!","hint":"4人の姿を思い浮かべろ!","question":"「太郎」という名前しか分からない男が、ある家にいると通報があった。中では大工・運転手・整備士・消防士がトランプ中。警察は一目で太郎を捕まえた。なぜ分かった?","answer":"4人のうち男は1人だけ。3人は女性だった","explanation":"太郎は男の名前だ。家にいた4人のうち男は1人だけで、あとの3人は女性だった。だから一目で分かった。職業を聞いて全員を男だと思い込むと解けない。","coach_comment":"思い込みが一番の敵だぞ!","tags":["水平思考","夜の一問","ひっかけ"],"summary":"名前が太郎としか分からない男がいると通報のあった家で、トランプ中の大工・運転手・整備士・消防士の4人から警察が一目で太郎を捕まえた理由を問う。男は1人だけで、3人は女性だった。","illustration_scene":"夜の住宅の玄関先。紺の制服の警察官2人が後ろ姿でドアの前に立ち、1人がこぶしでドアをノックしている。ドアのすき間と、カーテンを閉めた窓から暖かい明かりがもれる。玄関の横に自転車と植木鉢、空に三日月。ドアの上に大きな「?」。家の中の様子と人影は描かない。顔は描かない。「?」以外の文字は描かない。"}',
        '類型: 職業名から全員を男だと思い込ませ、男が 1 人だけだったと読み替える水平思考(作者不詳)。流布例: https://www.folj.com/puzzle-detail/37.htm ・ https://mathlair.allfunandgames.ca/lateralthinkingpuzzles4.php (2026-11-19 に直接開いて確認)。原典の罪状はぼかし、「家にいると通報があった」の前提を足した(2026-11-26 のレビュー指摘。警察が職業を知っている形にしない)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C100
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '音楽が鳴りやんだ。次の瞬間、彼女の負けが決まった。だれにも触れられていないし、ルール違反もしていない。何があった?',
        'いす取りゲームで座れなかった',
        '{"hook":"音が止まったら負けた!","hint":"音楽を合図にする場面を探せ!","question":"音楽が鳴りやんだ。次の瞬間、彼女の負けが決まった。だれにも触れられていないし、ルール違反もしていない。何があった?","answer":"いす取りゲームで座れなかった","explanation":"音楽が止まったら、いっせいにいすへ座る「いす取りゲーム」だ。いすは人数より1つ少ない。彼女だけが座れず、その瞬間に負けが決まった。","coach_comment":"合図の前から備えておけ!","tags":["水平思考","夜の一問","状況パズル"],"summary":"音楽が鳴りやんだ次の瞬間、だれにも触れられずルール違反もなく彼女の負けが決まった場面を問う水平思考。いす取りゲームで座れなかった。","illustration_scene":"夜のパーティー会場。天井に色とりどりの風船と紙の輪かざり。床に置いた大きなスピーカーから音符が3つ出ているが、3つめは途中でぷつりと切れて消えかけている。手前に、赤いワンピースの女性が1人、後ろ姿で立ちつくし、両うでを体の横にだらりと下げている。窓の外に星。女性の頭上に大きな「?」。ほかの人物は描かず、床にはスピーカーのほか何も置かない。「?」以外の文字は描かない。"}',
        '類型: 音楽が止まることが勝負の合図になる場面を探す水平思考(作者不詳。rec.puzzles の situation puzzles に収録の「音楽が止まり女が死ぬ」から死を除き、遊びの場面へ置き換えた)。流布例: https://www.djm.cc/rpa-output/logic/situation.puzzles.p (2026-11-19 に直接開いて確認)。要注意: 確認できたのは1ドメインのみ・原典からの置き換え幅が大きい。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C101
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '論理に強い3人に、店員が順に聞いた。「3人ともコーヒーでいいですか?」前の2人の返事を聞いた3人目は「はい」と言い切った。なぜ?',
        '前の2人もコーヒーだと分かったから',
        '{"hook":"3人目だけが言い切った!","hint":"2人の返事の意味を考えろ!","question":"論理に強い3人に、店員が順に聞いた。「3人ともコーヒーでいいですか?」前の2人の返事を聞いた3人目は「はい」と言い切った。なぜ?","answer":"前の2人もコーヒーだと分かったから","explanation":"飲まない人は、すぐ「いいえ」と言える。「分かりません」は、自分は飲むが他の人は知らないという意味だ。2人とも飲むと分かり、3人目は言い切れた。","coach_comment":"言わない言葉にも耳をすませ!","tags":["論理パズル","夜の一問","推理"],"summary":"「3人ともコーヒーでいいですか?」に前の 2 人が「分かりません」(吹き出しの絵で見せる)と答え、3 人目が「はい」と言い切れた理由を問う。飲まない人は「いいえ」と言えるため。","illustration_scene":"夜の喫茶店。横長のテーブルに、めがねをかけた賢そうな学者風の3人がこちら向きで横に並んで座る。左から角帽の人、分厚い本をかかえた人、白衣の人。右はしにエプロン姿の店員が伝票とペンを持って立ち、3人にたずねている。右の人と中央の人は首をかしげ、頭上の吹き出しにそれぞれ「分かりません」。左はしの人は自信のある笑顔で、吹き出しに「はい」。テーブルに水のグラスが3つ。吹き出しの中以外に文字は描かない。"}',
        '類型: 「分かりません」が「自分は飲む」の意味になる論理パズル(作者不詳。バーで 3 人の論理学者がビールを頼む小話として流布)。流布例: https://languagelog.ldc.upenn.edu/nll/?p=3451 (2026-11-19 に直接開いて確認)。要注意: 確認できたのは1ドメインのみ。飲み物と場面を替えた。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C102
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '3つの箱の1つに金貨がある。箱1「金貨はこの中」箱2「金貨はこの中にない」箱3「金貨は箱1にない」。本当の文は1つだけ。金貨はどの箱?',
        '箱2',
        '{"hook":"箱に書かれた文を見破れ!","hint":"うその文は2つあるぞ!","question":"3つの箱の1つに金貨がある。箱1「金貨はこの中」箱2「金貨はこの中にない」箱3「金貨は箱1にない」。本当の文は1つだけ。金貨はどの箱?","answer":"箱2","explanation":"箱1にあるなら箱1と箱2の文が本当で2つ。箱3にあるなら箱2と箱3の文が本当で2つ。箱2にあるときだけ、本当の文は箱3の1つになる。","coach_comment":"迷ったら全部ためせ!","tags":["論理パズル","夜の一問","推理"],"summary":"3 つの箱の文(箱1「この中」・箱2「この中にない」・箱3「箱1にない」)のうち本当は 1 つだけのとき金貨の箱を問う。全列挙で箱2(本当は箱3の文だけ)。","illustration_scene":"夜の書斎。ランプの明かりの下、木の机に同じ形・同じ大きさの木箱が3つ、横一列に等しい間をあけて並び、ふたは閉じている。箱の前面に左から大きく「1」「2」「3」の数字。それぞれの箱のふたに白い紙の札が1枚ずつ立ててあり、札には文章の代わりに波線「〜〜〜」が2行ずつ描いてある。奥に本棚、窓に三日月。箱の上に大きな「?」。人物は描かない。「1」「2」「3」「?」と波線以外の文字・数字は描かない。"}',
        '類型: 箱に書かれた 3 つの文のうち本当が 1 つだけの条件から場所を決める論理パズル(作者不詳)。流布例: https://cdmn.readthedocs.io/en/latest/Examples/where_is_gold.html (2026-11-19 に直接開いて確認)。要注意: 確認できたのは1ドメインのみ。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C103
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '帽子は白2つ・黒2つ。3人がかぶり、残りの1つは箱の中だ。あなたは真ん中にいる。後ろの人が言った。「自分の色は分からない」。あなたの帽子は何色?',
        '黒',
        '{"hook":"見えない帽子を当てろ!","hint":"後ろの人の目になって考えろ!","question":"帽子は白2つ・黒2つ。3人がかぶり、残りの1つは箱の中だ。あなたは真ん中にいる。後ろの人が言った。「自分の色は分からない」。あなたの帽子は何色?","answer":"黒","explanation":"前の2人が同じ色なら、その色はもう残っていないので、後ろの人は自分の色が分かる。分からないのは2人の色が違うからだ。前の人が白なので、あなたは黒。","coach_comment":"人の迷いは情報になるぞ!","tags":["論理パズル","夜の一問","推理"],"summary":"白 2・黒 2 の帽子を 3 人がかぶり 1 つは箱の中。縦に並ぶ 3 人の後ろの人が自分の色を分からないと言う。前の人の白はイラストで見せ、真ん中(あなた)の色を問う。答えは黒。","illustration_scene":"夜の石づくりの広間。たいまつの明かりの下、3人が横から見た姿で、右を向いて縦一列に等しい間をあけて並ぶ。右はしの先頭の人は、白い帽子をはっきりかぶっている。真ん中の人と左はしの人の帽子は、灰色の紙でおおわれ、紙に大きく「?」。真ん中の人の足もとに「あなた」の札。左はしの人は首をかしげている。左すみに、ふたを閉じた木箱が1つあり、前面に「?」。「?」と「あなた」以外の文字は描かない。"}',
        '類型: 前の人の帽子だけ見える列で、後ろの人の「分からない」から自分の色を決める帽子の推理(作者不詳。4 人と壁の形で流布)。流布例: https://en.wikipedia.org/wiki/Prisoners_and_hats_puzzle ・ https://www.stupa.org.nz/stupa/hats.htm (2026-11-19 に直接開いて確認)。原典の囚人と処刑の設定は外した。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C104
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '枯れたススキにおおわれた島で火事が起きた。強い風で、火はこちらへせまってくる。まわりは高いがけで、下りられない。水も、ススキを刈る時間もない。どうすれば助かる?',
        '風下を先に燃やし、焼けたあとの風下へ逃げる',
        '{"hook":"火がせまる島で生きのびろ!","hint":"逃げ場は自分で作れ!","question":"枯れたススキにおおわれた島で火事が起きた。強い風で、火はこちらへせまってくる。まわりは高いがけで、下りられない。水も、ススキを刈る時間もない。どうすれば助かる?","answer":"風下を先に燃やし、焼けたあとの風下へ逃げる","explanation":"自分より風下に火を移すと、その火は風で遠ざかっていく。焼けたあとには燃える物がなく、火は来ない。燃えおわったら、風下の焼けあとへ逃げれば助かる。","coach_comment":"火を消すのは、水だけじゃない!","tags":["水平思考","夜の一問","ひらめき"],"summary":"枯れたススキの島で火事。強い風で火がせまり、がけで海へ下りられず水もない。風下を先に燃やし、焼けたあとの風下へ逃げれば火は来ない(迎え火)。刈る案は「刈る時間もない」で塞いだ。","illustration_scene":"夕暮れの海にそびえる、横に細長い台地の島を少し上から見る。まわりは目もくらむほど高い垂直のがけで、がけの高さは人の背の30倍以上、画面の下半分をがけが占める。はるか下に小さな波。島の上は一面の枯れたススキ。左はしで赤い炎と煙が上がり、白い矢印3本が左から右へ風の向きを示す。中ほどに、あわてた顔の探検家が1人、炎のほうを見て立つ。木・家・舟はない。文字は描かない。"}',
        '類型: 風上から火がせまる島で、風下を先に燃やして焼けあとに逃げる水平思考パズル(作者不詳)。流布例: https://www.mathsisfun.com/puzzles/burning-island-solution.html ・ https://shuxuele.com/puzzles/burning-island.html (2026-11-28 に直接開いて確認)。実際の野火でも使われる方法(迎え火)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
