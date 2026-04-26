# AI Gateway 产品开发规划文档

> **项目代号**: Unified Gateway  
> **版本**: v1.0  
> **制定日期**: 2025-04-26  
> **核心原则**: 最小改动开源项目 + 产品化落地页 + 订阅分摊能力

---

## 📋 目录

1. [产品定位与目标](#产品定位与目标)
2. [技术架构设计](#技术架构设计)
3. [核心功能规划](#核心功能规划)
4. [产品落地页设计](#产品落地页设计)
5. [订阅分摊系统](#订阅分摊系统)
6. [实施路线图](#实施路线图)
7. [风险控制](#风险控制)
8. [商业化路径](#商业化路径)

---

## 🎯 产品定位与目标

### 核心价值主张

**"一个 API Key，管理所有 AI 模型，分摊成本，降低 80% 使用门槛"**

### 目标用户画像

| 用户类型 | 痛点 | 解决方案 |
|---------|------|---------|
| **个人开发者** | 多个账号管理混乱、成本高 | 统一入口、按量付费 |
| **小团队 (5-20人)** | 额度分配不透明、审计困难 | 多 Token 管理、日志记录 |
| **拼车群体** | 订阅成本高、账单分摊难 | 订阅共享、精准计费 |
| **企业用户** | 合规性、私有化部署 | 私有部署、权限管理 |

### 产品定位

```
Nbility 的产品体验
      +
New-API 的技术基础
      +
Sub2API 的分摊能力
      =
Your Gateway (私有化、可控、合规)
```

---

## 🏗️ 技术架构设计

### 整体架构原则

> **核心原则**: 插件化扩展，最小侵入 New-API 核心代码

```
┌─────────────────────────────────────────────────────────┐
│                    产品层 (新增)                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐              │
│  │ 落地页    │  │ 控制台    │  │ 文档中心  │              │
│  │ (Vue 3)  │  │ (集成)    │  │ (Docusaurus) │          │
│  └──────────┘  └──────────┘  └──────────┘              │
└─────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────┐
│                 网关层 (New-API 核心)                    │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │ 格式转换     │  │ 智能路由     │  │ 缓存计费     │     │
│  │ (不改动)     │  │ (不改动)     │  │ (不改动)     │     │
│  └─────────────┘  └─────────────┘  └─────────────┘     │
└─────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────┐
│                 扩展层 (新增插件系统)                     │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │ 订阅分摊     │  │ 支付系统     │  │ 邀请码       │     │
│  │ (插件)      │  │ (插件)      │  │ (插件)      │     │
│  └─────────────┘  └─────────────┘  └─────────────┘     │
└─────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────┐
│                    基础设施层                            │
│  PostgreSQL  │  Redis  │  Docker  │  Nginx             │
└─────────────────────────────────────────────────────────┘
```

### 技术栈选择

| 层级 | 技术选型 | 理由 |
|------|---------|------|
| **网关核心** | New-API (Go) | 已验证、社区活跃、功能完整 |
| **前端框架** | Vue 3 + Vite | 与 New-API 保持一致 |
| **落地页** | Nuxt 3 | SEO 友好、支持 SSR |
| **文档系统** | Docusaurus | 开源、支持 MDX、搜索 |
| **数据库** | PostgreSQL 15+ | JSON 支持、ACID、可靠 |
| **缓存** | Redis 7+ | 会话、限流、队列 |
| **部署** | Docker Compose | 一键部署、易于迁移 |
| **监控** | Prometheus + Grafana | 可观测性 |

### 插件化设计

**关键**: 不要直接修改 New-API 核心代码，而是通过中间件/插件扩展

```yaml
# 插件系统架构
plugins:
  - name: subscription-manager
    type: middleware
    hook: before_request
    priority: 10
    enabled: true

  - name: payment-gateway
    type: service
    endpoint: /api/payment/*
    enabled: true

  - name: referral-system
    type: background_job
    schedule: "*/5 * * * *"
    enabled: false
```

**实现方式**:

1. **中间件注入** (在 New-API 的 Gin 路由前插入)
```go
// plugin/middleware/subscription.go
func SubscriptionMiddleware() gin.HandlerFunc {
    return func(c *gin.Context) {
        // 检查用户订阅状态
        // 记录 Token 消耗
        // 分摊计算
        c.Next()
    }
}
```

2. **独立服务** (通过 Docker Compose 添加容器)
```yaml
services:
  new-api:
    image: calciumion/new-api:latest
    # 不改动

  subscription-service:
    build: ./plugins/subscription
    depends_on:
      - new-api
      - postgres
```

3. **数据库扩展** (添加新表，不修改现有表结构)
```sql
-- 插件表独立设计
CREATE TABLE plugin_subscriptions (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    plan_type VARCHAR(50),
    quota_remaining INTEGER,
    created_at TIMESTAMP
);

CREATE TABLE plugin_usage_logs (
    id UUID PRIMARY KEY,
    token_id UUID,
    model_name VARCHAR(100),
    tokens_used INTEGER,
    cost_calculated DECIMAL(10, 4),
    subscription_id UUID REFERENCES plugin_subscriptions(id)
);
```

---

## 🎨 核心功能规划

### Phase 1: 基础网关能力 (Week 1-2)

**目标**: 基于 New-API 快速搭建可用网关

| 功能模块 | 优先级 | 工作量 | 说明 |
|---------|--------|--------|------|
| **部署脚本** | P0 | 2天 | Docker Compose 一键部署 |
| **格式转换** | P0 | 0天 | New-API 内置 (OpenAI ⇄ Claude ⇄ Gemini) |
| **Token 管理** | P0 | 0天 | New-API 内置 |
| **基础日志** | P0 | 1天 | 扩展日志字段 (订阅 ID) |
| **健康检查** | P1 | 0.5天 | /health 端点、Prometheus 指标 |

**验收标准**:
- ✅ 10 分钟内完成部署
- ✅ OpenAI SDK 能正常调用 Claude
- ✅ 日志能记录每次请求的 Token 消耗

---

### Phase 2: 产品落地页 (Week 3-4)

**参考**: Nbility 的设计语言

#### 2.1 落地页结构

```
/ (首页)
├── Hero Section
│   ├── 标题: "一个 API Key，管理 40+ AI 模型"
│   ├── 副标题: "统一接入 Claude、GPT、Gemini，支持订阅分摊"
│   ├── CTA: "立即开始" + "查看文档"
│   └── Demo: 终端代码片段 (配置示例)
│
├── Features Section (卡片式)
│   ├── 卡片 1: 40+ 模型支持
│   ├── 卡片 2: 订阅分摊 (Sub2API 能力)
│   ├── 卡片 3: 精准计费
│   ├── 卡片 4: 原生工具支持 (Claude Code/Codex CLI)
│   └── 卡片 5: 私有化部署
│
├── How it Works (三步流程)
│   ├── Step 1: 添加订阅 (OAuth/API Key)
│   ├── Step 2: 生成网关 Token
│   └── Step 3: 配置工具开始使用
│
├── Pricing Section
│   ├── Free: 试用 (限制请求数)
│   ├── Pro: 按量付费 (¥0.002/1K tokens)
│   └── Team: 订阅分摊 (人均更低)
│
├── Playground Section
│   ├── 在线测试各个模型
│   └── 代码生成器 (配置助手)
│
├── Footer
│   ├── 文档链接
│   ├── GitHub 链接
│   └── 状态页链接
```

#### 2.2 设计资源

**技术栈**: Nuxt 3 + TailwindCSS + shadcn/ui

**关键组件**:

1. **Hero 组件** (渐变背景 + 代码片段)
```vue
<!-- components/landing/Hero.vue -->
<template>
  <section class="relative overflow-hidden bg-gradient-to-b from-slate-900 to-slate-800">
    <div class="absolute inset-0 bg-grid-slate-700/25 [mask-image:linear-gradient(0deg,white,rgba(255,255,255,0.6))]" />

    <div class="relative mx-auto max-w-7xl px-6 py-24 sm:py-32 lg:px-8">
      <div class="mx-auto max-w-3xl text-center">
        <h1 class="text-5xl font-bold tracking-tight text-white sm:text-7xl">
          一个 API Key
          <span class="bg-gradient-to-r from-cyan-400 to-blue-500 bg-clip-text text-transparent">
            管理所有 AI
          </span>
        </h1>

        <p class="mt-6 text-lg leading-8 text-slate-300">
          统一接入 Claude、GPT、Gemini 等 40+ 模型，支持订阅分摊，降低 80% 成本
        </p>

        <div class="mt-10 flex items-center justify-center gap-x-6">
          <Button size="lg" class="px-8">
            立即开始 <ArrowRight class="ml-2 h-4 w-4" />
          </Button>
          <Button variant="outline" size="lg">
            查看文档
          </Button>
        </div>

        <!-- 代码片段演示 -->
        <div class="mt-16 rounded-xl bg-slate-950/50 p-6 shadow-2xl">
          <TerminalCode />
        </div>
      </div>
    </div>
  </section>
</template>
```

2. **Feature 卡片** (悬停动效)
```vue
<!-- components/landing/FeatureCard.vue -->
<template>
  <div class="group relative overflow-hidden rounded-2xl bg-slate-800/50 p-8 backdrop-blur-sm transition-all hover:bg-slate-800 hover:shadow-xl hover:shadow-cyan-500/10">
    <div class="absolute inset-0 bg-gradient-to-br from-cyan-500/10 to-blue-500/10 opacity-0 transition-opacity group-hover:opacity-100" />

    <Icon :name="icon" class="relative h-12 w-12 text-cyan-400" />

    <h3 class="relative mt-4 text-xl font-semibold text-white">
      {{ title }}
    </h3>

    <p class="relative mt-2 text-slate-400">
      {{ description }}
    </p>
  </div>
</template>
```

3. **Pricing 表格** (切换动画)
```vue
<!-- components/landing/Pricing.vue -->
<template>
  <div class="grid gap-8 lg:grid-cols-3">
    <PricingCard
      v-for="plan in plans"
      :key="plan.name"
      :plan="plan"
      :popular="plan.name === 'Pro'"
    />
  </div>
</template>
```

#### 2.3 配置代码生成器

**核心功能**: 用户选择工具 → 自动生成配置代码

```vue
<!-- components/landing/ConfigGenerator.vue -->
<script setup lang="ts">
const tools = [
  { name: 'Claude Code', icon: 'lucide:terminal' },
  { name: 'OpenAI Codex', icon: 'lucide:code' },
  { name: 'Cursor', icon: 'lucide:mouse-pointer' },
  { name: 'Continue.dev', icon: 'lucide:cpu' },
]

const selectedTool = ref(tools[0])
const userToken = ref('sk-demo-token')

const configCode = computed(() => {
  switch (selectedTool.value.name) {
    case 'Claude Code':
      return `export ANTHROPIC_BASE_URL="https://your-gateway.com"
export ANTHROPIC_AUTH_TOKEN="${userToken.value}"
claude`
    case 'OpenAI Codex':
      return `export OPENAI_BASE_URL="https://your-gateway.com/v1"
export OPENAI_API_KEY="${userToken.value}"
codex --model gpt-5`
    // ...
  }
})
</script>
```

**交付物**:
- ✅ 响应式落地页 (移动端适配)
- ✅ 暗色主题 (参考 Nbility)
- ✅ SEO 优化 (meta 标签、sitemap)
- ✅ 多语言支持 (i18n)

---

### Phase 3: 订阅分摊系统 (Week 5-8)

**参考**: Sub2API 的核心能力

#### 3.1 系统设计

**核心概念**:

```
用户 A (订阅持有者)
  ↓ 添加订阅
订阅池 (Claude Pro / GPT Plus / Gemini Advanced)
  ↓ 分配额度
用户 B、C、D (拼车成员)
  ↓ 使用
网关转发 → 记录消耗 → 精准分摊
```

#### 3.2 数据模型

```sql
-- 订阅表
CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID REFERENCES users(id) NOT NULL,
    provider VARCHAR(50) NOT NULL,  -- 'anthropic', 'openai', 'google'
    account_type VARCHAR(50),        -- 'claude-pro', 'gpt-plus', 'gemini-advanced'
    auth_method VARCHAR(20),         -- 'oauth', 'api_key'
    credentials JSONB,               -- 加密存储
    monthly_quota INTEGER,           -- 月度额度 (tokens)
    quota_reset_day INTEGER,         -- 重置日 (每月几号)
    max_concurrent_requests INTEGER DEFAULT 5,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 订阅成员表 (拼车)
CREATE TABLE subscription_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID REFERENCES subscriptions(id) NOT NULL,
    user_id UUID REFERENCES users(id) NOT NULL,
    share_percentage DECIMAL(5, 2) NOT NULL,  -- 分摊比例 (0-100)
    monthly_quota_limit INTEGER,              -- 个人月度限额
    used_this_month INTEGER DEFAULT 0,
    joined_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(subscription_id, user_id)
);

-- Token 消耗记录
CREATE TABLE token_usage_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID REFERENCES subscriptions(id),
    user_id UUID REFERENCES users(id),
    model_name VARCHAR(100) NOT NULL,
    tokens_used INTEGER NOT NULL,
    cost_calculated DECIMAL(10, 6),
    request_timestamp TIMESTAMP DEFAULT NOW(),
    metadata JSONB  -- 请求详情
);

-- 分摊账单
CREATE TABLE split_bills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID REFERENCES subscriptions(id),
    billing_period DATE NOT NULL,  -- 2025-04-01
    total_cost DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'CNY',
    status VARCHAR(20) DEFAULT 'pending',  -- pending, paid, overdue
    created_at TIMESTAMP DEFAULT NOW()
);

-- 账单明细
CREATE TABLE split_bill_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bill_id UUID REFERENCES split_bills(id),
    user_id UUID REFERENCES users(id),
    share_amount DECIMAL(10, 2) NOT NULL,
    usage_tokens INTEGER NOT NULL,
    usage_percentage DECIMAL(5, 2) NOT NULL
);
```

#### 3.3 核心算法

**智能调度算法** (参考 Sub2API)

```go
// service/scheduler.go
type SubscriptionScheduler struct {
    db    *gorm.DB
    redis *redis.Client
}

func (s *SubscriptionScheduler) SelectSubscription(ctx context.Context, req *Request) (*Subscription, error) {
    // 1. 查询可用订阅
    subs, err := s.queryAvailableSubscriptions(ctx, req)
    if err != nil {
        return nil, err
    }

    // 2. 应用调度策略
    return s.applyStrategy(ctx, subs, req)
}

func (s *SubscriptionScheduler) applyStrategy(ctx context.Context, subs []*Subscription, req *Request) (*Subscription, error) {
    // 策略 1: Sticky Session (同一用户优先用同一订阅)
    if sub := s.getStickySubscription(ctx, req.UserID); sub != nil {
        if s.checkQuota(ctx, sub, req) {
            return sub, nil
        }
    }

    // 策略 2: 负载均衡 (选择当前使用最少的订阅)
    var selected *Subscription
    minUsage := math.MaxInt32

    for _, sub := range subs {
        if !s.checkQuota(ctx, sub, req) {
            continue
        }

        usage := s.getCurrentUsage(ctx, sub.ID)
        if usage < minUsage {
            minUsage = usage
            selected = sub
        }
    }

    if selected != nil {
        // 设置 Sticky Session
        s.setStickySubscription(ctx, req.UserID, selected.ID, 10*time.Minute)
        return selected, nil
    }

    return nil, ErrNoAvailableSubscription
}

func (s *SubscriptionScheduler) checkQuota(ctx context.Context, sub *Subscription, req *Request) bool {
    // 检查订阅级限额
    if sub.QuotaRemaining < req.EstimatedTokens {
        return false
    }

    // 检查用户级限额 (如果是拼车成员)
    if member := s.getSubscriptionMember(ctx, sub.ID, req.UserID); member != nil {
        if member.MonthlyQuotaLimit-member.UsedThisMonth < req.EstimatedTokens {
            return false
        }
    }

    // 检查并发限制
    concurrent := s.getConcurrentRequests(ctx, sub.ID)
    if concurrent >= sub.MaxConcurrentRequests {
        return false
    }

    return true
}
```

**精准计费算法**

```go
// service/billing.go
func (b *BillingService) CalculateCost(ctx context.Context, usage *TokenUsage) (decimal.Decimal, error) {
    // 1. 获取模型定价
    pricing, err := b.pricingRepo.GetModelPricing(ctx, usage.ModelName)
    if err != nil {
        return decimal.Zero, err
    }

    // 2. 计算基础成本
    inputCost := pricing.InputPrice.Mul(decimal.NewFromInt(int64(usage.InputTokens)))
    outputCost := pricing.OutputPrice.Mul(decimal.NewFromInt(int64(usage.OutputTokens)))
    cacheCost := pricing.CacheReadPrice.Mul(decimal.NewFromInt(int64(usage.CacheReadTokens)))

    totalCost := inputCost.Add(outputCost).Add(cacheCost)

    // 3. 应用平台加价 (如果设置了毛利率)
    if b.platformMargin > 0 {
        totalCost = totalCost.Mul(decimal.NewFromFloat(1 + b.platformMargin))
    }

    return totalCost, nil
}

func (b *BillingService) SplitCost(ctx context.Context, sub *Subscription, cost decimal.Decimal) ([]*SplitItem, error) {
    // 1. 获取所有成员
    members, err := b.memberRepo.GetBySubscriptionID(ctx, sub.ID)
    if err != nil {
        return nil, err
    }

    // 2. 获取本期使用情况
    period := GetCurrentBillingPeriod()
    usage, err := b.usageRepo.GetBySubscriptionAndPeriod(ctx, sub.ID, period)
    if err != nil {
        return nil, err
    }

    var splits []*SplitItem
    totalTokens := 0

    for _, u := range usage {
        totalTokens += u.TokensUsed
    }

    // 3. 按使用量分摊
    for _, member := range members {
        memberUsage := b.getUserUsageInPeriod(ctx, member.UserID, sub.ID, period)
        if totalTokens > 0 {
            percentage := decimal.NewFromInt(int64(memberUsage)).Div(decimal.NewFromInt(int64(totalTokens)))
            shareAmount := cost.Mul(percentage)

            splits = append(splits, &SplitItem{
                UserID:  member.UserID,
                Amount:  shareAmount,
                Tokens:  memberUsage,
                Percent: percentage.Mul(decimal.NewFromInt(100)),
            })
        }
    }

    return splits, nil
}
```

#### 3.4 支付集成

**支持方式**:

1. **Stripe** (国际卡)
2. **支付宝 / 微信支付** (国内)
3. **余额充值** (平台内积分)

```go
// service/payment.go
type PaymentService struct {
    stripeClient *stripe.Client
    alipayClient *alipay.Client
    wxpayClient  *wxpay.Client
}

func (p *PaymentService) CreatePaymentIntent(ctx context.Context, req *CreatePaymentRequest) (*PaymentIntent, error) {
    // 根据用户选择的路由
    switch req.Method {
    case "stripe":
        return p.createStripeIntent(ctx, req)
    case "alipay":
        return p.createAlipayOrder(ctx, req)
    case "wechat":
        return p.createWxpayOrder(ctx, req)
    case "balance":
        return p.deductFromBalance(ctx, req)
    default:
        return nil, ErrUnsupportedPaymentMethod
    }
}
```

#### 3.5 管理界面

**订阅管理页面**:

```
/subscription
├── 我的订阅
│   ├── 添加订阅 (OAuth / API Key)
│   ├── 订阅列表 (状态、额度、成员)
│   └── 编辑订阅 (并发限制、成员管理)
│
├── 拼车管理
│   ├── 邀请成员 (生成邀请链接)
│   ├── 成员列表 (使用量、分摊比例)
│   └── 账单历史 (每月分摊明细)
│
└── 使用统计
    ├── 实时监控 (并发请求数、剩余额度)
    ├── 历史趋势 (Token 消耗图表)
    └── 成本分析 (模型使用占比、成本预测)
```

**交付物**:
- ✅ 订阅添加流程 (OAuth/Key)
- ✅ 智能调度引擎
- ✅ 精准计费系统
- ✅ 账单生成与导出
- ✅ 支付集成 (至少一种)
- ✅ 管理界面 (Vue 组件)

---

### Phase 4: 高级功能 (Week 9-12)

#### 4.1 邀请码与奖励系统

```sql
-- 邀请码表
CREATE TABLE referral_codes (
    code VARCHAR(20) PRIMARY KEY,
    creator_id UUID REFERENCES users(id),
    reward_type VARCHAR(20),  -- 'percentage', 'fixed_amount', 'free_quota'
    reward_value DECIMAL(10, 2),
    max_uses INTEGER DEFAULT 100,
    used_count INTEGER DEFAULT 0,
    expires_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 邀请记录
CREATE TABLE referral_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(20) REFERENCES referral_codes(code),
    inviter_id UUID REFERENCES users(id),
    invitee_id UUID REFERENCES users(id),
    reward_given DECIMAL(10, 2),
    created_at TIMESTAMP DEFAULT NOW()
);
```

**实现**:
```go
// service/referral.go
func (r *ReferralService) ApplyReferralCode(ctx context.Context, userID, code string) (*ReferralReward, error) {
    // 1. 验证码
    referral, err := r.repo.GetByCode(ctx, code)
    if err != nil {
        return nil, ErrInvalidReferralCode
    }

    // 2. 检查限制
    if referral.UsedCount >= referral.MaxUses {
        return nil, ErrReferralCodeExhausted
    }
    if referral.ExpiresAt.Before(time.Now()) {
        return nil, ErrReferralCodeExpired
    }

    // 3. 发放奖励
    reward := r.calculateReward(referral)
    if err := r.balanceService.AddCredit(ctx, userID, reward.Amount, "referral"); err != nil {
        return nil, err
    }

    // 4. 记录
    r.repo.CreateRecord(ctx, referral.CreatorID, userID, reward.Amount)
    r.repo.IncrementUsedCount(ctx, code)

    return reward, nil
}
```

#### 4.2 缓存优化 (参考 New-API)

```go
// middleware/cache.go
func CacheMiddleware(cache *redis.Client) gin.HandlerFunc {
    return func(c *gin.Context) {
        // 检查请求是否可缓存
        if !isCacheable(c.Request) {
            c.Next()
            return
        }

        // 生成缓存键
        key := generateCacheKey(c.Request)

        // 尝试从缓存读取
        if cached, err := cache.Get(c, key); err == nil {
            // 设置缓存命中标记
            c.Header("X-Cache", "HIT")
            c.Data(200, "application/json", cached)
            c.Abort()
            return
        }

        // 执行请求
        c.Next()

        // 缓存响应 (仅成功请求)
        if c.Writer.Status() == 200 {
            response := c.Writer.Body.Bytes()
            cache.Set(c, key, response, 10*time.Minute)
            c.Header("X-Cache", "MISS")
        }
    }
}
```

#### 4.3 监控告警

**Prometheus 指标**:

```go
// metrics/metrics.go
var (
    requestsTotal = prometheus.NewCounterVec(
        prometheus.CounterOpts{
            Name: "gateway_requests_total",
            Help: "Total number of requests",
        },
        []string{"model", "status"},
    )

    tokensConsumed = prometheus.NewCounterVec(
        prometheus.CounterOpts{
            Name: "gateway_tokens_consumed_total",
            Help: "Total tokens consumed",
        },
        []string{"model", "subscription_id"},
    )

    activeSubscriptions = prometheus.NewGaugeVec(
        prometheus.GaugeOpts{
            Name: "gateway_active_subscriptions",
            Help: "Number of active subscriptions",
        },
        []string{"provider"},
    )

    requestDuration = prometheus.NewHistogramVec(
        prometheus.HistogramOpts{
            Name:    "gateway_request_duration_seconds",
            Help:    "Request duration in seconds",
            Buckets: prometheus.DefBuckets,
        },
        []string{"model"},
    )
)
```

**Grafana 仪表板**:
- 请求量趋势
- Token 消耗排名
- 订阅健康状态
- 错误率监控
- 成本趋势预测

---

## 🎨 产品落地页详细设计

### 页面结构

```
┌──────────────────────────────────────────────────────────┐
│                     Header (固定)                         │
│  Logo | 导航 | 文档 | GitHub | 登录 / 注册               │
└──────────────────────────────────────────────────────────┘
┌──────────────────────────────────────────────────────────┐
│                      Hero Section                        │
│  ┌────────────────────────────────────────────────┐     │
│  │  标题: "一个 API Key，管理所有 AI"             │     │
│  │  副标题: "40+ 模型 · 订阅分摊 · 私有化部署"     │     │
│  │  CTA: [开始使用] [查看演示]                     │     │
│  └────────────────────────────────────────────────┘     │
│  ┌────────────────────────────────────────────────┐     │
│  │  终端代码演示 (暗色背景 + 语法高亮)            │     │
│  └────────────────────────────────────────────────┘     │
└──────────────────────────────────────────────────────────┘
┌──────────────────────────────────────────────────────────┐
│                   Features Section                       │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐  │
│  │ 40+ 模型 │ │ 订阅分摊 │ │ 精准计费 │ │ 原生工具 │  │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘  │
└──────────────────────────────────────────────────────────┘
┌──────────────────────────────────────────────────────────┐
│                 How it Works Section                     │
│  添加订阅 → 生成 Token → 配置工具 → 开始使用              │
└──────────────────────────────────────────────────────────┘
┌──────────────────────────────────────────────────────────┐
│                    Pricing Section                       │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐                   │
│  │  Free   │ │   Pro   │ │   Team  │                   │
│  │ ¥0/月   │ │ 按量付费 │ │ 订阅分摊 │                   │
│  └─────────┘ └─────────┘ └─────────┘                   │
└──────────────────────────────────────────────────────────┘
┌──────────────────────────────────────────────────────────┐
│                  Testimonials Section                    │
│  用户评价 / 案例                                          │
└──────────────────────────────────────────────────────────┘
┌──────────────────────────────────────────────────────────┐
│                      Footer                              │
│  文档 | GitHub | Status | 隐私政策 | 联系我们            │
└──────────────────────────────────────────────────────────┘
```

### 关键组件

**1. Hero 组件**

```vue
<!-- components/landing/Hero.vue -->
<script setup lang="ts">
import { Terminal } from 'lucide-vue-next'

const codeSnippets = [
  {
    label: 'Claude Code',
    code: `export ANTHROPIC_BASE_URL="https://api.yourgateway.com"
export ANTHROPIC_AUTH_TOKEN="sk-your-token"
claude`,
  },
  {
    label: 'OpenAI Codex',
    code: `export OPENAI_BASE_URL="https://api.yourgateway.com/v1"
export OPENAI_API_KEY="sk-your-token"
codex --model gpt-5`,
  },
  {
    label: 'Gemini CLI',
    code: `export GOOGLE_GENAI_USE_GDC="true"
export GOOGLE_API_KEY="sk-your-token"
gemini-cli chat`,
  },
]

const activeTab = ref(0)
</script>

<template>
  <section class="relative overflow-hidden bg-slate-950">
    <!-- 背景网格 -->
    <div class="absolute inset-0 bg-[linear-gradient(to_right,#80808012_1px,transparent_1px),linear-gradient(to_bottom,#80808012_1px,transparent_1px)] bg-[size:24px_24px]" />

    <div class="relative mx-auto max-w-7xl px-6 py-24 sm:py-32 lg:px-8">
      <div class="mx-auto max-w-3xl text-center">
        <!-- 标签 -->
        <div class="mb-8 inline-flex items-center rounded-full bg-slate-900 px-4 py-1.5 text-sm">
          <span class="mr-2 h-2 w-2 rounded-full bg-green-500 animate-pulse" />
          开源 · 私有化 · 企业级
        </div>

        <!-- 主标题 -->
        <h1 class="text-5xl font-bold tracking-tight text-white sm:text-7xl">
          一个 API Key
          <span class="block mt-2 bg-gradient-to-r from-cyan-400 to-blue-500 bg-clip-text text-transparent">
            管理所有 AI 模型
          </span>
        </h1>

        <!-- 副标题 -->
        <p class="mt-6 text-lg leading-8 text-slate-400">
          统一接入 Claude、GPT、Gemini 等 40+ 模型
          <br />
          支持订阅分摊，降低 80% 成本
        </p>

        <!-- CTA 按钮 -->
        <div class="mt-10 flex items-center justify-center gap-x-6">
          <Button size="lg" class="h-12 px-8 text-base">
            立即开始
            <ArrowRight class="ml-2 h-4 w-4" />
          </Button>
          <Button variant="outline" size="lg" class="h-12 px-8 text-base">
            查看文档
          </Button>
        </div>

        <!-- 代码演示 -->
        <div class="mt-16">
          <div class="mx-auto max-w-2xl rounded-xl bg-slate-900/50 p-2 shadow-2xl backdrop-blur-sm">
            <div class="flex items-center gap-2 border-b border-slate-800 px-4 py-3">
              <div class="flex gap-1.5">
                <div class="h-3 w-3 rounded-full bg-red-500" />
                <div class="h-3 w-3 rounded-full bg-yellow-500" />
                <div class="h-3 w-3 rounded-full bg-green-500" />
              </div>
              <div class="ml-4 flex gap-4 text-sm text-slate-400">
                <button
                  v-for="(snippet, i) in codeSnippets"
                  :key="i"
                  @click="activeTab = i"
                  :class="activeTab === i ? 'text-white' : ''"
                >
                  {{ snippet.label }}
                </button>
              </div>
            </div>

            <div class="p-6">
              <pre class="overflow-x-auto text-sm text-slate-300"><code>{{ codeSnippets[activeTab].code }}</code></pre>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>
```

**2. Feature 卡片**

```vue
<!-- components/landing/FeatureCard.vue -->
<script setup lang="ts">
interface Props {
  icon: string
  title: string
  description: string
}

defineProps<Props>()
</script>

<template>
  <div class="group relative overflow-hidden rounded-2xl bg-slate-900/50 p-8 transition-all hover:bg-slate-900 hover:shadow-xl hover:shadow-cyan-500/10">
    <!-- 渐变背景 -->
    <div class="absolute inset-0 bg-gradient-to-br from-cyan-500/5 to-blue-500/5 opacity-0 transition-opacity group-hover:opacity-100" />

    <!-- 图标 -->
    <component :is="icon" class="relative h-12 w-12 text-cyan-400" />

    <!-- 标题 -->
    <h3 class="relative mt-4 text-xl font-semibold text-white">
      {{ title }}
    </h3>

    <!-- 描述 -->
    <p class="relative mt-2 text-slate-400">
      {{ description }}
    </p>

    <!-- 箭头 -->
    <ArrowRight class="relative mt-4 h-5 w-5 text-slate-500 transition-transform group-hover:translate-x-1 group-hover:text-cyan-400" />
  </div>
</template>
```

**3. Pricing 表格**

```vue
<!-- components/landing/Pricing.vue -->
<script setup lang="ts">
const plans = [
  {
    name: 'Free',
    price: '¥0',
    period: '永久免费',
    description: '适合个人试用',
    features: [
      '100K tokens/月',
      '1 个订阅',
      '基础日志',
      '社区支持',
    ],
    cta: '开始使用',
    highlighted: false,
  },
  {
    name: 'Pro',
    price: '¥0.002',
    period: '/1K tokens',
    description: '适合个人开发者',
    features: [
      '无限 tokens',
      '5 个订阅',
      '高级日志',
      '邮件支持',
      'API 访问',
    ],
    cta: '升级到 Pro',
    highlighted: true,
  },
  {
    name: 'Team',
    price: '自定义',
    period: '联系销售',
    description: '适合团队协作',
    features: [
      '无限 tokens',
      '无限订阅',
      '订阅分摊',
      '优先支持',
      '私有部署',
      'SLA 保证',
    ],
    cta: '联系销售',
    highlighted: false,
  },
]
</script>

<template>
  <section class="py-24 sm:py-32">
    <div class="mx-auto max-w-7xl px-6 lg:px-8">
      <div class="mx-auto max-w-2xl text-center">
        <h2 class="text-3xl font-bold tracking-tight text-white sm:text-4xl">
          简单透明的定价
        </h2>
        <p class="mt-4 text-lg text-slate-400">
          只为你使用的内容付费，无隐藏费用
        </p>
      </div>

      <div class="mx-auto mt-16 grid max-w-lg grid-cols-1 gap-8 lg:max-w-4xl lg:grid-cols-3">
        <PricingCard
          v-for="plan in plans"
          :key="plan.name"
          :plan="plan"
        />
      </div>
    </div>
  </section>
</template>
```

### 文档系统 (Docusaurus)

**结构**:

```
docs/
├── intro.md                    # 首页
├── quickstart/
│   ├── installation.md         # 安装指南
│   ├── first-request.md        # 第一次请求
│   └── configuration.md        # 配置说明
├── guides/
│   ├── subscriptions.md        # 订阅管理
│   ├── split-billing.md        # 分摊计费
│   ├── payment.md              # 充值支付
│   └── api-keys.md             # Token 管理
├── reference/
│   ├── api.md                  # API 参考
│   ├── models.md               # 支持的模型
│   └── pricing.md              # 定价详情
└── faq.md                      # 常见问题
```

**配置**:

```javascript
// docusaurus.config.js
module.exports = {
  title: 'Your Gateway Docs',
  tagline: 'Unified AI Gateway with Split Billing',
  url: 'https://docs.yourgateway.com',
  baseUrl: '/',

  themeConfig: {
    navbar: {
      title: 'Your Gateway',
      items: [
        {to: '/docs/intro', label: '文档', position: 'left'},
        {to: '/docs/guides/subscriptions', label: '使用指南', position: 'left'},
        {href: 'https://github.com/your/gateway', label: 'GitHub', position: 'right'},
      ],
    },
    footer: {
      style: 'dark',
      links: [
        {
          title: '文档',
          items: [
            {label: '快速开始', to: '/docs/quickstart/installation'},
            {label: '订阅管理', to: '/docs/guides/subscriptions'},
          ],
        },
        {
          title: '社区',
          items: [
            {label: 'GitHub', href: 'https://github.com/your/gateway'},
            {label: 'Discord', href: 'https://discord.gg/xxx'},
          ],
        },
      ],
    },
    prism: {
      theme: require('prism-react-renderer/themes/vsDark'),
      additionalLanguages: ['bash', 'python', 'javascript', 'go'],
    },
  },
  presets: [
    [
      '@docusaurus/preset-classic',
      {
        docs: {
          sidebarPath: require.resolve('./sidebars.js'),
          editUrl: 'https://github.com/your/gateway/edit/main/',
        },
        theme: {
          customCss: require.resolve('./src/css/custom.css'),
        },
      },
    ],
  ],
}
```

---

## 🚀 实施路线图

### 时间线总览

```
Week 1-2    Week 3-4    Week 5-8    Week 9-12    Week 13+
   │            │           │            │            │
   ▼            ▼           ▼            ▼            ▼
基础网关     产品落地页   订阅分摊     高级功能     优化迭代
```

### 详细排期

#### **Week 1: 基础设施搭建**

**目标**: 可部署的 New-API 环境

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| Docker Compose 编排 | 1天 | DevOps | docker-compose.yml |
| PostgreSQL 初始化脚本 | 0.5天 | Backend | init.sql |
| Nginx 反向代理配置 | 0.5天 | DevOps | nginx.conf |
| 健康检查端点 | 0.5天 | Backend | /health, /metrics |
| 部署文档 | 1天 | DevOps | README.md |

**验收**:
- ✅ `docker-compose up -d` 10 分钟内启动
- ✅ 访问 http://localhost:3000 看到 New-API 界面
- ✅ /health 返回 200

---

#### **Week 2: 核心网关测试**

**目标**: 验证格式转换功能

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| 添加测试 Token | 0.5天 | Backend | - |
| 格式转换测试 (OpenAI → Claude) | 1天 | QA | 测试报告 |
| 日志扩展 (订阅 ID 字段) | 1天 | Backend | PR |
| 错误处理优化 | 0.5天 | Backend | - |

**验收**:
- ✅ OpenAI SDK 能调用 Claude
- ✅ 日志记录包含 subscription_id
- ✅ 错误提示友好

---

#### **Week 3: 落地页框架**

**目标**: Nuxt 3 项目初始化

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| Nuxt 3 项目创建 | 0.5天 | Frontend | - |
| TailwindCSS + shadcn/ui 集成 | 0.5天 | Frontend | - |
| Hero 组件开发 | 1天 | Frontend | Hero.vue |
| Features 组件开发 | 1天 | Frontend | FeatureCard.vue |
| 响应式适配 | 1天 | Frontend | - |

**验收**:
- ✅ 本地 `npm run dev` 正常运行
- ✅ Hero 区域渲染正确
- ✅ 移动端无布局问题

---

#### **Week 4: 落地页完善**

**目标**: 完整的营销页面

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| Pricing 组件 | 1天 | Frontend | Pricing.vue |
| Config Generator | 1.5天 | Frontend | ConfigGenerator.vue |
| SEO 优化 | 0.5天 | Frontend | meta 标签 |
| 多语言 i18n | 1天 | Frontend | 中英文 |
| 性能优化 | 1天 | Frontend | Lighthouse 90+ |

**验收**:
- ✅ Lighthouse 性能评分 > 90
- ✅ 所有链接可点击
- ✅ 多语言切换正常

---

#### **Week 5: 订阅管理后端**

**目标**: 订阅 CRUD 功能

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| 数据库表设计 | 1天 | Backend | migration.sql |
| 订阅 CRUD API | 2天 | Backend | /api/subscriptions |
| OAuth 授权流程 (Claude) | 2天 | Backend | - |
| 单元测试 | 1天 | Backend | >80% 覆盖率 |

**验收**:
- ✅ 可以添加 Claude Pro 订阅
- ✅ OAuth 授权流程完整
- ✅ API 测试通过

---

#### **Week 6: 智能调度引擎**

**目标**: 订阅选择算法

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| 调度策略设计 | 1天 | Backend | 设计文档 |
| Sticky Session 实现 | 1天 | Backend | Redis 逻辑 |
| 负载均衡算法 | 1.5天 | Backend | - |
| 并发控制 | 1.5天 | Backend | - |
| 集成测试 | 1天 | QA | 测试报告 |

**验收**:
- ✅ 同一用户优先使用同一订阅
- ✅ 并发限制生效
- ✅ 降级策略正常

---

#### **Week 7: 精准计费系统**

**目标**: Token 级别计费

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| 模型定价数据库 | 0.5天 | Backend | - |
| 实时计费中间件 | 2天 | Backend | - |
| 账单生成任务 | 1.5天 | Backend | Cron Job |
| 分摊算法实现 | 2天 | Backend | - |
| 账单导出 (PDF/CSV) | 1天 | Backend | - |

**验收**:
- ✅ 每次请求准确计费
- ✅ 月度账单自动生成
- ✅ 分摊比例正确

---

#### **Week 8: 支付集成**

**目标**: 充值功能

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| Stripe 集成 | 2天 | Backend | - |
| 支付宝 / 微信集成 | 2天 | Backend | - |
| 余额充值逻辑 | 1天 | Backend | - |
| Webhook 处理 | 1天 | Backend | - |
| 前端支付页面 | 1天 | Frontend | Payment.vue |

**验收**:
- ✅ Stripe 支付流程完整
- ✅ Webhook 正确处理
- ✅ 余额实时更新

---

#### **Week 9: 邀请码系统**

**目标**: 增长工具

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| 邀请码生成 | 1天 | Backend | - |
| 邀请链接分享 | 1天 | Frontend | - |
| 奖励发放逻辑 | 1天 | Backend | - |
| 邀请数据统计 | 1天 | Frontend | Dashboard |

**验收**:
- ✅ 可以生成邀请码
- ✅ 奖励自动发放
- ✅ 统计数据准确

---

#### **Week 10: 监控告警**

**目标**: 可观测性

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| Prometheus 指标暴露 | 1天 | Backend | /metrics |
| Grafana 仪表板 | 1.5天 | DevOps | JSON 导出 |
| 告警规则配置 | 1天 | DevOps | alerting.yml |
| 日志聚合 (Loki) | 1.5天 | DevOps | - |

**验收**:
- ✅ Prometheus 抓取指标
- ✅ Grafana 仪表板美观
- ✅ 告警通知正常

---

#### **Week 11: 文档系统**

**目标**: 完整文档

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| Docusaurus 初始化 | 0.5天 | Docs | - |
| 快速开始文档 | 1天 | Docs | quickstart.md |
| API 文档 | 1.5天 | Docs | api.md |
| 部署文档 | 1天 | Docs | deployment.md |
| FAQ | 0.5天 | Docs | faq.md |

**验收**:
- ✅ 文档站点可访问
- ✅ 搜索功能正常
- ✅ 所有链接有效

---

#### **Week 12: 测试与优化**

**目标**: 生产就绪

| 任务 | 工作量 | 负责人 | 交付物 |
|------|--------|--------|--------|
| 端到端测试 | 2天 | QA | Playwright |
| 压力测试 | 1.5天 | QA | k6 |
| 安全审计 | 1.5天 | Security | - |
| 性能优化 | 1.5天 | Backend | - |
| Bug 修复 | 1.5天 | All | - |

**验收**:
- ✅ E2E 测试通过率 > 95%
- ✅ 支持 100 QPS
- ✅ 无高危漏洞

---

### 里程碑

| 里程碑 | 时间 | 标志 |
|--------|------|------|
| **MVP 发布** | Week 4 | 基础网关 + 落地页 |
| **Beta 测试** | Week 8 | 订阅分摊功能 |
| **正式发布** | Week 12 | 完整功能 |
| **v1.1** | Week 16 | 优化 + 新特性 |

---

## ⚠️ 风险控制

### 技术风险

| 风险 | 概率 | 影响 | 缓解措施 |
|------|------|------|---------|
| New-API 升级冲突 | 中 | 高 | 使用中间件隔离、不改动核心 |
| OAuth 授权失效 | 低 | 中 | 定期刷新 Token、告警 |
| 并发控制失效 | 中 | 高 | Redis 分布式锁、降级 |
| 数据库性能 | 中 | 中 | 索引优化、读写分离 |
| 支付安全问题 | 低 | 高 | 使用官方 SDK、验证签名 |

### 法律风险

| 风险 | 说明 | 应对 |
|------|------|------|
| **ToS 违反** | 订阅分摊可能违反厂商协议 | ✅ 免责声明、用户协议 |
| **数据合规** | 用户数据存储 | ✅ GDPR 合规、数据加密 |
| **支付合规** | 资金流转 | ✅ 使用持牌支付商 |
| **知识产权** | 开源协议 | ✅ AGPLv3 合规、保留版权 |

**免责声明模板**:

```
免责声明

本项目仅供技术学习和研究使用。使用本服务可能违反第三方服务
的用户协议，用户需自行承担所有风险。

对于因使用本项目导致的任何损失，包括但不限于账号封禁、服务
中断、法律纠纷等，项目开发者不承担任何责任。

请遵守相关法律法规和服务协议。
```

### 运营风险

| 风险 | 缓解 |
|------|------|
| 成本失控 | 设置预算上限、告警 |
| 恶意使用 | 速率限制、信用体系 |
| 客服压力 | 自助服务、FAQ、社区 |

---

## 💰 商业化路径

### 定价策略

**阶段一: 免费增值 (Freemium)**

```
Free Plan:
- 100K tokens/月
- 1 个订阅
- 基础日志
- 社区支持

Pro Plan:
- ¥0.002/1K tokens (无限制)
- 5 个订阅
- 高级日志
- 邮件支持
- API 访问

Team Plan:
- 订阅分摊功能
- 无限订阅
- 优先支持
- 私有部署支持
- SLA 保证
```

**阶段二: 企业版**

```
Enterprise:
- 私有化部署 (Docker 镜像)
- 定制开发
- 专属支持
- 培训服务
- SLA: 99.9%
```

### 收入预测

**保守估计** (第一年):

| 月份 | 用户数 | 付费率 | ARPU | 月收入 |
|------|--------|--------|------|--------|
| 1-3 | 100 | 2% | ¥50 | ¥100 |
| 4-6 | 500 | 3% | ¥80 | ¥1,200 |
| 7-9 | 2,000 | 5% | ¥100 | ¥10,000 |
| 10-12 | 5,000 | 8% | ¥150 | ¥60,000 |

**年收入**: 约 ¥70 万

### 增长策略

1. **内容营销**
   - 技术博客 (格式转换原理、分摊算法)
   - YouTube 教程
   - GitHub Trending 冲榜

2. **社区运营**
   - Discord 社区
   - 定期 AMA
   - 用户案例展示

3. **合作伙伴**
   - 与 AI 工具集成 (Cursor、Continue)
   - 云市场入驻 (AWS、阿里云)
   - 开源社区贡献

4. **SEO 优化**
   - 关键词: "AI gateway", "Claude API", "订阅分摊"
   - 技术文档 SEO
   - 外链建设

---

## 📊 成功指标

### 北极星指标

**月度活跃付费用户 (MAPU)**

### 关键指标

| 类别 | 指标 | 目标 |
|------|------|------|
| **产品** | 格式转换成功率 | > 99.9% |
| **产品** | API 响应时间 | P95 < 500ms |
| **产品** | 系统可用性 | > 99.5% |
| **增长** | 月新增用户 | > 20% MoM |
| **增长** | 付费转化率 | > 5% |
| **增长** | 留存率 (D30) | > 40% |
| **商业** | 月度收入 (MRR) | ¥10K (3 个月) |
| **商业** | 客单价 (ARPU) | > ¥100 |
| **商业** | 流失率 | < 5% MoM |

### 监控看板

**Grafana 仪表板**:

```
Row 1: 实时指标
- 当前在线用户
- QPS
- 错误率

Row 2: 业务指标
- 今日请求数
- 今日 Token 消耗
- 今日收入

Row 3: 增长指标
- 新增用户 (7 天)
- 付费转化率
- 留存率曲线

Row 4: 系统健康
- CPU / 内存 / 磁盘
- 数据库连接数
- Redis 命中率
```

---

## 🎯 总结

### 核心优势

1. **技术可靠性**: 基于 New-API 成熟方案，最小化风险
2. **产品差异化**: 订阅分摊是独特卖点
3. **部署灵活**: Docker 一键部署，支持私有化
4. **成本优势**: 开源免费，企业版付费

### 竞争壁垒

| 壁垒 | 说明 |
|------|------|
| **网络效应** | 订阅分摊越多，人均成本越低 |
| **数据积累** | 模型定价数据库、使用数据 |
| **社区** | 开源社区、文档、教程 |
| **集成深度** | 原生工具支持 |

### 下一步行动

1. **Week 1**: 搭建基础环境
2. **Week 2**: 验证核心功能
3. **Week 3-4**: 完成落地页
4. **Week 5-8**: 开发订阅分摊
5. **Week 9-12**: 测试优化，准备发布

---

**文档版本**: v1.0  
**最后更新**: 2025-04-26  
**下次审核**: 每两周更新一次

---

## 附录

### A. 技术选型对比

| 方案 | 优势 | 劣势 | 评分 |
|------|------|------|------|
| **New-API** | 功能完整、社区活跃 | 代码复杂 | ⭐⭐⭐⭐⭐ |
| **One-API** | 轻量 | 维护少 | ⭐⭐⭐ |
| **自研** | 完全控制 | 开发周期长 | ⭐⭐ |

### B. 参考资源

- [New-API GitHub](https://github.com/QuantumNous/new-api)
- [Sub2API GitHub](https://github.com/Wei-Shaw/sub2api)
- [Nbility 官网](https://nbility.dev/)
- [Claude API 文档](https://docs.anthropic.com/)
- [OpenAI API 文档](https://platform.openai.com/docs)

### C. 联系方式

- **项目负责人**: [Your Name]
- **技术讨论**: GitHub Discussions
- **商务合作**: business@yourgateway.com

---

**让我们一起构建最好的 AI Gateway!** 🚀
