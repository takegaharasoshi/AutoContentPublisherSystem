#!/usr/bin/env bash
# 補充ボードの見回り用: Aurora の在庫確認クエリ(読み取りだけ)を Data API で流し、
# bridge.py inventory --data-api-json が読む JSON(records + columnMetadata)を標準出力へ書く。
# 使い方: bash content/quiz-stock/logic-training-1/board/patrol/inventory_query.sh > "$S/inventory_raw.json"
# クラスタ・認証情報の ARN は環境変数 AURORA_CLUSTER_ARN / AURORA_SECRET_ARN があればそれを使い、
# 無ければ content/insights-analysis/run_queries.py と同じ方法で調べる(Secret の値は読まない)。
set -euo pipefail
cluster="${AURORA_CLUSTER_ARN:-$(aws rds describe-db-clusters --query 'DBClusters[0].DBClusterArn' --output text)}"
secret="${AURORA_SECRET_ARN:-$(aws secretsmanager list-secrets --query "SecretList[?contains(Name,'db/credentials')].ARN" --output text | awk '{print $1}')}"
sql="SELECT quiz_type, difficulty,
       SUM(last_used_at IS NULL AND video_s3_key IS NOT NULL) AS unused_built,
       SUM(video_s3_key IS NULL) AS unbuilt,
       SUM(last_used_at IS NOT NULL) AS used,
       SUM(use_count) AS total_uses
FROM quiz_stock_items
WHERE set_id = (SELECT id FROM batch_sets WHERE set_code = 'logic-training-1') AND is_active = 1
GROUP BY quiz_type, difficulty"
for attempt in 1 2 3 4 5 6 7 8; do
  if out=$(aws rds-data execute-statement --resource-arn "$cluster" --secret-arn "$secret" \
        --database acps --sql "$sql" --include-result-metadata --output json 2>"${TMPDIR:-/tmp}/inventory_query.err"); then
    printf '%s\n' "$out"
    exit 0
  fi
  if grep -q "DatabaseResumingException\|Communications link failure" "${TMPDIR:-/tmp}/inventory_query.err"; then
    echo "(Aurora の再開待ち。20 秒後にやり直す: ${attempt}/8)" >&2
    sleep 20
    continue
  fi
  cat "${TMPDIR:-/tmp}/inventory_query.err" >&2
  exit 1
done
echo "Aurora が再開しませんでした" >&2
exit 1
