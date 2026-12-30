-- 2026-12-29 問題ストック補充投入(見回りの清書分 3 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-29/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A135
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '頭が鈍くなったら行くところがある。出てくると頭は鋭くなるが、なぜか来るたびに少しだけ背が低くなっている。どこに行っている?',
        '鉛筆けずり(行くのは鉛筆)',
        '{"hook":"行きつけの場所、キミにもあるか!","hint":"小学校のころ、お世話になったはずだ!","question":"頭が鈍くなったら行くところがある。出てくると頭は鋭くなるが、なぜか来るたびに少しだけ背が低くなっている。どこに行っている?","answer":"鉛筆けずり(行くのは鉛筆)","explanation":"頭は鉛筆の芯。丸くなった芯も、けずればまた鋭くなる。ただし、そのたびに木も芯もけずれて、背たけは少しずつちぢんでいくのだ。","coach_comment":"頭がにぶったら、キミもみがきに来い!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"頭が鈍くなると行き、出てくると頭は鋭いが、来るたびに背が低くなる場所を当てる見立てのなぞなぞ。答えは鉛筆けずり(行くのは鉛筆)。","illustration_scene":"朝の町の通り。小さな店の入口に、丸い帽子と長いコートの人が3人、後ろ姿で一列にならぶ。左の人がいちばん背が高く、右へ行くほど低くなり、背たけは階段のよう。店は水色の無地のかべに木のドアが1つ。道ばたに花の鉢。空は明るく、左上に朝日。3人の上の空に大きな「?」。人物の顔は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(穴に鉛筆をさしこみ、回して削る道具であること。使うほど鉛筆が短くなること): https://ja.wikipedia.org/wiki/鉛筆削り (2026-12-28 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A136
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '体に穴があけばあくほど、持ち主はよろこぶ。だが、どこに穴をあけるかは、持ち主には決められない。全部あくまで続ける人は、まずいない。なんだ?',
        'ビンゴカード',
        '{"hook":"体を張って、よろこばせる物がいるぞ!","hint":"パーティーの景品を思い出してみろ!","question":"体に穴があけばあくほど、持ち主はよろこぶ。だが、どこに穴をあけるかは、持ち主には決められない。全部あくまで続ける人は、まずいない。なんだ?","answer":"ビンゴカード","explanation":"読み上げられた数字のますに、穴をあけていく。どこがあくかは運しだいだ。たて・横・ななめのどれか1列がそろえばあがりなので、全部あく前に終わる。","coach_comment":"運は、席についた人にだけ回ってくる!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"体に穴があくほど持ち主がよろこび、穴の場所は持ち主には決められず、全部あくまで続ける人はまずいない物を当てる見立てのなぞなぞ。答えはビンゴカード。","illustration_scene":"朝日のさしこむ明るい部屋。両手を高くあげて大喜びする人の後ろ姿が、中央に大きく1人。足もとは木の床、うしろのかべはクリーム色の無地で、大きな窓から朝日と青空が見える。窓ぎわに観葉植物の鉢。人の右上に大きな「?」。人物の顔は描かない。両手は開いていて、何も持っていない。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(中央のますがはじめから有効なこと・穴あけ型のカードがあること・1 列そろうとあがりになること): https://ja.wikipedia.org/wiki/ビンゴ (2026-12-28 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A137
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        'その腕は力が弱く、掴んだものをすぐに落とす。それなのにみんながお金を払って、何度もこの腕を使っている。これは何だ?',
        'クレーンゲーム(UFOキャッチャー)',
        '{"hook":"強いやつが、人気とはかぎらないぞ!","hint":"「あと少し!」で財布が軽くなるぞ!","question":"その腕は力が弱く、掴んだものをすぐに落とす。それなのにみんながお金を払って、何度もこの腕を使っている。これは何だ?","answer":"クレーンゲーム(UFOキャッチャー)","explanation":"景品をつかむアームには、重い物をしっかり持ち上げる力がない。だから落ちる。でも少しずつ動くので「次こそ取れる」と、またお金を入れてしまうのだ。","coach_comment":"あと一歩でねばる力は、本番で使え!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"力が弱く掴んだものをすぐに落とすのに、みんながお金を払って何度も使う腕を当てる見立てのなぞなぞ。答えはクレーンゲーム(UFOキャッチャー)。","illustration_scene":"朝の駅前の広場。左寄りに、腕の細いひ弱な人が、客の大きなカバンを両手でかかえ、歯をくいしばり、ふらついて今にも落としそう。その人の前から右へ、15人ほどの客が長い行列をつくり、にこにこ笑って順番を待つ。全員の顔を、正面か横向きで描く。表情ゆたかでコミカルな雰囲気。空に朝日と大きな「?」。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(アームで景品をつかんで落とすゲームで、重い物を持ち上げる力はないこと): https://ja.wikipedia.org/wiki/クレーンゲーム (2026-12-28 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A138
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '2つで1組。どちらにも、はじめから穴が1つあいていて、その穴がないと使えない。なのに穴がもう1つあくと、捨てられる。なんだ?',
        '靴下(手袋も正解)',
        '{"hook":"その穴は、味方か? それとも敵か!","hint":"今朝、もう2つともさわったはずだ!","question":"2つで1組。どちらにも、はじめから穴が1つあいていて、その穴がないと使えない。なのに穴がもう1つあくと、捨てられる。なんだ?","answer":"靴下(手袋も正解)","explanation":"はき口という穴がないと、足を入れられない。ところが、かかとやつま先にもう1つ穴があくと、お役ごめん。手を入れる手袋も、同じ理由で正解だ。","coach_comment":"小さな穴は、早めにつくろっておけ!","tags":["なぞなぞ","朝の一問","あべこべ"],"summary":"2つで1組で、はじめからある1つの穴は必要なのに、もう1つ穴があくと捨てられる物を当てるあべこべのなぞなぞ。答えは靴下(手袋も正解)。","illustration_scene":"朝の野原。地面に、同じ大きさの丸い穴が2つ、横にならんであいている。それぞれの穴から、そっくりな白いうさぎが1匹ずつ顔を出し、たがいを見て首をかしげる。まわりは草と小さな花、遠くになだらかな丘と朝日。2匹の間の上の空に大きな「?」。コミカルで楽しい雰囲気。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: あべこべを言う(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは、足にはく物であること: https://ja.wikipedia.org/wiki/靴下 (2026-12-16 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
