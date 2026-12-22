-- 2026-12-23 問題ストック補充投入(見回りの清書分 3 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-23/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A130
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '口を開けて待ち、かむたびに歯が1本ぬけて、相手に残る。歯が全部なくなると、まとめて入れてもらい、またかみつく。なんだ?',
        'ホチキス(ステープラー)',
        '{"hook":"サメの歯は、何度でも生え変わるらしいぞ!","hint":"その歯は、箱で売っているぞ!","question":"口を開けて待ち、かむたびに歯が1本ぬけて、相手に残る。歯が全部なくなると、まとめて入れてもらい、またかみつく。なんだ?","answer":"ホチキス(ステープラー)","explanation":"歯の正体は、中にならんだ針だ。紙をかむたびに針が1本ぬけて、紙に残る。針がなくなったら、まとめて入れれば、またかみつける。","coach_comment":"今日も朝から、ガブッと食らいつけ!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"口を開けて待ち、かむたびに歯が1本ぬけて相手に残り、なくなるとまとめて入れてもらうものを問うなぞなぞ。答えはホチキス(針を歯に見立てる)。","illustration_scene":"朝日がまぶしく差しこむ部屋の木の机。机の上で、緑色のコミカルなワニが、口を思いきり大きく開けている。口の中には、同じ形の白い歯がずらりとならぶ。ワニの目の前には、白い無地の紙の束。今にもかみつきそうな、元気な横向きの姿。ワニの上に大きな「?」。机の上はワニと紙の束だけ。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(コの字形の針を紙に刺し通し、両側から曲げてとじる文具であること): https://ja.wikipedia.org/wiki/ステープラー (2026-12-22 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A132
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '同じ硬貨が4枚ある。どの1枚も、ほかの3枚すべてとふれ合うように置いてくれ。硬貨を曲げたり、穴をあけたりはなしだ。',
        '3枚を三角に寄せ、その真ん中に1枚のせる',
        '{"hook":"1円玉は、ちょうど1グラムらしいぞ!","hint":"机の上だけが、世界じゃないぞ!","question":"同じ硬貨が4枚ある。どの1枚も、ほかの3枚すべてとふれ合うように置いてくれ。硬貨を曲げたり、穴をあけたりはなしだ。","answer":"3枚を三角に寄せ、その真ん中に1枚のせる","explanation":"平らにならべると、全部がふれ合えるのは3枚まで。そこで、くっつけた3枚の真ん中の上に4枚目をのせる。これなら、どの1枚もほかの3枚にふれる。","coach_comment":"行きづまったら、顔を上げてみろ!","tags":["なぞなぞ","朝の一問","視覚パズル"],"summary":"同じ硬貨4枚を、どの1枚もほかの3枚すべてとふれ合うように置く発想転換パズル。答えは、3枚を三角に寄せて、その真ん中の上に1枚のせる。","illustration_scene":"朝日が差しこむ明るい木の机を、ななめ上から見た絵。同じ大きさの丸い銀色の硬貨が4枚、横一列に、あいだを大きくあけて平らに置いてある。硬貨は表面がつるりとした無地。窓からの光で、硬貨のふちがきらりと光る。硬貨の上に大きな「?」。机の上は硬貨4枚だけ。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 硬貨を全部ふれ合わせる発想転換パズル(平面から立体へ。作者不詳の定番)。流布例: https://bookofproofs.github.io/branches/fun/dudeney/unclassified-problems/the-five-pennies.html https://www.thejournal.ie/article.php?id=5899148 (2026-12-22 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A131
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'はしごに似ているのに、だれも登らない。みんな上から下りるだけで、着くまで、行き先は分からない。なんだ?',
        'あみだくじ',
        '{"hook":"はしご車は、10階にも届くらしいぞ!","hint":"足ではなく、指で下りてみろ!","question":"はしごに似ているのに、だれも登らない。みんな上から下りるだけで、着くまで、行き先は分からない。なんだ?","answer":"あみだくじ","explanation":"上から線を選び、横の線に出会うたびに隣へ移って、下へ進む。形ははしごでも、登る人はいない。どこに着くかは、たどってみてのお楽しみだ。","coach_comment":"先が見えなくても、まず一歩ふみ出せ!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"はしごに似ているのにだれも登らず、みんな上から下りるだけで、着くまで行き先が分からないものを問うなぞなぞ。答えはあみだくじ。","illustration_scene":"朝日が差す緑の野原。白い雲の上から地面まで、まっすぐのびた長い木のはしごが1本。はしごの上の端は雲の中にかくれて見えない。はしごの下の草の上に大きな「?」。青い空に朝日と、ふわふわの白い雲。まわりは草と小さな花だけ。人物・動物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(平行な線の間に横の線を入れてはしご状にし、上から下へたどること): https://ja.wikipedia.org/wiki/あみだくじ (2026-12-22 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
