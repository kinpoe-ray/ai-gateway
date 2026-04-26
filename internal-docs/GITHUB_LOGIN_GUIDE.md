# GitHub CLI 登录指南

## 步骤 1: 重新登录 GitHub CLI

在终端执行：

```bash
gh auth login
```

然后按以下步骤操作：

### 选择 GitHub
```
? What account do you want to log into?
> GitHub.com        # 选择这个
  GitHub Enterprise Server
```

### 选择认证方式
```
? What is your preferred protocol for Git operations?
> HTTPS            # 推荐选择 HTTPS
  SSH
```

### 选择登录方式
```
? Authenticate with GitHub CLI?
> Yes              # 选择 Yes
```

### 浏览器授权
```
会自动打开浏览器，点击 "Authorize" 授权
```

### 验证
```bash
gh auth status
```

应该看到：
```
github.com
  ✓ Logged in as kinpoe-ray
  ✓ Git operations
  ✓ GitHub Actions
  ✓ Codespaces
```

---

## 步骤 2: 创建仓库

登录成功后，执行：

```bash
cd /d/6-Work/vibecodingspace/ai-gateway
./scripts/create-repo.sh
```

脚本会自动：
1. ✅ 检查登录状态
2. ✅ 创建仓库 `ai-gateway`
3. ✅ 推送所有代码
4. ✅ 配置远程仓库

---

## 完成

成功后访问：
https://github.com/kinpoe-ray/ai-gateway
