-- 2027-01-02 問題ストック補充投入(見回りの清書分 4 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2027-01-02/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A142
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '黒板の言葉は、だれもが知っている順番でならんでいる。声に出せば分かるぞ。「?」に入るのはなんだ?',
        'ぽん(一本、二本…と数えて、六本)',
        '{"hook":"外国の人が、ここでつまずくらしいぞ!","hint":"筆箱の中を、数えてみろ!","question":"黒板の言葉は、だれもが知っている順番でならんでいる。声に出せば分かるぞ。「?」に入るのはなんだ?","answer":"ぽん(一本、二本…と数えて、六本)","explanation":"いっぽん、にほん、さんぼん、よんほん、ごほん。「本」の読み方は、前の数で変わる。次は六本、ろっぽんだから「ぽん」だ。","coach_comment":"当たり前の言葉ほど、声に出してみろ!","tags":["法則発見","朝の一問","言葉"],"summary":"黒板の「ぽん・ほん・ぼん・ほん・ほん・?」の?に入る音を問う法則発見。答えは、一本から六本まで数えたときの「本」の読み方で「ぽん」。","illustration_scene":"朝日が差す教室の黒板を、正面から大きく見た絵。緑の黒板の中央に、白いチョークの太く大きなひらがなで、横1行に「ぽん・ほん・ぼん・ほん・ほん・?」とだけ書いてある。「?」は赤いチョーク。黒板の下の台は空で、手前に木の机といすがならぶ。窓から朝日。人物と、この1行以外の文字・数字は描かない。"}',
        '類型: 法則発見(領域の飛躍)(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは事実(いっぽん・にほん・さんぼん・よんほん・ごほん・ろっぽん、の読み方): https://www.tofugu.com/japanese/japanese-counter-hon/ (2026-12-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A143
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '黒板に、白い丸と黒い丸が一列にならんでいる。学校にある、あるものと同じならび方だ。「?」に入るのは白と黒のどっち? 白黒が交互、ではないぞ。',
        '白(ピアノの鍵盤。白が2つ続く所)',
        '{"hook":"キミも一度は、さわったはずだ!","hint":"音楽の時間を、思い出してみろ!","question":"黒板に、白い丸と黒い丸が一列にならんでいる。学校にある、あるものと同じならび方だ。「?」に入るのは白と黒のどっち? 白黒が交互、ではないぞ。","answer":"白(ピアノの鍵盤。白が2つ続く所)","explanation":"ドから順に、ピアノの白と黒の鍵盤をならべた形だ。ミとファの間には、黒い鍵盤がない。だから、5番目のミの白の次は、ファの白が続くのだ。","coach_comment":"見なれた物ほど、じっくり見てみろ!","tags":["法則発見","朝の一問","ひらめき"],"summary":"黒板に一列にならぶ白と黒の丸の、6番目の色を問う法則発見。答えは白。ドからシまでのピアノの鍵盤のならびで、ミとファの間に黒い鍵盤がないから。","illustration_scene":"朝日が差す教室の黒板を、正面から大きく見た絵。緑の黒板の中央に、同じ大きさの丸が横1列に等間隔でならぶ。左から、白・黒・白・黒・白、次に赤い「?」、続けて黒・白・黒・白・黒・白。丸は全部で11個。白い丸は白でぬりつぶし、黒い丸は黒でぬって白い細いふち。手前に木の机といす。窓から朝日。人物と、「?」以外の文字・数字は描かない。"}',
        '類型: 法則発見(領域の飛躍)(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは事実(幹音の鍵を白、その間の派生音の鍵を黒と呼ぶこと。ドからシまでの色の並びは、よく知られた事実): https://ja.wikipedia.org/wiki/鍵盤_(楽器) (2026-12-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A144
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '黒板の「3・5・8・?」は、日本で買い物をする人みんなにかかわる数だ。順番に変わってきた。「?」はいくつだ? 13ではないぞ。',
        '10(消費税の税率。%)',
        '{"hook":"この数からは、だれも逃げられないぞ!","hint":"レシートの下の方を、思い出せ!","question":"黒板の「3・5・8・?」は、日本で買い物をする人みんなにかかわる数だ。順番に変わってきた。「?」はいくつだ? 13ではないぞ。","answer":"10(消費税の税率。%)","explanation":"1989年に3%で始まった消費税は、5%、8%と上がり、いまの標準は10%。3+5=8、5+8=13の足し算に見えるのは、たまたまだ。","coach_comment":"数字を見たら、暮らしも思い出せ!","tags":["法則発見","朝の一問","ひらめき"],"summary":"黒板の「3・5・8・?」の?を問う法則発見。足し算で13と読みたくなるが、答えは10。日本の消費税の税率の移り変わり。","illustration_scene":"朝日が差す教室の黒板を、正面から大きく見た絵。緑の黒板の中央に、白いチョークの太く大きな字で、横1行に「3・5・8・?」とだけ書いてある。「?」は赤いチョークで、ひとまわり大きい。手前に木の机といすがならび、窓ぎわに緑の葉の鉢植え。窓から朝日。人物と、この1行以外の文字・数字は描かない。"}',
        '類型: 法則発見(領域の飛躍)(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは事実(消費税が 1989 年に 3% で導入され、5%・8%・10% へ引き上げられたこと。いまの標準税率が 10% であること): https://ja.wikipedia.org/wiki/日本の消費税 https://www.nta.go.jp/taxes/shiraberu/taxanswer/shohi/6303.htm (2026-12-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C134
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        'はかりに、水の入ったコップをのせた。水の中に、指を1本だけ入れる。コップにはふれず、水もこぼれない。はかりの目もりは、増える? 減る? それとも変わらない?',
        '増える(指が押しのけた水の分)',
        '{"hook":"台所のはかりで、今夜ためせるぞ!","hint":"おふろで体が軽くなるのは、なぜだ!","question":"はかりに、水の入ったコップをのせた。水の中に、指を1本だけ入れる。コップにはふれず、水もこぼれない。はかりの目もりは、増える? 減る? それとも変わらない?","answer":"増える(指が押しのけた水の分)","explanation":"水は指を上へ押し、指は同じ力で水を下へ押し返す。その力がコップを通って、はかりに伝わる。増えるのは、指が押しのけた水の重さの分だ。","coach_comment":"ふれていなくても、力は伝わるぞ!","tags":["ひっかけ","夜の一問","直感"],"summary":"はかりにのせたコップの水に、コップにふれずに指を1本入れると、目もりがどうなるかを問う直感のひっかけ。答えは増える(指が押しのけた水の重さの分)。","illustration_scene":"夜の台所の机を、正面から見た絵。机の中央に、平たい台の四角いはかり。その上に、水が半分ほど入った透明なガラスのコップ。コップの真上から、人さし指を下へのばした手が1つ近づき、指先は水面の少し上にある。つり下げランプのあかりがやわらかく、窓の外は夜空と月。上の空間に大きな「?」。はかりの正面は無地。「?」以外の文字・数字は描かない。"}',
        '類型: ひっかけ・直感(はかりと水の定番)。流布例: https://lecdem.physics.umd.edu/question-of-the-week-archive/114-qotw-002-with-answer.html https://www.stonybrook.edu/commcms/physics-lab-demo/f.-fluid-mechanics/f2.-buoyancy/reaction-buoyant-force.php (2026-12-28 に確認。水に指を入れると、水の側が下がる大学の理科の実演)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
