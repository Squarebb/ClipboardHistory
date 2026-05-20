#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/.build"
APP_NAME="ClipboardHistory"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
OUTPUT_DIR="$PROJECT_DIR/Export"

echo "=== 剪贴板历史 - 构建 ==="
echo ""

# Generate icon if missing
if [ ! -f "$PROJECT_DIR/Icon.icns" ]; then
    echo "[0/3] 生成图标..."
    bash "$PROJECT_DIR/generate-icon.sh" 2>&1 | tail -1
fi

# Clean & Build
cd "$PROJECT_DIR"
echo "[1/3] 编译 Release 版本..."
swift build -c release --arch arm64 2>&1 | grep -v "^$"

# Create app bundle
echo "[2/3] 打包 .app..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BUILD_DIR/release/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/"
cp "$PROJECT_DIR/Info.plist" "$APP_BUNDLE/Contents/"
cp "$PROJECT_DIR/Icon.icns" "$APP_BUNDLE/Contents/Resources/"

# Copy to Export folder
rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"
cp -R "$APP_BUNDLE" "$OUTPUT_DIR/"

echo "[3/3] 完成!"
echo ""
echo "输出位置: $OUTPUT_DIR/$APP_NAME.app"

# Offer to install
if [ "$1" = "--install" ]; then
    echo ""
    echo "正在安装到 /Applications..."
    rm -rf "/Applications/$APP_NAME.app"
    cp -R "$APP_BUNDLE" "/Applications/"
    echo "已安装到 /Applications/$APP_NAME.app"
    echo "双击打开即可使用，或设置为登录项自动启动"
fi

echo ""
echo "提示: 运行 'bash build.sh --install' 直接安装到应用程序文件夹"
