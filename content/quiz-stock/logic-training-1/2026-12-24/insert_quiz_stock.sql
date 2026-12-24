-- 2026-12-24 問題ストック補充投入(見回りの清書分 3 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-24/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- C126
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        'ほうきを指1本にのせ、水平につり合う所を見つけた。そこで2つに切り、重さをはかる。柄だけの長い方と、ブラシのついた短い方。重いのはどっち? それとも同じ?',
        'ブラシのついた短い方',
        '{"hook":"魔女の乗り物といえば、これだな!","hint":"腕をのばして持つと、重く感じるぞ!","question":"ほうきを指1本にのせ、水平につり合う所を見つけた。そこで2つに切り、重さをはかる。柄だけの長い方と、ブラシのついた短い方。重いのはどっち? それとも同じ?","answer":"ブラシのついた短い方","explanation":"つり合いは、重さと、指からの遠さで決まる。長い柄は遠くまでのびるから、軽くてもつり合う。短い方は近い分、重くないとつり合わないのだ。","coach_comment":"つり合っていても、中身は同じじゃない!","tags":["ひっかけ","夜の一問","つり合い"],"summary":"指1本の上で水平につり合ったほうきを、その場所で2つに切ったとき、長い柄の側とブラシの側のどちらが重いかを問う直感のひっかけ。答えはブラシのついた短い方。","illustration_scene":"夜の部屋。天井のランプの下で、長い柄のほうきが1本、横向きに水平にうかぶようにつり合っている。下からのびた手の、まっすぐ立てた人さし指1本が、ほうきを支える。指の位置は、ほうきの真ん中ではなくブラシに近い方。左に長い柄、右に大きなブラシ。ほうきの上に大きな「?」。窓の外は夜空。手のほかに人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: ひっかけ・直感(つり合いの定番)。流布例: https://www.vanderbilt.edu/physicsdemonstration/davesdemos/demonstrations/demo064.htm https://potassiumm11.imascientist.org.uk/question/if-you-balanced-a-broom-horizontally-on-your-finger-so-that-your-finger-was-exactly-on-the-brooms-center-of-gravity.html (2026-12-22 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C127
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '4枚のカード。片面は数字、もう片面は色だ。見えているのは「3」「8」「赤」「青」。「偶数の裏は必ず赤」が本当か確かめたい。めくる必要があるカードだけを選べ。',
        '「8」と「青」',
        '{"hook":"正解は1割もいなかったらしいぞ!","hint":"決まりを破るのは、どんなカードだ?","question":"4枚のカード。片面は数字、もう片面は色だ。見えているのは「3」「8」「赤」「青」。「偶数の裏は必ず赤」が本当か確かめたい。めくる必要があるカードだけを選べ。","answer":"「8」と「青」","explanation":"「偶数の裏は赤」は「赤の裏は偶数」とは言っていない。赤の裏は奇数でもよく、めくっても何も分からない。決まりが破れるのは、8の裏が青か、青の裏が偶数のときだけだ。","coach_comment":"合う証拠より、合わない証拠をさがせ!","tags":["論理","夜の一問","カード"],"summary":"「3」「8」「赤」「青」の4枚のカードで、「偶数の裏は必ず赤」を確かめるためにめくる必要があるカードを選ぶ論理の定番。答えは「8」と「青」。","illustration_scene":"夜の書斎の木の机を、ななめ上から見た絵。ランプのあかりの下に、同じ大きさのカードが4枚、横一列に間をあけてならぶ。左から順に、白地に黒い数字「3」だけのカード、白地に黒い数字「8」だけのカード、全面が赤一色の無地のカード、全面が青一色の無地のカード。カードの上の空間に大きな「?」。机の上はカードとランプだけ。人物は描かない。「3」「8」「?」以外の文字・数字は描かない。"}',
        '類型: ひっかけ・論理(4 枚カード問題。心理学の定番で、考案者の分かっている課題)。流布例: https://ja.wikipedia.org/wiki/ウェイソン選択課題 (2026-12-22 に直接開いて確認)。つかみの「1割もいなかった」は最初の実験の結果: https://en.wikipedia.org/wiki/Wason_selection_task (2026-12-24 に確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C128
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '窓を閉めた車の床に、ひもで結んだヘリウム風船がうかんでいる。車が急に走りだすと、乗っている人は後ろへのけぞった。風船は、前と後ろのどちらへ動く?',
        '前へ動く',
        '{"hook":"ヘリウムは太陽で見つかったらしいぞ!","hint":"車の中の、空気の動きを考えてみろ!","question":"窓を閉めた車の床に、ひもで結んだヘリウム風船がうかんでいる。車が急に走りだすと、乗っている人は後ろへのけぞった。風船は、前と後ろのどちらへ動く?","answer":"前へ動く","explanation":"急に走りだすと、車の中の空気は後ろへ寄る。ヘリウム風船はその空気より軽いので、押し出されて前へ動く。のけぞる人とは、逆向きなのだ。","coach_comment":"みんなと逆でも、前へ進め!","tags":["ひっかけ","夜の一問","風船"],"summary":"窓を閉めた車の床にひもで結んだヘリウム風船が、車が急に走りだしたとき前と後ろのどちらへ動くかを問う直感のひっかけ。答えは前へ動く。","illustration_scene":"夜の町の道に止まっている、丸みのある青い車を真横から見た絵。大きな横の窓は閉まっていて、中があかるく見える。車の中に黄色い風船が1つ、床からのびた1本のひもにつながって、まっすぐ真上にうかんでいる。車の上の夜空に大きな「?」。まわりは街灯と建物のあかり。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: ひっかけ・直感(車の中の風船の定番)。流布例: https://howeverythingworks.org/?p=1685 (2026-12-22 に直接開いて確認)。つかみの話: https://ja.wikipedia.org/wiki/ヘリウム (2026-12-24 に確認。1868 年に太陽の光の観測で存在の証拠が見つかった)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
