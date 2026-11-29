-- 2026-11-29 問題ストック補充投入(見回りの清書分 2 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-11-29/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A105
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '漢字の「木」に、1画だけ書き足してできる漢字はいくつ思いつく? 4つ見つけたら合格だ。',
        '本・末・未・札 など',
        '{"hook":"小1で習う字が化けるぞ!","hint":"上にも下にも右にも足せ!","question":"漢字の「木」に、1画だけ書き足してできる漢字はいくつ思いつく? 4つ見つけたら合格だ。","answer":"本・末・未・札 など","explanation":"下に横線で「本」、上に長い横線で「末」、短い横線で「未」、右に1画で「札」。のぎへんの形の「禾」も正解だぞ。","coach_comment":"たった一画で別人になれるぞ!","tags":["なぞなぞ","朝の一問","漢字パズル"],"summary":"漢字の「木」に 1 画だけ書き足してできる漢字を 4 つ探す漢字パズル。答えは本・末・未・札など(禾も正解)。","illustration_scene":"朝日が差し込む教室。黒板の中央に白いチョークで大きく、漢字の「木」の1文字だけが書いてある。その右どなりに黄色いチョークで大きな「?」。黒板の前の教卓の上に、白いチョークと黒板消し。窓から朝日、窓辺に鉢植えの花。人物と、「木」「?」以外の文字・数字は描かない。"}',
        '類型: 漢字の画足しの定番(木に一画。作者不詳)。流布例: https://jinshirakuma.hatenablog.com/entry/2025/12/07/001049 (2026-10-25 に直接開いて確認)。要注意: 確認できたのは1ドメインのみ。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A106
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '勝った人は、にこりともしない。負けた人のほうが、げらげら笑っている。くやし泣きする人はひとりもいない。なんの勝負だ?',
        'にらめっこ(笑ったほうが負け)',
        '{"hook":"負けたほうが大笑いだぞ!","hint":"笑うと困る遊びを探せ!","question":"勝った人は、にこりともしない。負けた人のほうが、げらげら笑っている。くやし泣きする人はひとりもいない。なんの勝負だ?","answer":"にらめっこ(笑ったほうが負け)","explanation":"にらめっこは、先に笑ったほうが負けだ。だから負けた人はげらげら笑い、勝った人は最後まで笑わない。笑ってはいけない遊びなら、どれも正解だぞ。","coach_comment":"朝から笑えたら、今日は君の勝ちだ!","tags":["なぞなぞ","朝の一問","発想転換"],"summary":"勝った人はにこりともせず、負けた人がげらげら笑っている勝負を問う逆説なぞ。答えはにらめっこ(笑ったほうが負け。笑ってはいけない遊びは正解)。","illustration_scene":"朝日が差す公園の広場。木でできた2段の表彰台があり、高い段に、腕を組んだ人が後ろ姿でじっと立つ。低い段では、もう1人が後ろ姿でおなかをかかえ、体を大きくそらせている。その肩のまわりに、ゆれを示す小さな弧の線が3本。まわりに木と花だん。表彰台の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 負けた側が笑い、勝った側が笑わない勝負を問う逆説なぞ(作者不詳)。流布例: https://www.nazo2.net/tyuukyuu/132.html ・ https://hukumusume.com/nazonazo/new/2013/10/23_a.html(2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A107
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '若いうちは体じゅう深いしわだらけ。毎日走りまわって年をとるほど、しわが消えてつるつるになっていく。なんだ?',
        'タイヤ(みぞがすり減る。くつ底も正解)',
        '{"hook":"年をとるほどつるつるだ!","hint":"毎日走るのは人とはかぎらん!","question":"若いうちは体じゅう深いしわだらけ。毎日走りまわって年をとるほど、しわが消えてつるつるになっていく。なんだ?","answer":"タイヤ(みぞがすり減る。くつ底も正解)","explanation":"新しいタイヤには深いみぞがある。走れば走るほどすり減って、つるつるになる。みぞをしわに見立てた問題だ。くつ底も同じだから正解だぞ。","coach_comment":"つるつるになる前に交換だぞ!","tags":["なぞなぞ","朝の一問","発想転換"],"summary":"若いうちは深いしわだらけで、走りまわって年をとるほどしわが消えてつるつるになるものを問う逆説なぞ。答えはタイヤ(みぞがすり減る。くつ底も正解)。","illustration_scene":"朝日が差す公園の並木道。白いひげの長いおじいさんが、赤いはちまきと運動着のすがたで、後ろ姿のまま元気よくかけ足をしている。足もとに小さな土けむり。道の両がわに並木とベンチ、花だん。道の先に朝日。道の上には、おじいさんのほかに何もない。おじいさんの頭上に大きな「?」。顔は描かない。「?」以外の文字は描かない。"}',
        '類型: 年をとるほどしわ(みぞ)が減ってつるつるになる物を当てる逆説なぞ(作者不詳)。流布例: https://nazoq.com/hard/Q001317.html ・ https://nihon5-bunka.net/riddle-tsurutsuru/(2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A108
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '去年はぴったりだったのに、たんすにしまっておいただけで小さくなった。洗ってもいないし、縮んでもいない。なんだ?',
        '子どもの服(着る子が大きくなった)',
        '{"hook":"何もしてないのに縮んだ!","hint":"1年で変わったものを探せ!","question":"去年はぴったりだったのに、たんすにしまっておいただけで小さくなった。洗ってもいないし、縮んでもいない。なんだ?","answer":"子どもの服(着る子が大きくなった)","explanation":"服は少しも変わっていない。変わったのは、着る子どものほうだ。1年で体が大きくなったから、去年の服が小さく感じる。くつや帽子でも正解だぞ。","coach_comment":"君も去年より大きくなっているぞ!","tags":["なぞなぞ","朝の一問","発想転換"],"summary":"去年はぴったりだったのに、たんすにしまっておいただけで小さくなったものを問う逆説なぞ。答えは子どもの服(着る子が大きくなった。くつ・帽子も正解)。","illustration_scene":"朝日が差し込む部屋。大きな木のたんすがあり、いちばん下の引き出しが少しだけ開いている。引き出しの中は影になっていて見えない。たんすの前に、エプロン姿の大人が1人、後ろ姿で立ち、首をかしげて腕を組んでいる。たんすの上に目ざまし時計と鉢植え。窓から朝日。たんすの上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 大きくなるほど小さくなるもの(持ち主が成長して小さくなる)の逆説なぞ(作者不詳)。流布例: https://nazoq.com/easy/Q001771.html ・ https://kabu-elife.sakura.ne.jp/inc/nazonazo/cat3/038.html (2026-11-29 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
