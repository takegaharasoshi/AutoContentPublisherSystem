-- 2026-12-21 問題ストック補充投入(見回りの清書分 1 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-21/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- C123
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '旅人が道ばたの農夫に聞いた。「町まで何分かかる?」。農夫は答えない。怒った旅人が歩きだすと、後ろから「30分だ!」。なぜ、さっきは答えなかった?',
        '歩く速さを見ないと分からなかった',
        '{"hook":"だまっていたのには、わけがある!","hint":"農夫は旅人の足を見ていたぞ!","question":"旅人が道ばたの農夫に聞いた。「町まで何分かかる?」。農夫は答えない。怒った旅人が歩きだすと、後ろから「30分だ!」。なぜ、さっきは答えなかった?","answer":"歩く速さを見ないと分からなかった","explanation":"町までの時間は、歩く速さで変わる。農夫は旅人の歩くところを見て、はじめて「この速さなら30分」と言えた。いじわるではなく、正直だったのだ。","coach_comment":"答えを急ぐな、まず一歩ふみ出せ!","tags":["とんち","夜の一問","受け答え"],"summary":"町までの時間を聞かれた農夫がすぐに答えず、旅人が歩きだしてから「30分だ」と教えた理由を問うとんち話。答えは、歩く速さを見ないと分からなかったから。","illustration_scene":"夜の一本道。月明かりの下、道ばたに木の柵と、柵に立てかけたくわが1本。柵のそばに、麦わら帽子の農夫の後ろ姿。道の先へ歩いていく旅人の後ろ姿が小さく見え、そのずっと先に町の明かり。空に星と三日月。農夫の頭の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: とんち話(道をたずねた旅人に、歩くところを見てから時間を答える農夫。北アメリカの昔話として、また古い賢者の話として流布)。流布例: https://sites.pitt.edu/~dash/traveltales.html (2026-12-21 に開いて確認。農夫がはじめは答えず、歩きだした旅人に「1 時間くらいだ」と叫び、歩く速さが分からなかったと説明する)。時間の数字は書きかえた。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
