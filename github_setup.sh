#!/bin/bash
# GitHub 仓库设置引导工具
# 用法: ./github_setup.sh

set -e

echo ""
echo "=============================================="
echo "      🐙 GitHub 仓库设置引导工具"
echo "=============================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印步骤
step() {
    echo -e "\n${BLUE}[$1]${NC} $2"
    echo "----------------------------------------"
}

# 成功提示
success() {
    echo -e "${GREEN}✅ $1${NC}"
}

# 警告提示
warn() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# 错误提示
error() {
    echo -e "${RED}❌ $1${NC}"
}

# 检查命令是否存在
check_command() {
    if command -v "$1" &> /dev/null; then
        success "$1 已安装"
        return 0
    else
        error "$1 未安装"
        return 1
    fi
}

# ==================== 步骤 1: 检查环境 ====================
step "1/6" "检查环境"

echo "检查 Git..."
if ! check_command git; then
    echo ""
    echo "请先安装 Git:"
    echo "  Ubuntu/Debian: sudo apt install git"
    echo "  macOS: brew install git"
    exit 1
fi

echo ""
echo "Git 版本: $(git --version)"

# ==================== 步骤 2: 配置 Git 用户信息 ====================
step "2/6" "配置 Git 用户信息"

CURRENT_NAME=$(git config --global user.name 2>/dev/null || echo "")
CURRENT_EMAIL=$(git config --global user.email 2>/dev/null || echo "")

if [ -n "$CURRENT_NAME" ] && [ -n "$CURRENT_EMAIL" ]; then
    echo "当前配置:"
    echo "  用户名: $CURRENT_NAME"
    echo "  邮  箱: $CURRENT_EMAIL"
    echo ""
    read -p "是否修改? (y/N): " MODIFY_USER
    
    if [[ "$MODIFY_USER" =~ ^[Yy]$ ]]; then
        CURRENT_NAME=""
    fi
fi

if [ -z "$CURRENT_NAME" ]; then
    read -p "请输入 GitHub 用户名: " GIT_NAME
    git config --global user.name "$GIT_NAME"
    success "用户名已设置: $GIT_NAME"
fi

if [ -z "$CURRENT_EMAIL" ]; then
    read -p "请输入 GitHub 邮箱: " GIT_EMAIL
    git config --global user.email "$GIT_EMAIL"
    success "邮箱已设置: $GIT_EMAIL"
fi

# ==================== 步骤 3: SSH 密钥设置 ====================
step "3/6" "SSH 密钥设置"

SSH_KEY="$HOME/.ssh/id_ed25519"
SSH_KEY_PUB="$HOME/.ssh/id_ed25519.pub"

if [ -f "$SSH_KEY_PUB" ]; then
    success "SSH 密钥已存在"
    echo ""
    echo "公钥内容 (复制到 GitHub):"
    echo "----------------------------------------"
    cat "$SSH_KEY_PUB"
    echo "----------------------------------------"
else
    echo "未找到 SSH 密钥，正在生成..."
    
    EMAIL=$(git config --global user.email)
    ssh-keygen -t ed25519 -C "$EMAIL" -f "$SSH_KEY" -N ""
    
    success "SSH 密钥已生成"
    echo ""
    echo "公钥内容 (复制到 GitHub):"
    echo "----------------------------------------"
    cat "$SSH_KEY_PUB"
    echo "----------------------------------------"
fi

echo ""
echo -e "${YELLOW}📋 请复制上方公钥，添加到 GitHub:${NC}"
echo "   1. 打开 https://github.com/settings/keys"
echo "   2. 点击 'New SSH key'"
echo "   3. 粘贴公钥并保存"
echo ""
read -p "完成后按回车继续..."

# 测试 SSH 连接
echo ""
echo "测试 SSH 连接..."
ssh -T git@github.com 2>&1 | grep -q "successfully authenticated" && \
    success "SSH 连接成功!" || \
    warn "SSH 连接测试完成 (首次可能显示警告,属正常)"

# ==================== 步骤 4: 初始化本地仓库 ====================
step "4/6" "初始化本地仓库"

