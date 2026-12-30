-- 2026-12-30 問題ストック補充投入(見回りの清書分 3 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-30/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A139
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'どのビルにもいて、昼も夜も全力で走っている。出口はすぐ目の前なのに、一度も外へ出たことがない。だれだ?',
        '非常口のマークの人',
        '{"hook":"キミも今日、かならず会っているぞ!","hint":"天井の近くを、見上げてみろ!","question":"どのビルにもいて、昼も夜も全力で走っている。出口はすぐ目の前なのに、一度も外へ出たことがない。だれだ?","answer":"非常口のマークの人","explanation":"緑の標識の中で、出口へかけこむ姿のまま止まっている人だ。建物の中で昼も夜も休まず、いざというときの逃げ道を教えてくれている。","coach_comment":"逃げ道は、元気なうちに見ておけ!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"どのビルにもいて昼も夜も全力で走り、出口が目の前なのに外へ出たことがない人を当てる見立てのなぞなぞ。答えは非常口のマークの人。","illustration_scene":"朝のオフィス街を、ななめ上から見た広い絵。高さのちがうビルが、通りの両側にずらりとならぶ。かべはクリーム色や水色の無地で、四角い窓がきちんとならぶ。屋上には植木。空は明るく、奥のビルの間から朝日。中央の上の空に大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(非常口の標識に、決まったピクトグラムが使われていること): https://ja.wikipedia.org/wiki/非常口 (2026-12-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A140
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '物語の中で暮らし、毎晩少しずつ奥へ引っこす。結末までたどり着いたとたん、用ずみになって追い出される。なんだ?',
        'しおり(本にはさむ物)',
        '{"hook":"旅の終わりは、いつも突然だ!","hint":"寝る前の、あの時間を思い出せ!","question":"物語の中で暮らし、毎晩少しずつ奥へ引っこす。結末までたどり着いたとたん、用ずみになって追い出される。なんだ?","answer":"しおり(本にはさむ物)","explanation":"読んだ所にはさむから、読み進めるたびに本の奥へ動いていく。最後のページまで読み終わると、もう目印はいらない。だから本から抜かれてしまうのだ。","coach_comment":"読みかけの本、今夜は1ページ進めろ!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"物語の中で暮らして毎晩少しずつ奥へ引っこし、結末にたどり着くと追い出される物を当てる見立てのなぞなぞ。答えはしおり。","illustration_scene":"夜明けの村の道。大きなふろしき包みをせおい、つえをついて歩く小さな旅人が1人。横向きで、顔は明るくにこにこしている。道は丘の奥へ曲がりくねって続き、ところどころに小さな家がならぶ。空はうすい桃色で、丘の向こうに朝日。上の空に大きな「?」。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(本のページに目印をつける物であること): https://ja.wikipedia.org/wiki/栞 (2026-12-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A141
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '同じ家の、上と下に住む2人。1人は立ったまま、もう1人は歩いたままだ。かわりばんこに起きるので、顔を合わせたことは一度もない。だれだ?',
        '歩行者用信号の、赤い人と青い人',
        '{"hook":"すれちがいの毎日も、仕事のうちだ!","hint":"今朝も、どちらかに会ったはずだ!","question":"同じ家の、上と下に住む2人。1人は立ったまま、もう1人は歩いたままだ。かわりばんこに起きるので、顔を合わせたことは一度もない。だれだ?","answer":"歩行者用信号の、赤い人と青い人","explanation":"上の赤い人は立ち、下の青い人は歩いている。2人が同時に光ることはないので、会うことはない。1人が消えると、もう1人が起きるのだ。","coach_comment":"上の人が起きていたら、キミも止まれ!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"同じ家の上と下に住み、1人は立ったまま、もう1人は歩いたままで、かわりばんこに起きる2人を当てる見立てのなぞなぞ。答えは歩行者用信号の赤い人と青い人。","illustration_scene":"朝の静かな住宅街を、正面から見た絵。中央に、細長い2階建ての小さな家が1軒。かべはクリーム色、屋根はこげ茶。1階と2階に、四角い窓が1つずつ。2階の窓はカーテンが閉まり、1階の窓は開いて花の鉢がある。左右は低い生け垣と木。空に朝日と大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(上は立っている人形の赤、下は歩いている人形の青、の2つの面があること): https://ja.wikipedia.org/wiki/日本の交通信号機 (2026-12-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
