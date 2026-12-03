-- 2026-12-03: A110(morning-106)・A111(morning-107)の取り下げ(ボードの動画レビューのコメント「取り下げで」)。未配置・未使用の行だけを is_active=0 にする。両環境へ適用する
UPDATE quiz_stock_items SET is_active = 0 WHERE set_id = (SELECT id FROM batch_sets WHERE set_code = 'logic-training-1') AND content_key IN ('morning-106', 'morning-107') AND video_s3_key IS NULL AND last_used_at IS NULL;
