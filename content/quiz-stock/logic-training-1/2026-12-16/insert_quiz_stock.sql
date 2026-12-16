-- 2026-12-16 問題ストック補充投入(見回りの清書分 5 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-16/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A124
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '勝ったチームは、後ろへ後ろへと下がっていく。負けたチームは、前へ前へと進んでいく。だれもがやったことのある勝負だ。なんだ?',
        '綱引き',
        '{"hook":"昔は五輪の種目だったらしいぞ!","hint":"押すんじゃない、その逆だ!","question":"勝ったチームは、後ろへ後ろへと下がっていく。負けたチームは、前へ前へと進んでいく。だれもがやったことのある勝負だ。なんだ?","answer":"綱引き","explanation":"綱引きは、綱を自分の側へ引きこんだほうが勝ち。勝つチームは後ろへ下がり、負けるチームは前へ引きずられる。進むほど負ける、あべこべの勝負だ。","coach_comment":"今日も仲間と息を合わせろ!","tags":["なぞなぞ","朝の一問","あべこべ"],"summary":"勝ったチームは後ろへ下がり、負けたチームは前へ進む、だれもがやったことのある勝負を問うなぞなぞ。答えは綱引き。","illustration_scene":"朝日が窓から差しこむ体育館。真ん中に格闘技の四角いリング。リングの上に、離れて向かい合う選手が2人(遠くから小さく、顔は描かない)。左の選手は後ろへ下がりながら両手を上げ、頭の上に金のトロフィー。右の選手は前へ進みながら肩を落としている。足もとに進む向きの矢印を1本ずつ。2人のあいだには何もなく、手にも何も持たない。上に大きな「?」。「?」以外の文字・数字は描かない。"}',
        '類型: あべこべを言うなぞなぞ(見回りの書き下ろし。なぞなぞの形の流布例は見つけていない)。後ろ向きに進んで勝つ競技の例として挙がる雑学(作者のいる問題ではない)。流布例: https://boards.straightdope.com/t/backwards-sports/69463.md (2026-12-14 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A125
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '入口は1つなのに、出口は2つ。毎朝、入口から入ったものが、そのままの姿で左右の出口から1つずつ出てくる。夜にはまた空っぽ。体の中の話ではないぞ。なんだ?',
        'ズボン(パンツでも正解)',
        '{"hook":"朝のしたくに、なぞがあるぞ!","hint":"着がえのときを思い出せ!","question":"入口は1つなのに、出口は2つ。毎朝、入口から入ったものが、そのままの姿で左右の出口から1つずつ出てくる。夜にはまた空っぽ。体の中の話ではないぞ。なんだ?","answer":"ズボン(パンツでも正解)","explanation":"腰の大きな穴が入口で、すその2つの穴が出口。毎朝、両足を入れると、左右から片足ずつ出てくる。夜にぬげば、また空っぽというわけだ。","coach_comment":"今日も両足で、しっかり進め!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"入口は1つで出口は2つ、毎朝入ったものがそのままの姿で左右から1つずつ出てきて、夜には空っぽになる物を問うなぞなぞ(体の中の話ではない)。答えはズボン。","illustration_scene":"朝日が差しこむ部屋。開いたたんすの引き出しから、たたんだ無地のタオルとハンカチがのぞいている。たんすの横に、文字盤に数字のない目覚まし時計。床に小さな丸いラグ。窓のカーテンがゆれている。たんすの上に大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 物の形を言うなぞなぞ(見回りの書き下ろし。同じ形のなぞなぞの流布例は見つけていない)。確かめたのは物の事実(2 本に分かれた筒に片足ずつ入れてはく衣服であること): https://ja.wikipedia.org/wiki/ズボン (2026-12-14 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A126
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'じょうずな人ほど、だれにも会えない。へたな人ほど、すぐに声をかけられる。なんの遊びだ?',
        'かくれんぼ',
        '{"hook":"世界大会まである遊びらしいぞ!","hint":"鬼の気持ちになってみろ!","question":"じょうずな人ほど、だれにも会えない。へたな人ほど、すぐに声をかけられる。なんの遊びだ?","answer":"かくれんぼ","explanation":"かくれるのがうまい人は、鬼に見つからないので、だれにも会えない。へたな人は、すぐ見つかって「みーつけた」と声をかけられる、というわけだ。","coach_comment":"今日は自分から、会いに行け!","tags":["なぞなぞ","朝の一問","あべこべ"],"summary":"じょうずな人ほどだれにも会えず、へたな人ほどすぐに声をかけられる遊びを問うなぞなぞ。答えはかくれんぼ。","illustration_scene":"朝日が差す公園。大きな木が1本と、丸いしげみが3つ、すべり台とベンチ。木の葉のあいだから朝の光がこぼれている。地面に小鳥が2羽。空に大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: あべこべを言うなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは遊びの事実(鬼が隠れた子をさがす遊びで、最後まで見つからなかった子が優秀とされること): https://ja.wikipedia.org/wiki/かくれんぼ (2026-12-14 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C120
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '戦いから戻った飛行機は、つばさが穴だらけ。エンジンに穴のある機は1機もない。鉄板で補強すべき場所はどこ? なぜ?',
        'エンジン(そこに当たった機は戻れなかった)',
        '{"hook":"飛行機は雷に打たれても平気らしいぞ!","hint":"見えていない機も、数えるんだ!","question":"戦いから戻った飛行機は、つばさが穴だらけ。エンジンに穴のある機は1機もない。鉄板で補強すべき場所はどこ? なぜ?","answer":"エンジン(そこに当たった機は戻れなかった)","explanation":"穴は「当たっても帰れた場所」のしるし。エンジンに当たった機は、戻れなかったから見えないだけ。ある統計学者がそう見抜いた、と伝えられる話だ。","coach_comment":"見えないものにこそ、答えがある!","tags":["水平思考","夜の一問","逸話"],"summary":"戦いから戻った飛行機はつばさが穴だらけで、エンジンに穴のある機はない。鉄板で補強すべき場所と理由を問う水平思考。答えはエンジン(当たった機は戻れなかった)。","illustration_scene":"夜の格納庫。天井の明かりの下に、プロペラ機が3機ならぶ。どの機も、つばさと胴体に丸い小さな穴がたくさんあいている。機首のエンジンのまわりだけは、どの機もきれいで穴が1つもない。床に工具箱と脚立。開いた扉の向こうに星空と三日月。機体の上に大きな「?」。人物は描かない。「?」以外の文字・数字・マークは描かない。"}',
        '類型: 戻った機の穴の少ない所を守るべきだと統計学者が指摘したという逸話(実在の学者の話として広く流布。細部はページごとに食い違うので、解説は「と伝えられる」にとどめた)。流布例: https://nautil.us/this-wwii-story-made-us-better-thinkers-353414 ・ https://www.wearethemighty.com/popular/how-the-allies-saved-bombers/ (2026-12-07 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C121
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '2匹のカエルが、ミルクの入った深いつぼに落ちた。壁はつるつるで登れない。1匹はすぐあきらめた。もう1匹は、朝には外にいた。助けは来ていない。なぜ?',
        'もがき続けてミルクがバターに固まった',
        '{"hook":"カエルは体長の何倍も跳ぶらしいぞ!","hint":"足もとが変われば、跳べるぞ!","question":"2匹のカエルが、ミルクの入った深いつぼに落ちた。壁はつるつるで登れない。1匹はすぐあきらめた。もう1匹は、朝には外にいた。助けは来ていない。なぜ?","answer":"もがき続けてミルクがバターに固まった","explanation":"あきらめずに足を動かし続けたので、かき回されたミルクがバターに固まった。それを足場にして跳び出した、という寓話だ。本当にできるかは別の話だぞ。","coach_comment":"もがいた分だけ、足場ができる!","tags":["水平思考","夜の一問","寓話"],"summary":"ミルクの入った深いつぼに落ちた2匹のカエルのうち、あきらめなかった1匹が朝には外にいたわけを問う水平思考。答えは、もがき続けてミルクがバターに固まり足場になった。","illustration_scene":"夜の納屋。わらの山のそばに、口の広い大きな陶器のつぼが1つ。つぼは横から見た姿で、中は見えない。窓から月の光が差し、つぼのふちを照らしている。壁に木のくわとバケツ。つぼの外の床に、小さなカエルが1匹ちょこんと座っている(後ろ姿)。つぼの上に大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: ミルクの桶に落ちた 2 匹のカエルの寓話(作者不詳。かき続けた 1 匹が、固まったミルクを足場にして出る形で広く流布)。流布例: https://www.vedantu.com/stories/two-frogs-in-the-buttermilk-story ・ https://cvnews.com.au/?p=254078 (2026-12-07 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
