# AI Gateway - 统一 AI 模型网关

> 一个 API Key，管理 40+ AI 模型，支持订阅分摊，降低 80% 成本

[![License](https://img.shields.io/badge/license-AGPL%20v3-blue.svg)](LICENSE)
[![GitHub Stars](https://img.shields.io/github/stars/your/ai-gateway?style=social)](https://github.com/your/ai-gateway)

## 🚀 特性

- **🌍 40+ 模型支持**: OpenAI、Claude、Gemini、DeepSeek 等
- **🔄 格式转换**: OpenAI ⇄ Claude ⇄ Gemini 自动转换
- **👥 订阅分摊**: 多人共享订阅，精准计费，降低成本
- **💰 灵活计费**: Token 级别计费，支持按量付费
- **🔒 私有化部署**: Docker 一键部署，数据完全可控
- **🛠️ 原生工具支持**: Claude Code、Codex CLI、Cursor 等

## 📚 文档

- [产品规划](./docs/AI-Gateway-Product-Plan.md)
- [快速开始](./docs-site/docs/quickstart)
- [API 文档](./docs-site/docs/api)
- [部署指南](./docs-site/docs/deployment)

## 🎯 快速开始

### 方式一：Docker Compose（推荐）

```bash
# 克隆项目（包含 submodule）
git clone --recurse-submodules https://github.com/your/ai-gateway.git
cd ai-gateway

# 启动所有服务
docker-compose up -d

# 访问控制台
open http://localhost:3000
```

### 方式二：使用 New-API 镜像

```bash
docker run -d \
  --name ai-gateway \
  -p 3000:3000 \
  -v $(pwd)/data:/data \
  calciumion/new-api:latest
```

## 🏗️ 项目结构

```
ai-gateway/
├── services/                    # 第三方服务
│   ├── new-api/                # New-API (submodule)
│   └── sub2api/                # Sub2API (submodule)
├── landing-page/               # 产品落地页 (Nuxt 3)
├── plugins/                    # 插件系统
│   ├── subscription-manager/   # 订阅分摊插件
│   ├── payment-gateway/        # 支付插件
│   └── referral-system/        # 邀请码插件
├── gateway-api/                # 主网关服务
├── docs-site/                  # 文档站点 (Docusaurus)
├── deploy/                     # 部署配置
└── scripts/                    # 运维脚本
```

## 🔄 更新 Submodule

```bash
# 更新所有 submodule
git submodule update --remote --merge

# 更新特定 submodule
cd services/new-api
git pull origin main
```

## 🛠️ 开发

### 前置要求

- Go 1.21+
- Node.js 18+
- PostgreSQL 15+
- Redis 7+

### 启动开发环境

```bash
# 启动基础服务
docker-compose -f deploy/docker/docker-compose.dev.yml up -d

# 启动落地页
cd landing-page
npm install
npm run dev

# 启动文档站点
cd docs-site
npm install
npm run start
```

## 📝 路线图

- [x] 基础网关能力 (New-API 集成)
- [x] 产品落地页 (Nuxt 3)
- [ ] 订阅分摊系统
- [ ] 支付集成
- [ ] 邀请码系统
- [ ] 监控告警

## 🤝 贡献

欢迎贡献！请查看 [CONTRIBUTING.md](./CONTRIBUTING.md)

## 📄 许可证

本项目基于 AGPL v3.0 开源。详见 [LICENSE](./LICENSE)

- New-API: MIT License
- Sub2API: LGPL v3.0

## ⚠️ 免责声明

本项目仅供技术学习和研究使用。使用本服务可能违反第三方服务（如 Anthropic、OpenAI）的用户协议，用户需自行承担所有风险。

## 🙏 致谢

- [New-API](https://github.com/QuantumNous/new-api) - 核心网关基础
- [Sub2API](https://github.com/Wei-Shaw/sub2api) - 订阅分摊参考
- [Nbility](https://nbility.dev/) - 产品设计灵感

## 📮 联系我们

- GitHub Issues: [提交问题](https://github.com/your/ai-gateway/issues)
- Email: support@yourgateway.com
- Discord: [加入社区](https://discord.gg/xxx)

---

Made with ❤️ by AI Gateway Team
