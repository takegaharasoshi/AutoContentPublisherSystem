-- 2026-12-01: C111 の作り直し(ボードの動画レビューのコメント「ヒントは 何をしたら生徒は辞めたくなる? に変えて」)。ヒントだけを直す。未配置(video_s3_key IS NULL)の行だけを直す。両環境へ適用する
UPDATE quiz_stock_items SET content_fields = JSON_SET(content_fields, '$.hint', '何をしたら生徒は辞めたくなる?') WHERE set_id = (SELECT id FROM batch_sets WHERE set_code = 'logic-training-1') AND content_key = 'night-105' AND video_s3_key IS NULL AND last_used_at IS NULL;
