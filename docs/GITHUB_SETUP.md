# GitHub 仓库创建指南

## 🚀 方式一：使用脚本（推荐）⭐

### 前置条件

安装 GitHub CLI：
```bash
# Windows (PowerShell)
winget install GitHub.cli

# macOS
brew install gh

# Linux
# https://cli.github.com/
```

### 一键创建

```bash
cd ai-gateway
./scripts/create-repo.sh
```

脚本会自动：
1. ✅ 检查登录状态
2. ✅ 创建 GitHub 仓库
3. ✅ 推送代码
4. ✅ 配置远程仓库

---

## 📝 方式二：手动创建

### 步骤 1: 在 GitHub 创建仓库

1. 访问 https://github.com/new
2. 填写信息：
   - **Repository name**: `ai-gateway`
   - **Description**: `AI Gateway - 统一 AI 模型网关，支持订阅分摊`
   - **Visibility**: ✅ Public
   - ⚠️ **不要勾选** "Add a README file"
   - ⚠️ **不要勾选** "Add .gitignore"
3. 点击 "Create repository"

### 步骤 2: 推送代码

```bash
cd ai-gateway

# 添加远程仓库
git remote add origin https://github.com/kinpoe-ray/ai-gateway.git

# 推送代码
git branch -M main
git push -u origin main
```

---

## ✅ 验证

访问 https://github.com/kinpoe-ray/ai-gateway

你应该看到：
- ✅ README.md
- ✅ docker-compose.yml
- ✅ landing-page/
- ✅ services/ (显示为 submodule)

---

## 🎯 下一步

### 1. 启用 GitHub 功能

#### GitHub Pages（可选）
```
Settings → Pages
Source: Deploy from a branch
Branch: main / root folder
Save
```

#### GitHub Actions
```
Settings → Actions → General
✅ Allow all actions and reusable workflows
Save
```

### 2. 配置仓库

#### 添加 Topics
```
Settings → Topics
ai-gateway, claude-api, openai-api, subscription-split-billing
```

#### 设置描述
```
Settings → General
Description: 统一 AI 模型网关，支持订阅分摊，降低 80% 成本
Website: https://yourgateway.com (可选)
```

### 3. 创建 Releases（可选）
```
Releases → Create a new release
Tag: v0.1.0
Title: Initial Release
Description: MVP 版本，包含基础网关和落地页
```

---

## 📊 仓库统计

创建后，你的仓库将包含：
- 📁 19 个文件
- 📦 2 个 submodules
- 📝 2 个 commits
- 🌿 main 分支

---

## 🔗 有用链接

- 仓库 URL: https://github.com/kinpoe-ray/ai-gateway
- Git URL: git@github.com:kinpoe-ray/ai-gateway.git
- Clone: `git clone --recurse-submodules https://github.com/kinpoe-ray/ai-gateway.git`

---

## ❓ 常见问题

### Q: 提示 "remote origin already exists"？
```bash
git remote remove origin
git remote add origin https://github.com/kinpoe-ray/ai-gateway.git
```

### Q: Submodule 显示为空文件夹？
```bash
git submodule update --init --recursive
```

### Q: 推送失败？
```bash
# 检查远程仓库
git remote -v

# 检查分支
git branch -a

# 强制推送（谨慎使用）
git push -f origin main
```

---

需要帮助？打开 GitHub Issue:
https://github.com/kinpoe-ray/ai-gateway/issues
