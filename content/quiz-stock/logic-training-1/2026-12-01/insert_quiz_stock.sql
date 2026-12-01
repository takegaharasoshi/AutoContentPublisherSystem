-- 2026-12-01 問題ストック補充投入(見回りの清書分 7 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-01/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A110
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの漢字は、ある決まりで数と結ばれている。「?」に入る数はいくつだ? 「白」という字を、じっと見てくれ。',
        '99(百から一を引くと白。100−1)',
        '{"hook":"喜ぶと77とはどういうことだ!","hint":"白に1本足すと何の字だ!","question":"カードの漢字は、ある決まりで数と結ばれている。「?」に入る数はいくつだ? 「白」という字を、じっと見てくれ。","answer":"99(百から一を引くと白。100−1)","explanation":"喜はくずして書くと七十七に見える。米はばらすと八十八。白は百から一を引いた字だから、100−1で99だ。","coach_comment":"字をじっと見る目が、脳をきたえる!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"喜=77・米=88・白=?(カードのイラストで見せる)の「?」を問う法則発見。漢字の形が数を表す並びで、百から一を引くと白なので答えは 99。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、縦に3行「喜=77」「米=88」「白=?」とだけ書いてある。「?」は赤でひとまわり大きい。カードのわきに湯のみと筆ペン。窓から朝日。人物と、この3行以外の文字・数字は描かない。"}',
        '類型: 漢字の形から数を読む昔からの字解き(喜=七十七・米=八十八・白=百引く一)を、カードの法則発見にしたもの(作者不詳)。流布例: https://precious.jp/articles/-/32818 ・ https://hugkum.sho.jp/491664 (2026-11-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A111
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'ひらがな・カタカナ・漢数字を1文字ずつ、どれも1画。この順に書き重ねると、小学1年で習う漢字が1つできる。書き順もそのとおりだ。どの字?',
        '女(く+ノ+一。続けて読むと、くノ一)',
        '{"hook":"忍者の隠語は今も生きてるぞ!","hint":"書き順を1画ずつ思い出せ!","question":"ひらがな・カタカナ・漢数字を1文字ずつ、どれも1画。この順に書き重ねると、小学1年で習う漢字が1つできる。書き順もそのとおりだ。どの字?","answer":"女(く+ノ+一。続けて読むと、くノ一)","explanation":"女という字を書き順どおりに分けると、く・ノ・一の3画になる。だから女の忍者を「くノ一」と呼ぶ。江戸のころからの隠語だぞ。","coach_comment":"字をばらすと、言葉の歴史が見えるぞ!","tags":["なぞなぞ","朝の一問","漢字"],"summary":"ひらがな・カタカナ・漢数字を 1 文字ずつ(どれも 1 画)この順に書き重ねてできる小学 1 年の漢字を問う漢字なぞ。答えは女(く・ノ・一。続けて読むとくノ一)。","illustration_scene":"朝日が差す和室。低い文机の上に、何も書かれていない白い半紙が1枚、大きく置いてある。半紙の右に、墨をふくんだ筆とすずり、文鎮。障子ごしに朝の光。半紙の上に大きな「?」。人物と、「?」以外の文字・数字は描かない。"}',
        '類型: 「女」を書き順どおりに分けると「く・ノ・一」になる、江戸期からの隠語(くノ一)を逆向きにたどらせる漢字なぞ(作者不詳)。流布例: https://kotobank.jp/word/くの一-484669 ・ https://ja.wikipedia.org/wiki/くノ一 (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A112
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの物と数は、昔から言われている関係を示している。数の決まりをさがしても見つからないぞ。「?」に入る数はいくつだ?',
        '1万(亀は万年)',
        '{"hook":"3と3と1、次はケタ違いだぞ!","hint":"計算するな、声に出してみろ!","question":"カードの物と数は、昔から言われている関係を示している。数の決まりをさがしても見つからないぞ。「?」に入る数はいくつだ?","answer":"1万(亀は万年)","explanation":"仏の顔も三度まで、石の上にも三年、鶴の一声。どれもことわざだ。亀は万年だから、答えは1万だぞ。","coach_comment":"早起きした君は、もう三文の得だ!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"仏=3・石=3・鶴=1・亀=?(カードのイラストで見せる)の「?」を問う法則発見。ことわざに出てくる数の並びで、亀は万年なので答えは 1 万。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、縦に4行「仏=3」「石=3」「鶴=1」「亀=?」とだけ書いてある。「?」は赤でひとまわり大きい。カードのわきに目覚まし時計の形の置物とコーヒーカップ。時計の文字盤は無地。窓から朝日。人物と、この4行以外の文字・数字は描かない。"}',
        '類型: ことわざに出てくる数(仏の顔も三度まで・石の上にも三年・鶴の一声・亀は万年)を、物と数のカードの法則発見にしたもの(ことわざは作者不詳。4 つを 1 枚に組んだ並べ方は書き下ろし)。流布例: https://www.jyukennews.com/02study/st-kotowaza01.html (2026-11-30 に直接開いて確認)・ https://eleschool-compass.com/contents/kotoba/kotowaza/hotokenokaomosando.php ・ https://eleschool-compass.com/contents/kotoba/kotowaza/tsurunohitokoe.php (2026-12-02 に検索結果で確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A113
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'マッチ棒12本で作った「田」の字がある。2本だけ取りのぞいて、正方形をちょうど2つにしてくれ。取った2本はもう使わない。残った棒は、どれも正方形の辺になること。',
        '中の十字の、上と右の2本を取る(大小2つ)',
        '{"hook":"マッチ棒は昭和の脳トレだぞ!","hint":"大きさは同じと言ってないぞ!","question":"マッチ棒12本で作った「田」の字がある。2本だけ取りのぞいて、正方形をちょうど2つにしてくれ。取った2本はもう使わない。残った棒は、どれも正方形の辺になること。","answer":"中の十字の、上と右の2本を取る(大小2つ)","explanation":"中の十字の上の棒と右の棒を取ると、左下に小さな正方形、外わくに大きな正方形が残る。同じ大きさとは言っていないぞ。","coach_comment":"思い込みを1本、取りのぞけ!","tags":["なぞなぞ","朝の一問","図形パズル"],"summary":"マッチ棒 12 本の「田」の字から 2 本だけ取り、正方形をちょうど 2 つにする図形パズル。答えは中の十字の上と右の 2 本を取り、大小の正方形を残す。","illustration_scene":"朝日が差す教室の黒板。黒板の中央に、マッチ棒12本で作った大きな「田」の字の形が描いてある。外わくは1辺にマッチ棒2本ずつの計8本、中の十字は4本で、同じ大きさの小さな正方形が4つ、2段2列に並ぶ。マッチ棒の頭は赤い。黒板の右上に大きな「?」。窓から朝日。人物と、「?」以外の文字・数字は描かない。"}',
        '類型: マッチ棒の「田」の字から 2 本を取って正方形を 2 つにする、大小の入れ子に気づかせる定番のマッチ棒パズル(作者不詳)。流布例: https://dailynewsonline.jp/article/1678758/?page=all (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A114
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの4つの数は、日本のあるものを数えた数字だ。何を数えている? 小学校で習うものだぞ。',
        '都道府県の数(1都1道2府43県)',
        '{"hook":"1、1、2ときて、いきなり43だ!","hint":"4つを全部足してみろ!","question":"カードの4つの数は、日本のあるものを数えた数字だ。何を数えている? 小学校で習うものだぞ。","answer":"都道府県の数(1都1道2府43県)","explanation":"東京都で1、北海道で1、大阪府と京都府で2、残りの県が43。合わせて47都道府県になるぞ。","coach_comment":"47全部、場所まで言えるか!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"1・1・2・43(カードのイラストで見せる)が日本の何を数えた数かを問う法則発見。答えは都道府県の数(1 都 1 道 2 府 43 県)。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、横一列に「1・1・2・43」とだけ書いてある。数字は算用数字。カードの上に赤い大きな「?」。カードのわきにランドセルと鉛筆、消しゴム。窓から朝日。人物と、この1行と「?」以外の文字・数字は描かない。"}',
        '類型: 都道府県の数え方の決まり文句「1都1道2府43県」を、数だけ見せて何の数かを当てさせる法則発見にしたもの(決まり文句は作者不詳。数だけを見せる出し方は書き下ろし)。流布例: https://www.benricho.org/chimei/kazu-todohuken.html ・ https://www.mizutan.com/wordpress/?p=24429 (2026-11-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A115
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '「二階の女が気にかかる」。昔の人は、ある花の漢字を、この文句でおぼえた。画数の多い、昔の字だ。なんの花?',
        '櫻(桜の旧字)',
        '{"hook":"恋の歌かと思ったら違うぞ!","hint":"耳で聞いて、別の字を当てろ!","question":"「二階の女が気にかかる」。昔の人は、ある花の漢字を、この文句でおぼえた。画数の多い、昔の字だ。なんの花?","answer":"櫻(桜の旧字)","explanation":"「二貝の女が木にかかる」と聞きかえる。貝が2つ、その下に女、左に木へん。組み立てると櫻、桜の昔の字になるわけだ。","coach_comment":"おぼえ歌を作ると忘れないぞ!","tags":["なぞなぞ","朝の一問","漢字"],"summary":"「二階の女が気にかかる」という文句でおぼえた、ある花の昔の漢字を問う漢字なぞ。二貝の女が木にかかると聞きかえ、答えは櫻(桜の旧字)。","illustration_scene":"朝日が差す昔の町並み。2階建ての古い町家の、2階の窓辺に、着物の人が後ろ姿で立っている。通りには石だたみと、無地ののれんのかかった店先。空に朝焼けの雲。町家の屋根の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 旧字体「櫻」を「二階の女が気にかかる(二貝の女が木にかかる)」でおぼえる、昔からの字のおぼえ方を問いの形にしたもの(作者不詳)。流布例: https://detail.chiebukuro.yahoo.co.jp/qa/question_detail/q14110088114 ・ https://www.yuraimemo.com/6/ (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A116
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '硬貨10枚を、3つのコップに残らず入れたい。全てのコップに1枚以上入れ、硬貨の枚数は全て奇数にすること。硬貨を割るのはなし。どうする?',
        '3枚・4枚・3枚と入れ、3枚のコップを4枚のコップに重ねる',
        '{"hook":"奇数を3つ足すと奇数だぞ?","hint":"コップは並べるだけじゃないぞ!","question":"硬貨10枚を、3つのコップに残らず入れたい。全てのコップに1枚以上入れ、硬貨の枚数は全て奇数にすること。硬貨を割るのはなし。どうする?","answer":"3枚・4枚・3枚と入れ、3枚のコップを4枚のコップに重ねる","explanation":"奇数・偶数・奇数と入れ、奇数のコップを偶数のコップに重ねる。重ねた外のコップの中は3+4で7枚。3つとも奇数だ。","coach_comment":"ルールのすき間に、答えがあるぞ!","tags":["なぞなぞ","朝の一問","発想転換"],"summary":"硬貨 10 枚を 3 つのコップに残らず入れ、どのコップも 1 枚以上かつ中の枚数を奇数にする発想転換パズル。答えは奇数・偶数・奇数と入れて、奇数のコップを偶数のコップに入れる。","illustration_scene":"朝日が差す台所のテーブル。透明な空のコップが3つ、横一列に間をあけて置いてある。手前に、無地の金色の硬貨が10枚、ばらばらに散らばっている。テーブルクロスは青いチェック柄。窓から朝日。コップの上に大きな「?」。人物と、「?」以外の文字・数字は描かない。"}',
        '類型: 硬貨 10 枚を 3 つのコップに奇数ずつ入れる、入れ物を入れ子にして二重に数える発想転換パズル(作者不詳。英語圏で広く流布)。流布例: https://www.geeksforgeeks.org/?p=168017 ・ https://futilitycloset.com/2005/12/20/one-lump-or-two (2026-11-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
