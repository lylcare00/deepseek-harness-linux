#!/usr/bin/env bash
# Reproducible Ubuntu/Debian (.deb) build script for DeepSeek Harness Desktop.
# Usage: bash scripts/build-ubuntu-deb.sh
# Optional env overrides:
#   DSH_TAG=dsh-v0.3.0-rc.2  NODE_VERSION=24.22.3  PNPM_VERSION=11.28.5
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_FILE="$REPO_ROOT/patches/0001-ubuntu-linux-tray-close-and-deb.patch"

DSH_TAG="${DSH_TAG:-dsh-v0.3.0-rc.2}"
NODE_VERSION="${NODE_VERSION:-24.22.3}"
PNPM_VERSION="${PNPM_VERSION:-11.28.5}"
WORK_DIR="${WORK_DIR:-$REPO_ROOT/work}"
OUT_DIR="${OUT_DIR:-$REPO_ROOT/dist}"

for cmd in git curl tar convert; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Missing required command: $cmd (on Ubuntu: sudo apt install -y git curl imagemagick build-essential python3)" >&2
    exit 1
  }
done

mkdir -p "$WORK_DIR/tools" "$OUT_DIR"

# 1. Prepare isolated Node.js toolchain (upstream requires Node ^24.22.3 || >=26.13.1)
NODE_DIR="$WORK_DIR/tools/node-v${NODE_VERSION}-linux-x64"
if [ ! -x "$NODE_DIR/bin/node" ]; then
  echo "==> Downloading Node.js v${NODE_VERSION} (linux-x64)"
  NODE_TAR="$WORK_DIR/tools/node-v${NODE_VERSION}-linux-x64.tar.xz"
  curl -fL --retry 3 -o "$NODE_TAR" "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz"
  tar -xJf "$NODE_TAR" -C "$WORK_DIR/tools"
  rm -f "$NODE_TAR"
fi
export PATH="$NODE_DIR/bin:$PATH"

# Enable exact pnpm version via corepack
corepack enable --install-directory "$NODE_DIR/bin"
corepack prepare "pnpm@${PNPM_VERSION}" --activate
echo "==> Toolchain: node $(node -v), pnpm $(pnpm -v)"

# 2. Clone official DeepSeek Harness source at tag
SRC_DIR="$WORK_DIR/deepseek-harness"
if [ ! -d "$SRC_DIR/.git" ]; then
  echo "==> Cloning deepseek-ai/deepseek-harness (${DSH_TAG})"
  git clone --depth 1 --branch "$DSH_TAG" https://github.com/deepseek-ai/deepseek-harness.git "$SRC_DIR"
else
  echo "==> Reusing existing checkout in $SRC_DIR (resetting tracked files)"
  git -C "$SRC_DIR" checkout -- .
fi

# 3. Generate multi-size hicolor icons (16..1024px) for GNOME/Ubuntu
ICON_SRC="$SRC_DIR/apps/desktop/resources/icon-windows.png"
ICON_DIR="$SRC_DIR/apps/desktop/resources/icons-linux"
rm -rf "$ICON_DIR"
mkdir -p "$ICON_DIR"
for s in 16 24 32 48 64 128 256 512 1024; do
  convert "$ICON_SRC" -resize "${s}x${s}" "$ICON_DIR/${s}x${s}.png"
done

# 4. Apply Ubuntu Linux tray, close-to-quit, and .deb packaging patch
echo "==> Applying patch: $PATCH_FILE"
git -C "$SRC_DIR" apply "$PATCH_FILE"

# 5. Install dependencies and build Linux x64 .deb
echo "==> Installing dependencies (pnpm install --frozen-lockfile)"
(cd "$SRC_DIR" && pnpm install --frozen-lockfile)

echo "==> Building and packaging Linux x64 .deb"
(
  cd "$SRC_DIR"
  export DSH_DESKTOP_APP_ID=com.deepseek.harness
  pnpm run package:desktop:linux:x64:local
)

# 6. Collect artifact and generate SHA256SUMS.txt
BUILT_DEB="$(find "$SRC_DIR/apps/desktop/.desktop-build/targets/linux-x64/unsigned-artifacts" -maxdepth 1 -name '*.deb' | head -n1)"
[ -n "$BUILT_DEB" ] || { echo "Failed to locate built .deb artifact" >&2; exit 1; }

VER="${DSH_TAG#dsh-v}"
FINAL_NAME="deepseek-harness_${VER}_amd64.deb"
cp -f "$BUILT_DEB" "$OUT_DIR/$FINAL_NAME"
(cd "$OUT_DIR" && sha256sum "$FINAL_NAME" > SHA256SUMS.txt)

echo "==> Done!"
ls -lh "$OUT_DIR/$FINAL_NAME"
cat "$OUT_DIR/SHA256SUMS.txt"
