-- 2026-11-w3 問題ストック補充投入(夜の残り 4 問 C101〜C104。レビュー承認後に実行)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-w3/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- C101
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '論理に強い3人に、店員が順に聞いた。「3人ともコーヒーでいいですか?」前の2人の返事を聞いた3人目は「はい」と言い切った。なぜ?',
        '前の2人もコーヒーだと分かったから',
        '{"hook":"3人目だけが言い切った!","hint":"2人の返事の意味を考えろ!","question":"論理に強い3人に、店員が順に聞いた。「3人ともコーヒーでいいですか?」前の2人の返事を聞いた3人目は「はい」と言い切った。なぜ?","answer":"前の2人もコーヒーだと分かったから","explanation":"飲まない人は、すぐ「いいえ」と言える。「分かりません」は、自分は飲むが他の人は知らないという意味だ。2人とも飲むと分かり、3人目は言い切れた。","coach_comment":"言わない言葉にも耳をすませ!","tags":["論理パズル","夜の一問","推理"],"summary":"「3人ともコーヒーでいいですか?」に前の 2 人が「分かりません」(吹き出しの絵で見せる)と答え、3 人目が「はい」と言い切れた理由を問う。飲まない人は「いいえ」と言えるため。","illustration_scene":"夜の喫茶店。横長のテーブルに、めがねをかけた賢そうな学者風の3人がこちら向きで横に並んで座る。左から白衣の人、分厚い本をかかえた人、角帽の人。右はしにエプロン姿の店員が伝票とペンを持って立ち、3人にたずねている。左の人と中央の人は首をかしげ、頭上の吹き出しにそれぞれ「分かりません」。右の人は自信のある笑顔で、吹き出しに「はい」。テーブルに水のグラスが3つ。吹き出しの中以外に文字は描かない。"}',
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
        '3人のうち1人だけがうそつきで、2人は正直者。3人はそれぞれ、指をさした相手を「うそつきだ!」と言っている。うそつきは、だれ?',
        'B',
        '{"hook":"3人の言い分を裁け!","hint":"1人ずつ疑ってみろ!","question":"3人のうち1人だけがうそつきで、2人は正直者。3人はそれぞれ、指をさした相手を「うそつきだ!」と言っている。うそつきは、だれ?","answer":"B","explanation":"Aがうそつきなら、Bは正直でCもうそつきになり2人。Cがうそつきなら、Aの話もうそで2人。Bのときだけ、AとCの話が両方本当になる。","coach_comment":"疑うなら順番に、公平にだ!","tags":["論理パズル","夜の一問","推理"],"summary":"1 人だけうそつきの 3 人が指をさして相手をうそつきだと言う(A→B・B→C・C→B。向きはイラストで見せる)。3 通りを確かめると B だけがつじつまが合う。","illustration_scene":"夜の公園。街灯の下、3人の子どもがこちら向きで横に並ぶ。左から赤・青・黄色の上着で、胸に大きく「A」「B」「C」。左のAは右手をのばし、となりのBを指さす。真ん中のBは右どなりのCを指さす。右のCは左どなりのBを指さす。3人ともおこった顔で、それぞれの頭上の吹き出しに「うそつきだ!」。奥に木とブランコ、空に星。吹き出しと「A」「B」「C」以外の文字は描かない。"}',
        '類型: 1 人だけがうそつきの 3 人の発言からうそつきを決める論理パズル(作者不詳)。流布例: https://www.folj.com/puzzle-detail/294.htm (2026-11-19 に直接開いて確認)。要注意: 確認できたのは1ドメインのみ。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
