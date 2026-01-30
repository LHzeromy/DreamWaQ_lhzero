#!/bin/bash
# TensorBoard 快捷工具 - 一键安装脚本

set -e

echo ""
echo "=============================================="
echo "   🔥 TensorBoard 快捷工具 安装程序"
echo "=============================================="
echo ""

# 检查 Python
if ! command -v python3 &> /dev/null; then
    echo "❌ 错误: 未找到 Python3"
    echo "   请先安装 Python3"
    exit 1
fi
echo "✅ Python3: $(python3 --version)"

# 检查 tensorboard
if ! command -v tensorboard &> /dev/null; then
    echo "⚠️  警告: 未找到 tensorboard"
    echo "   建议安装: pip install tensorboard"
fi

# 创建目录
INSTALL_DIR="$HOME/.local/bin"
mkdir -p "$INSTALL_DIR"

# 下载/复制脚本
SCRIPT_URL="https://raw.githubusercontent.com/YOUR_REPO/tb/main/tb"
SCRIPT_PATH="$INSTALL_DIR/tb"

# 如果是本地安装，使用当前目录的tb
if [ -f "$(dirname "$0")/tb" ]; then
    cp "$(dirname "$0")/tb" "$SCRIPT_PATH"
    echo "✅ 从本地复制脚本"
else
    # 尝试从网络下载
    if command -v curl &> /dev/null; then
        curl -fsSL "$SCRIPT_URL" -o "$SCRIPT_PATH" 2>/dev/null || {
            echo "❌ 下载失败，请手动复制tb文件到 $INSTALL_DIR"
            exit 1
        }
    elif command -v wget &> /dev/null; then
        wget -q "$SCRIPT_URL" -O "$SCRIPT_PATH" 2>/dev/null || {
            echo "❌ 下载失败，请手动复制tb文件到 $INSTALL_DIR"
            exit 1
        }
    fi
fi

# 添加执行权限
chmod +x "$SCRIPT_PATH"
echo "✅ 脚本已安装到: $SCRIPT_PATH"

# 检查 PATH
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo ""
    echo "📝 需要将 $INSTALL_DIR 添加到 PATH"
    
    # 检测 shell
    SHELL_RC=""
    if [ -n "$ZSH_VERSION" ] || [ -f "$HOME/.zshrc" ]; then
        SHELL_RC="$HOME/.zshrc"
    else
        SHELL_RC="$HOME/.bashrc"
    fi
    
    # 添加到 rc 文件
    if ! grep -q "$INSTALL_DIR" "$SHELL_RC" 2>/dev/null; then
        echo "" >> "$SHELL_RC"
        echo "# TensorBoard 快捷工具" >> "$SHELL_RC"
        echo "export PATH=\"\$HOME/.local/bin:\$PATH\"" >> "$SHELL_RC"
        echo "✅ 已添加到 $SHELL_RC"
    fi
    
    echo ""
    echo "⚡ 请运行以下命令使配置生效:"
    echo "   source $SHELL_RC"
fi

echo ""
echo "=============================================="
echo "   ✅ 安装完成!"
echo "=============================================="
echo ""
echo "使用方法:"
echo "   tb              # 启动交互界面"
echo "   tb /path/logs   # 直接打开指定路径"
echo ""
