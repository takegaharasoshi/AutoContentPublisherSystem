-- 2026-11-w3 問題ストック補充投入(夜の先行 3 問 C98・C99・C100。レビュー承認後に実行)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-w3/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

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
