-- 2026-11-30 見回り 4 回目(relay)の清書分 C108・C109 だけの投入 SQL(C106・C107 は 3 回目に投入済み)
-- C108
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '妻が夫に頼んだ。「牛乳を1つ買ってきて。卵があったら6つね」。夫は牛乳を6つ買って帰り、卵は買わなかった。店に卵はあった。夫はふざけていない。なぜ?',
        '「卵があれば牛乳を6つ」と受け取った',
        '{"hook":"頼んだとおりに買ったぞ!","hint":"夫は言葉どおりに動いたぞ!","question":"妻が夫に頼んだ。「牛乳を1つ買ってきて。卵があったら6つね」。夫は牛乳を6つ買って帰り、卵は買わなかった。店に卵はあった。夫はふざけていない。なぜ?","answer":"「卵があれば牛乳を6つ」と受け取った","explanation":"「卵があったら6つね」を、夫は「店に卵があったら、牛乳を6つ」と受け取った。卵はあったから、牛乳を6つ買った。言葉どおりに動いただけだ。","coach_comment":"頼みごとは、最後まで言い切れ!","tags":["水平思考","夜の一問","言葉のわな"],"summary":"「牛乳を1つ買ってきて。卵があったら6つね」と頼まれた夫が、牛乳を 6 つ買い卵を買わなかった理由を問う。「卵があれば牛乳を 6 つ」と条件文として受け取った。","illustration_scene":"夜の玄関。ドアをあけて帰ってきた夫が後ろ姿で立ち、両手に、ふくらんだ大きな買い物袋を3つずつさげている。袋の口はしっかり結んであり、中身は見えない。奥のろうかに、妻が黒いシルエットで立ち、両手を腰に当てて首をかしげている。玄関の明かりと、ドアの外に三日月。2人の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 頼みごとの「〜があったら 6 つ」を条件文として受け取る定番の小話を問いの形にしたもの(作者不詳。プログラマーの夫の形で広く流布)。流布例: https://journeys.dartmouth.edu/folklorearchive/?p=7006 ・ https://outsidethebeltway.com/?p=79520 (2026-11-30 に直接開いて確認)。職業は外した。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C109
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '大金持ちが銀行で5万円だけ借り、担保に高級車を預けて旅に出た。2週間後、利子の数百円を払って車を引き取った。お金には少しも困っていない。なぜ借りた?',
        '格安で安全な駐車場がわりにした',
        '{"hook":"金持ちがなぜか借金だ!","hint":"お金のほかの得を探せ!","question":"大金持ちが銀行で5万円だけ借り、担保に高級車を預けて旅に出た。2週間後、利子の数百円を払って車を引き取った。お金には少しも困っていない。なぜ借りた?","answer":"格安で安全な駐車場がわりにした","explanation":"ねらいはお金ではなく、車の預け先だ。銀行は担保の車をしっかり保管してくれる。2週間の駐車料金が、利子の数百円ですんだわけだ。","coach_comment":"ものの使い道は一つじゃないぞ!","tags":["水平思考","夜の一問","発想転換"],"summary":"大金持ちが高級車を担保に 5 万円だけ借りて旅に出て、2 週間後に利子の数百円で車を引き取った理由を問う水平思考。答えは格安で安全な駐車場がわり。","illustration_scene":"夜の銀行の前。石づくりの建物の入口に明かりがともる。入口の前に、つやのある赤い高級車が1台とまっている。そのわきに、旅行かばんを持った紳士が後ろ姿で立ち、片手で車のかぎを、制服の行員に差し出している。行員も後ろ姿。空に三日月と星。車の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 借金の目的がお金ではなく担保の車の保管にある定番の小話を問いの形にしたもの(作者不詳。車種や人物を変えて広く流布)。流布例: https://forums.anandtech.com/threads/free-parking.1500000 ・ https://news.amomama.com/267306-daily-joke-resourceful-millionaire-takes.html (2026-11-30 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
