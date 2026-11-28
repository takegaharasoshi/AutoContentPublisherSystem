-- 2026-11-w3 問題ストック補充投入(朝の先行 2 問 A98・A99。レビュー承認後に実行)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-w3/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A98
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'ある決まりで数が並んでいる。?に入る数はいくつだ?',
        '2000(日本のお金の額面。二千円札)',
        '{"hook":"算数が得意でも解けないぞ!","hint":"計算をやめて身の回りを見ろ!","question":"ある決まりで数が並んでいる。?に入る数はいくつだ?","answer":"2000(日本のお金の額面。二千円札)","explanation":"1円玉から1万円札まで、いま使える日本の硬貨とお札を金額の小さい順に並べた列だ。1000と5000の間には、二千円札がある。","coach_comment":"見かけたらラッキーだぞ!","tags":["なぞなぞ","朝の一問","法則発見"],"summary":"1・5・10・50・100・500・1000・?・5000・10000 の ? を問う法則発見。答えは 2000(日本の硬貨とお札の額面を小さい順に並べた列で、忘れがちな二千円札が入る)。","illustration_scene":"朝日が差し込む教室。黒板に白いチョークで大きく、上の行に「1・5・10・50・100」、下の行に「500・1000・?・5000・10000」とだけ書いてある。「?」は黄色いチョークでひとまわり大きい。教卓の上に木のそろばんと鉛筆が2本。窓から朝日。人物と、この2行以外の文字・数字は描かない。"}',
        '類型: 数列に見えて日本の硬貨とお札の額面(作者不詳のなぞなぞ)。流布例: https://www.nazo2.net/jyoukyuu/039.html ・ https://nazoq.com/normal/Q000339.html (2026-11-19 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A99
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'わがままな王が、魔法で動物にされた。頭に角が2本、おしりにしっぽが1本生えたという。何になった?',
        '羊(「王」に角2本としっぽで「羊」)',
        '{"hook":"王様、わがままがすぎたな!","hint":"絵ではなく、文字で考えろ!","question":"わがままな王が、魔法で動物にされた。頭に角が2本、おしりにしっぽが1本生えたという。何になった?","answer":"羊(「王」に角2本としっぽで「羊」)","explanation":"「王」の字の頭に、角のように点を2つ書き足し、たての線を下へしっぽのようにのばすと「羊」の字になる。漢字で解く問題だった。","coach_comment":"メエ答だったな!","tags":["なぞなぞ","朝の一問","漢字パズル"],"summary":"王が魔法で角2本としっぽ1本を生やされ何の動物になったかを問う漢字なぞ。答えは羊(「王」の字の上に点を2つ足し、縦棒を下へ伸ばすと「羊」)。","illustration_scene":"朝日が差し込む城の大広間。赤いじゅうたんの先の玉座の前に、金の王冠と赤いマントの王が後ろ姿で立つ。右どなりに、とんがり帽子と紺のローブの魔法使いが後ろ姿で立ち、片手に持った杖の先から星の形の光が王へ飛んでいる。王の頭上に大きな「?」。高い窓から朝日。顔は描かない。「?」以外の文字は描かない。"}',
        '類型: 「王」の字に点 2 つと縦棒の延長を足すと「羊」になる漢字なぞ(作者不詳)。流布例: https://www.nazo2.net/nanmon/107.html ・ https://hukumusume.com/nazonazo/kanji2.html (2026-11-19 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
