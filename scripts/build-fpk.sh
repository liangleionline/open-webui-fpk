#!/usr/bin/env bash
# 打飞牛 FPK 安装包
#   前置：bash scripts/prepare-runtime.sh   （生成 build/runtime）
#   用法：bash scripts/build-fpk.sh
#   产物：dist/openwebui-<version>.fpk
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(sed -n 's/^version=//p' "$ROOT/fpk/manifest" | head -1)"
RT="$ROOT/build/runtime"
STAGE="$ROOT/build/stage"
FNPACK="${FNPACK:-fnpack}"

[ -d "$RT/pylibs" ] || { echo "缺少 $RT/pylibs，先跑 scripts/prepare-runtime.sh" >&2; exit 1; }

echo "==> Open WebUI ${VERSION}"
rm -rf "$STAGE"
mkdir -p "$STAGE/app"

# 1. 元数据、生命周期脚本、桌面入口
cp "$ROOT/fpk/manifest" "$STAGE/manifest"
cp "$ROOT/fpk/ICON.PNG" "$STAGE/ICON.PNG"
cp "$ROOT/fpk/ICON_256.PNG" "$STAGE/ICON_256.PNG"
cp -a "$ROOT/fpk/cmd" "$STAGE/cmd"
cp -a "$ROOT/fpk/config" "$STAGE/config"
cp -a "$ROOT/fpk/app/ui" "$STAGE/app/ui"
chmod +x "$STAGE/cmd/"*

# 2. 运行载荷
cp "$ROOT/src/runner.py" "$STAGE/app/runner.py"
cp -a "$RT/python" "$STAGE/app/python"
cp -a "$RT/pylibs" "$STAGE/app/pylibs"
# 模型缓存里是 HF 的软链接结构，打成实体文件，避免安装时被解包器丢掉链接
if [ -d "$RT/models" ]; then cp -aL "$RT/models" "$STAGE/app/models"; fi

# 3. 上游许可证与来源说明（Open WebUI 是 BSD-3 + 品牌条款，必须随包分发）
cp "$ROOT/LICENSE.upstream" "$STAGE/app/LICENSE.upstream" 2>/dev/null || true
cp "$ROOT/THIRD_PARTY.md" "$STAGE/app/THIRD_PARTY.md" 2>/dev/null || true

du -sh "$STAGE"

# 4. 打包
cd "$ROOT/build"
if command -v "$FNPACK" >/dev/null 2>&1; then
  "$FNPACK" build -d "$STAGE"
else
  echo "未找到 fnpack，只能生成目录：$STAGE" >&2
  exit 1
fi
mkdir -p "$ROOT/dist"
mv -f "$ROOT/build/openwebui.fpk" "$ROOT/dist/openwebui-${VERSION}.fpk"
echo "==> 完成：$ROOT/dist/openwebui-${VERSION}.fpk"
ls -lh "$ROOT/dist/openwebui-${VERSION}.fpk"