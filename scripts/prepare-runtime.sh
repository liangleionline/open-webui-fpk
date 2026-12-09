#!/usr/bin/env bash
# 准备运行载荷：可移植 Python + open-webui 依赖 + 向量化模型
#   bash scripts/prepare-runtime.sh [open-webui版本]
# 产物：build/runtime/{python,pylibs,models}
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${1:-0.14.0}"
PYVER="3.12"
RT="$ROOT/build/runtime"

echo "==> 准备运行载荷 open-webui ${VERSION}"
rm -rf "$RT"
mkdir -p "$RT"

# 1. 可移植 Python（python-build-standalone，uv 直接能拉）
uv python install "$PYVER" >/dev/null
PYSRC="$(uv python find "$PYVER")"
PYSRC="$(dirname "$(dirname "$PYSRC")")"
echo "==> Python 来源: $PYSRC"
cp -a "$PYSRC" "$RT/python"
rm -rf "$RT/python"/{share,include} "$RT/python"/lib/python3.12/test
find "$RT/python" -name "__pycache__" -type d -prune -exec rm -rf {} + 2>/dev/null || true

# 2. open-webui 及其依赖（torch 走 CPU 版，避免把 CUDA 包进来）
echo "==> 安装依赖（约 1.5-2GB，首次较慢）"
uv pip install \
  --target "$RT/pylibs" \
  --python-version "$PYVER" \
  --no-cache \
  --index-strategy unsafe-best-match \
  --extra-index-url https://download.pytorch.org/whl/cpu \
  "open-webui==${VERSION}"

# 只清缓存，保留 *.dist-info（很多库靠 importlib.metadata 查版本）
rm -rf "$RT/pylibs"/{bin,__pycache__} 2>/dev/null || true
find "$RT/pylibs" -name "__pycache__" -type d -prune -exec rm -rf {} + 2>/dev/null || true

# 3. 预置 RAG 默认向量化模型，保证离线可用
echo "==> 预置 all-MiniLM-L6-v2"
mkdir -p "$RT/models"
SENTENCE_TRANSFORMERS_HOME="$RT/models" HF_HOME="$RT/models" \
"$RT/python/bin/python3" - "$RT/models" <<'PY'
import sys
from sentence_transformers import SentenceTransformer
SentenceTransformer("all-MiniLM-L6-v2", cache_folder=sys.argv[1])
print("model ready")
PY

du -sh "$RT"/* | sed 's/^/    /'
echo "==> 完成：$RT"