# 获取当前目录
CURRENT_DIR=$(pwd)
echo "当前目录: $CURRENT_DIR"
echo ""

read -p "是否在当前目录初始化 Git 仓库? (Y/n): " INIT_HERE

if [[ ! "$INIT_HERE" =~ ^[Nn]$ ]]; then
    if [ -d ".git" ]; then
        success "Git 仓库已存在"
    else
        git init
        success "Git 仓库已初始化"
    fi
else
    read -p "请输入要初始化的目录路径: " REPO_DIR
    REPO_DIR=$(eval echo "$REPO_DIR")  # 展开 ~
    
    if [ ! -d "$REPO_DIR" ]; then
        error "目录不存在: $REPO_DIR"
        exit 1
    fi
    
    cd "$REPO_DIR"
    
    if [ -d ".git" ]; then
        success "Git 仓库已存在"
    else
        git init
        success "Git 仓库已初始化"
    fi
fi

# ==================== 步骤 5: 创建 .gitignore ====================
step "5/6" "创建 .gitignore (可选)"

if [ -f ".gitignore" ]; then
    echo ".gitignore 已存在，跳过"
else
    read -p "是否创建 .gitignore? (Y/n): " CREATE_IGNORE
    
    if [[ ! "$CREATE_IGNORE" =~ ^[Nn]$ ]]; then
        cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*.egg-info/
dist/
build/
.eggs/
*.egg

# 虚拟环境
venv/
.env/
.venv/

# IDE
.idea/
.vscode/
*.swp
*.swo

# 日志和数据
*.log
logs/
*.pkl
*.pt
*.pth
*.ckpt

# 系统文件
.DS_Store
Thumbs.db

# 其他
*.tmp
*.temp
EOF
        success ".gitignore 已创建"
    fi
fi

# ==================== 步骤 6: 连接远程仓库 ====================
step "6/6" "连接远程仓库"

REMOTE_URL=$(git remote get-url origin 2>/dev/null || echo "")

if [ -n "$REMOTE_URL" ]; then
    echo "当前远程仓库: $REMOTE_URL"
    read -p "是否修改? (y/N): " MODIFY_REMOTE
    
    if [[ ! "$MODIFY_REMOTE" =~ ^[Yy]$ ]]; then
        echo ""
        success "设置完成!"
        echo ""
        echo "=============================================="
        echo "   🎉 GitHub 仓库设置完成!"
        echo "=============================================="
        echo ""
        echo "📋 常用命令:"
        echo "   git add .              # 添加所有文件"
        echo "   git commit -m \"消息\"   # 提交更改"
        echo "   git push               # 推送到 GitHub"
        echo "   git pull               # 拉取更新"
        echo ""
        exit 0
    fi
    
    git remote remove origin
fi

echo ""
echo "请在 GitHub 创建新仓库:"
echo "   1. 打开 https://github.com/new"
echo "   2. 输入仓库名称 (建议: $(basename $(pwd)))"
echo "   3. 不要勾选 'Add a README file'"
echo "   4. 点击 'Create repository'"
echo ""
read -p "创建后，输入仓库 SSH 地址 (git@github.com:用户名/仓库名.git): " REPO_URL

if [ -z "$REPO_URL" ]; then
    warn "未输入仓库地址，跳过远程设置"
else
    git remote add origin "$REPO_URL"
    success "远程仓库已添加: $REPO_URL"
    
    # 首次提交
    read -p "是否进行首次提交? (Y/n): " FIRST_COMMIT
    
    if [[ ! "$FIRST_COMMIT" =~ ^[Nn]$ ]]; then
        git add .
        git commit -m "Initial commit"
        git branch -M main
        git push -u origin main
        success "首次提交完成!"
    fi
fi

echo ""
echo "=============================================="
echo "   🎉 GitHub 仓库设置完成!"
echo "=============================================="
echo ""
echo "📋 常用命令:"
echo "   git add .              # 添加所有文件"
echo "   git commit -m \"消息\"   # 提交更改"
echo "   git push               # 推送到 GitHub"
echo "   git pull               # 拉取更新"
echo "   git status             # 查看状态"
echo "   git log --oneline      # 查看提交历史"
echo ""
