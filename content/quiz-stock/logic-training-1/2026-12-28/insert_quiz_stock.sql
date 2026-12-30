-- 2026-12-28 問題ストック補充投入(見回りの清書分 3 問。動画 OK まで video_s3_key IS NULL で出題されない)
-- 生成元: content/quiz-stock/logic-training-1/2026-12-28/stock_items.py(単一ソース)。適用先: ローカル MySQL / Aurora(acps)
-- set_id は set_code から解決するため両環境共通で実行できる。
-- content_key はスロット内の既存最大連番 + 1 を適用時に解決する(V007。両環境で同一値になる)。

-- A133
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '1階に4人、2階に1人。同じつくりの細い家が、ずらりとならんでいる。2階の1人は、1階の5人ぶんの働きをする。なんだ?',
        'そろばん',
        '{"hook":"2階建てなのに、階段がないんだ!","hint":"住人を動かすのは、キミの指だぞ!","question":"1階に4人、2階に1人。同じつくりの細い家が、ずらりとならんでいる。2階の1人は、1階の5人ぶんの働きをする。なんだ?","answer":"そろばん","explanation":"1階の4人は「1」の玉、2階の1人は「5」の玉。家の1軒1軒が、数のけたなのだ。住人を指で上下に動かすだけで、大きな数も計算できる。","coach_comment":"キミの頭も、毎日はじいて鍛えろ!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"1階に4人、2階に1人が住む細い家がずらりとならび、2階の1人は5人ぶんの働きをするものを当てる見立てのなぞなぞ。答えはそろばん。","illustration_scene":"朝の通りを正面から見た絵。まったく同じ形の、細長い2階建ての家が、すきまなく横一列にずらりとならぶ。かべはクリーム色、屋根は青緑。どの家も、1階に大きな窓が1つ、2階に小さな窓が1つ。手前は広い石だたみの道。空は明るく、右上に朝日。家の列の上の空に大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(日本で一般的なそろばんは、五の玉が1つ・一の玉が4つで、五の玉が5を表すこと): https://ja.wikipedia.org/wiki/そろばん (2026-12-23 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- A134
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('morning-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'morning-%') t),
        'L1', 'light',
        '頭どうしはきらい合い、頭としっぽは好き合う。まん中で切ると、切り口に新しい頭としっぽが生える。生き物ではないぞ。なんだ?',
        '磁石(N極とS極)',
        '{"hook":"きらいな相手ほど、気になるものだ!","hint":"台所にも、1匹はひそんでいるぞ!","question":"頭どうしはきらい合い、頭としっぽは好き合う。まん中で切ると、切り口に新しい頭としっぽが生える。生き物ではないぞ。なんだ?","answer":"磁石(N極とS極)","explanation":"頭がN極、しっぽがS極。同じ極どうしは反発し、ちがう極どうしは引き合う。半分に切っても片方だけにはならず、切り口に新しい極ができるのだ。","coach_comment":"反発する相手からも、力はもらえるぞ!","tags":["なぞなぞ","朝の一問","見立て"],"summary":"頭どうしは反発し、頭としっぽは引き合い、まん中で切ると切り口に新しい頭としっぽができるものを当てる見立てのなぞなぞ。答えは磁石(N極とS極)。","illustration_scene":"朝の野原。細長い胴体の、まるっこい架空の生き物が2匹。2匹とも全身が同じ黄緑色で、丸い頭と、ぴんと立ったしっぽを持つ。野原の中央で頭と頭を近づけ、おたがいにぷいと顔をそむけて、きげんが悪い。コミカルで楽しい雰囲気。まわりは草と小さな花、遠くに丘と朝日。2匹の間の上の空に大きな「?」。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: 見立てのなぞなぞ(見回りの書き下ろし。なぞなぞとしての流布例は見つけていない)。確かめたのは物のしくみ(磁石を割ると断面が新しい N 極と S 極になり、2 つの極は分けられないこと): https://gendai.media/articles/-/154412 (2026-12-23 に直接開いて確認)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);

-- C129
INSERT INTO quiz_stock_items (set_id, content_key, quiz_type, difficulty, question_text, answer_text, content_fields, source_note, is_active)
VALUES ((SELECT id FROM batch_sets WHERE set_code = 'logic-training-1'),
        (SELECT CONCAT('night-', LPAD(COALESCE(MAX(CAST(SUBSTRING_INDEX(t.content_key, '-', -1) AS UNSIGNED)), 0) + 1, 3, '0')) FROM (SELECT q.content_key FROM quiz_stock_items q JOIN batch_sets b ON b.id = q.set_id WHERE b.set_code = 'logic-training-1' AND q.content_key LIKE 'night-%') t),
        'L1', 'deep',
        '札が3枚。両面とも赤、両面とも白、赤と白が片面ずつ。見ないで1枚選んで机に置くと、赤い面が見えた。裏が赤の確率と白の確率は、どっちが高い? それとも同じ?',
        '赤の方が高い(確率は3分の2)',
        '{"hook":"直感を、うたがう準備はいいか!","hint":"その赤は、どの赤なのか考えてみろ!","question":"札が3枚。両面とも赤、両面とも白、赤と白が片面ずつ。見ないで1枚選んで机に置くと、赤い面が見えた。裏が赤の確率と白の確率は、どっちが高い? それとも同じ?","answer":"赤の方が高い(確率は3分の2)","explanation":"出した札が赤の時点で、その札が両面赤の見こみは、赤白の2倍ある。なぜなら両面赤は裏でも表でも必ず赤が見えるが、赤白は2回に1回しか赤が見えないからだ。だから、札は両面赤の可能性の方が高く、裏も赤の可能性が高い。","coach_comment":"半々に見えたら、もう一度数えろ!","tags":["ひっかけ","夜の一問","確率"],"summary":"両面赤・両面白・赤白の3枚の札から1枚を置いて赤い面が見えたとき、裏が赤の確率と白の確率のどちらが高いかを問う直感のひっかけ。答えは赤の方が高い(3分の2)。","illustration_scene":"夜の部屋。深い緑の布をしいた丸いテーブルを、ななめ上から見た絵。つり下げランプのあかりの下、テーブルの左寄りに、全面が赤一色の無地の小さな札が1枚だけ置いてある。右に、口をひもでしぼった、ふっくらと大きな紺色の布の袋。袋は札よりずっと大きく、札の横はばは袋の3分の1ほど。上の空間に大きな「?」。奥の窓の外は夜空。人物は描かない。「?」以外の文字・数字は描かない。"}',
        '類型: ひっかけ・直感(確かさの定番)。流布例: https://en.wikipedia.org/wiki/Bertrand%27s_box_paradox (2026-12-22 に直接開いて確認。両面赤・両面白・赤白の 3 枚で、赤が見えたとき裏も赤なのは 3 分の 2)。文面はオリジナルに書き下ろし(表現は書き直し済み)。', 1);
