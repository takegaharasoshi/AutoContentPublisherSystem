-- 2026-12-20 問題ストック補充投入(見回りの清書分 5 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-20/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A127
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '2本に分かれた道を、小さな乗り物が通りぬける。通ったあとは、ぴったり1本の道になる。引き返すと、また2本に分かれる。なんだ?',
        'ファスナー(チャック・ジッパー)',
        '{"hook":"百年以上前の発明らしいぞ!","hint":"道も乗り物も、手のひらサイズだ!","question":"2本に分かれた道を、小さな乗り物が通りぬける。通ったあとは、ぴったり1本の道になる。引き返すと、また2本に分かれる。なんだ?","answer":"ファスナー(チャック・ジッパー)","explanation":"2列にならんだ歯の間を、スライダーという金具が通ると、歯がかみ合って1本になる。もどせばまた2列に開く。道は歯の列、乗り物は金具というわけだ。","coach_comment":"今日も気持ちをピシッと閉めていけ!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"2本に分かれた道を小さな乗り物が通ると1本の道になり、引き返すとまた2本に分かれる物を問うなぞなぞ。答えはファスナー。","illustration_scene":"朝日が差す広い野原。手前で左右に分かれた2本の土の道が、Yの字のように奥で合わさり、その先は1本の道になって地平線の朝日へのびる。道のまわりは草と小さな花だけ。空に朝焼けの雲と、大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 形の見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(左右一組の務歯の間でスライダーを動かすとかみ合い、逆に動かすと開くこと): https://ja.wikipedia.org/wiki/線ファスナー (2026-12-16 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A128
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'お金を払ったのに、何ももらえない。それどころか、持っていたものを減らされる。それでもお礼を言って帰り、ひと月たつとまた行く。どこだ?',
        '床屋(美容院でも正解)',
        '{"hook":"コンビニより多いらしいぞ!","hint":"帰り道は、少し軽くなっているぞ!","question":"お金を払ったのに、何ももらえない。それどころか、持っていたものを減らされる。それでもお礼を言って帰り、ひと月たつとまた行く。どこだ?","answer":"床屋(美容院でも正解)","explanation":"床屋や美容院では、お金を払って髪を切ってもらう。物はもらえず、髪は減るのに、さっぱりしてお礼を言う。のびたころに、また行くというわけだ。","coach_comment":"今日もさっぱりした顔で行け!","tags":["なぞなぞ","朝の一問","あべこべ"],"summary":"お金を払ったのに何ももらえず、持っていたものを減らされ、それでもお礼を言ってひと月後にまた行く場所を問うなぞなぞ。答えは床屋(美容院)。","illustration_scene":"朝日が差す商店街。店がならぶ通りに、つばの広い帽子をかぶった人の後ろ姿が1人、手に財布を持って立っている。財布からコインが3枚こぼれて宙に浮いている。店先には植木ばちと、無地の日よけ。人の頭の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: あべこべを言うなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは店の定義(散髪・刈込・顔そりなどで容姿を整える店であること): https://ja.wikipedia.org/wiki/理容所 (2026-12-16 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C122
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '秘密の店の門番が「12」と言うと、客は「4」と答えて通った。次の客は「6」に「2」で通った。まねをした男は「3」に「1」と答えて追い返された。正しい答えは?',
        '2(「さん」はひらがなで2文字)',
        '{"hook":"合言葉は大昔の戦でも使われたらしいぞ!","hint":"数字を、声に出してみるんだ!","question":"秘密の店の門番が「12」と言うと、客は「4」と答えて通った。次の客は「6」に「2」で通った。まねをした男は「3」に「1」と答えて追い返された。正しい答えは?","answer":"2(「さん」はひらがなで2文字)","explanation":"決まりは割り算ではなく、数字を読んだときのひらがなの文字数。「じゅうに」は4文字、「ろく」は2文字。だから「さん」は2文字で、答えは2だ。","coach_comment":"思いこみを捨てれば、扉は開く!","tags":["ひっかけ","夜の一問","合言葉"],"summary":"門番の言う数に客が数で答える合言葉(12に4・6に2で通り、3に1は追い返される)の決まりを見抜き、3への正しい答えを問うひっかけ。答えは2(読みの文字数)。","illustration_scene":"夜の石だたみの路地。古い木の扉が1つあり、扉の小さなのぞき窓からあたたかい光がもれている。扉の前に、コートを着た男の後ろ姿が1人。扉の上に小さなランプ、空に星と三日月。男の頭の上に大きな「?」。顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: ひっかけの定番(英語圏の「ナイトクラブの合言葉」。門番の言う数に、その数のつづりの文字数で答える)を、日本語の読みのひらがなの文字数に移しかえた(数字の組み合わせは書き下ろし)。流布例: https://neatorama.com/2013/03/31/Brainteaser-Nightclub-Password (2026-12-16 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
