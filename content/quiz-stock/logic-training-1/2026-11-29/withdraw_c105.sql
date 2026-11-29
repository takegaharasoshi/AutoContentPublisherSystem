-- 2026-11-29: C105(night-099・花びんの犯人さがし)を動画レビューで取り下げ(ボードのコメント「取り下げでお願いします」)
-- 未配置(video_s3_key IS NULL)の行だけを対象に is_active=0 にする。ローカル MySQL / Aurora の両方へ適用する
UPDATE quiz_stock_items SET is_active = 0 WHERE set_id = (SELECT id FROM batch_sets WHERE set_code = 'logic-training-1') AND content_key = 'night-099' AND video_s3_key IS NULL AND last_used_at IS NULL;
