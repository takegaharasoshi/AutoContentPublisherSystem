#!/usr/bin/env bash
# ボードに載せるプレビュー動画を作る（R-2-1）。
# 元の動画（約 20〜30MB）は添付の上限 20 MiB を超えるため、720 幅・CRF 28 に縮める（約 2MB）。
# 配置（publish.py）は元の動画で行う。プレビューは board/work/preview/（git 管理外）に置く。
#
#   board/make_preview.sh <content_key> [<content_key> ...]
#
# ffmpeg は WSL に無いため image-batch:ffmpeg-check の Docker イメージを使う
# （無ければリポジトリルートで docker build -f services/image-batch/Dockerfile -t image-batch:ffmpeg-check .）。
set -euo pipefail

BOARD_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$BOARD_DIR/../../../.." && pwd)"
VIDEOS="$REPO_ROOT/content/video-build/umigame-soup-1/work/videos"
OUT="$BOARD_DIR/work/preview"
IMAGE="${FFMPEG_IMAGE:-image-batch:ffmpeg-check}"

if [ "$#" -eq 0 ]; then
  echo "使い方: $0 <content_key> [<content_key> ...]" >&2
  exit 2
fi
mkdir -p "$OUT"
for key in "$@"; do
  if [ ! -f "$VIDEOS/$key.mp4" ]; then
    echo "動画がありません: $VIDEOS/$key.mp4" >&2
    exit 1
  fi
  docker run --rm -v "$VIDEOS:/in:ro" -v "$OUT:/out" --entrypoint ffmpeg --user "$(id -u)" "$IMAGE" \
    -y -loglevel error -i "/in/$key.mp4" -vf scale=720:-2 \
    -c:v libx264 -preset veryfast -crf 28 -c:a aac -b:a 96k -movflags +faststart "/out/$key.mp4"
  echo "プレビュー: $OUT/$key.mp4 ($(du -k "$OUT/$key.mp4" | cut -f1) KB)"
done
