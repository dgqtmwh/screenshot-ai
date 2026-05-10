#!/bin/bash
set -euo pipefail

echo "🚀 截屏 AI - 一键 Setup"
echo "========================"

if ! command -v xcodegen &>/dev/null; then
    echo "📦 安装 XcodeGen..."
    brew install xcodegen
fi
echo "✅ XcodeGen 已就绪"

echo "🔧 生成 Xcode 项目..."
xcodegen generate
echo "✅ 项目已生成"

echo "📱 打开 Xcode..."
open ScreenshotAI.xcodeproj

echo ""
echo "🎉 完成！选 iOS 18+ Simulator → Cmd+R"
