-- 2026-12-31 問題ストック補充投入(見回りの清書分 4 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-31/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- C130
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '空港で、ふつうの床と動く歩道を通って乗り場へ急ぐ。どちらの上でも歩き続けるが、10秒だけなら走れる。早く着くには、どちらの上で走るのが得? それとも同じ?',
        'ふつうの床(動く歩道には長く乗る方が得)',
        '{"hook":"急いでいる日の、10秒の使い道だ!","hint":"走る場所で、何が変わるか考えろ!","question":"空港で、ふつうの床と動く歩道を通って乗り場へ急ぐ。どちらの上でも歩き続けるが、10秒だけなら走れる。早く着くには、どちらの上で走るのが得? それとも同じ?","answer":"ふつうの床(動く歩道には長く乗る方が得)","explanation":"10秒走ってかせげる距離は、どちらの上でも同じ。でも動く歩道で走ると早く降りてしまい、運んでもらえる時間がへる。だから走るのは、ふつうの床だ。","coach_comment":"楽な所ほど、ゆっくり味わえ!","tags":["ひっかけ","夜の一問","直感"],"summary":"ふつうの床と動く歩道を通って急ぐとき、10秒だけ走るならどちらの上が得かを問う直感のひっかけ。答えはふつうの床(歩道で走ると、運んでもらえる時間がへる)。","illustration_scene":"夜の空港の長い通路を、後ろから見た絵。手前はつるつるの床で、その先に、低い手すりのついた動く歩道がまっすぐ奥へのびる。さかい目の手前に、小さなスーツケースを引いて急ぐ人の後ろ姿が1人。横の大きな窓の外は夜空と、とまっている飛行機。天井のあかりはやわらかい。上の空間に大きな「?」。「?」以外の文字・数字は描かない。"}',
        '類型: ひっかけ・直感(動く歩道の定番)。流布例: https://sigh.github.io/puzzles/airport-walkway https://ancom3.blogspot.com/2008/12/puzzle-from-terence-tao.html (2026-12-24 に確認。動く歩道とふつうの床のどちらで走ると得かという問題と、床で走る方が早いという答え)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C131
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        'フライパンにのるパンは2枚まで。片面を焼くのに1分かかる。3枚を両面とも焼きたい。2枚を焼きあげてから残りの1枚を焼くと4分だ。これを3分で焼くには?',
        '片面ずつ入れかえ、いつも2枚焼く',
        '{"hook":"夜食のトースト、1分でも早く!","hint":"焼きかけのパンを、よく見てみろ!","question":"フライパンにのるパンは2枚まで。片面を焼くのに1分かかる。3枚を両面とも焼きたい。2枚を焼きあげてから残りの1枚を焼くと4分だ。これを3分で焼くには?","answer":"片面ずつ入れかえ、いつも2枚焼く","explanation":"1分目はAとBの表。2分目はBを外し、Aの裏とCの表。3分目はBとCの裏。片面だけ焼いたパンを一度外せば、いつも2枚ずつ焼けて、ちょうど3分だ。","coach_comment":"あいた場所を、遊ばせるな!","tags":["段取り","夜の一問","ひらめき"],"summary":"2枚までのるフライパンで、片面1分かかるパン3枚の両面を3分で焼く方法を問う段取りの定番。答えは、片面だけ焼いたパンを一度外して、いつも2枚ずつ焼く。","illustration_scene":"夜の台所のコンロを、ななめ上から見た絵。黒くて丸い大きなフライパンに、四角い食パンが2枚ならんでのっている。となりの白い皿に、まだ白い食パンが1枚。つり下げランプのあかりがやわらかく、奥の窓の外は夜空と月。上の空間に大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 道具・段取り(限られた物でのくふう)。流布例: https://nrich.maths.org/node/62582 https://mathsisfun.com/puzzles/toast.html (2026-12-24 に確認。2 枚ずつ片面だけ焼ける道具で 3 枚の両面を焼く問題と、6 つの面を 2 つずつ焼く答え)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C132
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '100メートル走で、兄は弟に10メートルの差で勝った。もう一度、兄だけ10メートル後ろから走る。速さは2人とも前と同じ。勝つのはどっち? それとも同時?',
        '兄(90メートル地点で並び、そこから抜く)',
        '{"hook":"10メートルのハンデ、どう見る!","hint":"ゴールの手前で、何が起きる!","question":"100メートル走で、兄は弟に10メートルの差で勝った。もう一度、兄だけ10メートル後ろから走る。速さは2人とも前と同じ。勝つのはどっち? それとも同時?","answer":"兄(90メートル地点で並び、そこから抜く)","explanation":"前のレースで、兄が100メートル走る間に弟は90メートル。だから今度は、ゴールの10メートル手前で2人が並ぶ。残りは、足の速い兄が前に出る。","coach_comment":"並んでからが、本当の勝負だ!","tags":["ひっかけ","夜の一問","直感"],"summary":"100メートル走で弟に10メートル差で勝った兄が、10メートル後ろから走るとどちらが勝つかを問う直感のひっかけ。答えは兄(ゴールの10メートル手前で並び、抜く)。","illustration_scene":"夜の競技場のトラックを、後ろから見た絵。となり合う2本のコースに、走り出そうとかまえる2人の後ろ姿。背の高い人が手前、背の低い人が少し先にいる。コースには白い線だけ。観客席は暗く、左右の照明塔が白く光る。空は紺色で星がある。上の空に大きな「?」。「?」以外の文字・数字は描かない。"}',
        '類型: ひっかけ・直感(かけっこの定番)。流布例: https://speedendurance.com/2015/02/25/why-handicap-races-are-unfair/ https://collegedunia.com/news/e-110-karan-and-arjun-run-a-100-metre-race-where-karan-beats-arjun-by-10-metres-gmat-problem-solving (2026-12-24 に確認。速い走者が 10 メートル後ろから走る形と、90 メートル地点で並んでそのあと抜くという説明。1 件は検索結果の要約での確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C133
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '東と西の町に、同じだけ会いたい友だちがいる。仕事の終わる時刻はばらばらで、先に来た電車で会いに行く。どちらもきっちり10分おき。なのに10回に9回は東だ。なぜ?',
        '西行きは、東行きの1分後に来るから',
        '{"hook":"どっちに行くかは、電車しだい!","hint":"時刻表を、頭の中でかいてみろ!","question":"東と西の町に、同じだけ会いたい友だちがいる。仕事の終わる時刻はばらばらで、先に来た電車で会いに行く。どちらもきっちり10分おき。なのに10回に9回は東だ。なぜ?","answer":"西行きは、東行きの1分後に来るから","explanation":"たとえば東行きが0分、西行きが1分に来る。西行きが先になるのは、その間の1分に駅へ着いたときだけ。残りの9分は、次に来るのが東行きなのだ。","coach_comment":"本数が同じでも、出番は同じじゃない!","tags":["水平思考","夜の一問","日常の謎"],"summary":"東行きも西行きも10分おきなのに、ばらばらな時刻に駅へ来て先の電車に乗ると10回に9回は東になる理由を問う。答えは、西行きが東行きの1分後に来るから。","illustration_scene":"夜の駅のホームを、後ろから見た絵。ホームの真ん中に、通勤かばんと手みやげの紙袋を持って立つ男の後ろ姿が1人。ホームの左右に1本ずつ、線路がまっすぐ奥へのびている。屋根の下に、まるいあかりが点々とつく。空は紺色で星がある。上の空に大きな「?」。「?」以外の文字・数字は描かない。"}',
        '類型: 水平思考・日常の矛盾(来る順番のかたより)。流布例: https://www.scientificamerican.com/game/math-puzzle-subway-conundrum https://www.futilitycloset.com/2012/03/27/uptown-girl (2026-12-24 に確認。どちらも 10 分おきなのに片方へばかり行くことになる問題と、片方が 1 分後に来るからという答え)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
