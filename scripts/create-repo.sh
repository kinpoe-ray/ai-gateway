#!/bin/bash

# ============================================
# AI Gateway 一键创建 GitHub 仓库脚本
# ============================================
# 功能: 使用 GitHub CLI 创建仓库并推送代码
# 依赖: gh (GitHub CLI)
# ============================================

set -e

# 配置
REPO_NAME="ai-gateway"
USERNAME="kinpoe-ray"
DESCRIPTION="AI Gateway - 统一 AI 模型网关，支持订阅分摊"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查 GitHub CLI
if ! command -v gh &> /dev/null; then
    log_error "GitHub CLI (gh) 未安装"
    log_info "安装方法:"
    echo "  Windows: winget install GitHub.cli"
    echo "  macOS:   brew install gh"
    echo "  Linux:   https://cli.github.com/"
    exit 1
fi

# 检查登录状态
log_info "检查 GitHub 登录状态..."
if ! gh auth status &> /dev/null; then
    log_warn "未登录 GitHub，请先登录:"
    gh auth login
fi

# 显示当前登录用户
CURRENT_USER=$(gh api user --jq '.login')
log_info "当前登录用户: $CURRENT_USER"

# 确认创建仓库
echo ""
log_warn "即将创建仓库:"
echo "  名称: $REPO_NAME"
echo "  描述: $DESCRIPTION"
echo "  所有者: $USERNAME"
echo ""
read -p "确认创建? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_info "已取消"
    exit 0
fi

# 创建仓库
log_info "创建 GitHub 仓库..."
gh repo create \
    "$USERNAME/$REPO_NAME" \
    --public \
    --description "$DESCRIPTION" \
    --source=. \
    --remote=origin \
    --push

# 检查是否成功
if [ $? -eq 0 ]; then
    log_info "仓库创建成功！"
    echo ""
    log_info "仓库信息:"
    echo "  URL:  https://github.com/$USERNAME/$REPO_NAME"
    echo "  Git:  git@github.com:$USERNAME/$REPO_NAME.git"
    echo ""
    log_info "下一步:"
    echo "  1. 访问 https://github.com/$USERNAME/$REPO_NAME"
    echo "  2. 启用 GitHub Pages (Settings → Pages)"
    echo "  3. 配置 GitHub Actions (Settings → Actions)"
else
    log_error "仓库创建失败"
    exit 1
fi
