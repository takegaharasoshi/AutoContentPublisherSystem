-- 2026-12-05 問題ストック補充投入(見回りの清書分 1 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-05/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A117
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'カードの言葉と数は、だれもが子どものころに覚えた決まりで結ばれている。「?」に入る数はいくつだ?',
        '16(ライオン=獅子=しし十六)',
        '{"hook":"ライオンは1日20時間寝るらしいぞ!","hint":"葉は「はっぱ」とも言うぞ!","question":"カードの言葉と数は、だれもが子どものころに覚えた決まりで結ばれている。「?」に入る数はいくつだ?","answer":"16(ライオン=獅子=しし十六)","explanation":"葉ははっぱで八八64、ミートは肉で二九18、昼すぎは午後で五五25。どれも九九の読みだ。ライオンは獅子、四四16だぞ。","coach_comment":"言いかえる力は、一生モノの筋肉だ!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"葉=64・ミート=18・昼すぎ=25・ライオン=?(カードのイラストで見せる)の「?」を問う法則発見。言葉を言いかえると九九の読み(はっぱ・にく・ごご)になり、ライオンは獅子=しし十六で答えは 16。","illustration_scene":"朝日が差し込む机の上。白い大きなカードが1枚、正面を向いて立ててある。カードには黒い太い字で大きく、縦に4行「葉=64」「ミート=18」「昼すぎ=25」「ライオン=?」とだけ書いてある。「?」は赤でひとまわり大きい。カードのわきに鉛筆立てとコーヒーカップ。窓から朝日。人物と、この4行以外の文字・数字は描かない。"}',
        '類型: かけ算九九の唱え方(はっぱ六十四・にく十八・ごご二十五・しし十六)を言葉に重ねるなぞなぞ(「木に64個あるもの = 葉っぱ」の型。作者不詳。言いかえを挟む 4 つを 1 枚のカードに組んだ並べ方は書き下ろし)。流布例: https://quiz.ragnet.co.jp/trick-riddle/8 (2026-12-01 に直接開いて確認。「木に64個あるものは?」の問題)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
