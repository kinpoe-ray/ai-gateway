#!/bin/bash

# ============================================
# AI Gateway 推送到 GitHub（手动创建仓库后使用）
# ============================================

echo "==================================="
echo "AI Gateway 推送到 GitHub"
echo "==================================="
echo ""

# 检查是否在正确的目录
if [ ! -f "docker-compose.yml" ]; then
    echo "错误: 请在 ai-gateway 目录下运行此脚本"
    exit 1
fi

# 配置
USERNAME="kinpoe-ray"
REPO_NAME="ai-gateway"

echo "仓库信息:"
echo "  所有者: $USERNAME"
echo "  仓库名: $REPO_NAME"
echo "  远程: https://github.com/$USERNAME/$REPO_NAME.git"
echo ""

# 检查是否已添加远程仓库
if git remote | grep -q "origin"; then
    echo "检测到已有远程仓库 'origin'"
    read -p "是否覆盖? (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git remote remove origin
    else
        echo "已取消"
        exit 0
    fi
fi

# 添加远程仓库
echo "添加远程仓库..."
git remote add origin https://github.com/$USERNAME/$REPO_NAME.git

# 推送代码
echo "推送代码到 GitHub..."
git branch -M main
git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 成功！"
    echo ""
    echo "访问你的仓库:"
    echo "  https://github.com/$USERNAME/$REPO_NAME"
else
    echo ""
    echo "❌ 推送失败"
    echo ""
    echo "请确保:"
    echo "  1. 已在 GitHub 创建仓库"
    echo "  2. 仓库名为: $REPO_NAME"
    echo "  3. 有推送权限"
fi
