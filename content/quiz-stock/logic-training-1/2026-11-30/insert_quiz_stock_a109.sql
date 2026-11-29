-- 2026-11-30 見回り 5 回目(schedule)の清書分 A109 だけの投入 SQL(C106〜C109 は投入済み)
-- A109
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの漢字は、ある決まりで集められた仲間だ。「?」に入るのは数字ではなく、数字が化けた漢字1字。なんだ?',
        '士(十一を重ねた字。31日ない月)',
        '{"hook":"偶数かと思ったら九だぞ!","hint":"カレンダーを思い出せ!","question":"カードの漢字は、ある決まりで集められた仲間だ。「?」に入るのは数字ではなく、数字が化けた漢字1字。なんだ?","answer":"士(十一を重ねた字。31日ない月)","explanation":"二・四・六・九は、31日ない月だ。残る仲間は十一月。十と一を重ねると「士」になる。昔からの覚え方「西向く士」だぞ。","coach_comment":"今月は何日まであるか言えるか!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"二・四・六・九・?(カードのイラストで見せる)の「?」に入る漢字 1 字を問う法則発見。31 日ない月の並びで、十一を重ねた「士」(西向く士)。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、横一列に「二・四・六・九・?」とだけ書いてある。「?」は赤でひとまわり大きい。カードのわきに鉛筆と消しゴム、湯気の立つマグカップ。窓から朝日。人物と、この1行以外の文字・数字は描かない。"}',
        '類型: 31 日ない月の覚え方「西向く士」を、漢数字の並びの法則発見にしたもの(作者不詳の古くからの覚え方)。流布例: https://onwainc.co.jp/kinenbi/nishimukusamurai/ ・ https://detail.chiebukuro.yahoo.co.jp/qa/question_detail/q1482206199 (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
