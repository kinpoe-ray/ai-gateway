-- ============================================
-- AI Gateway Database Schema
-- ============================================
-- 作者: AI Gateway Team
-- 版本: 1.0.0
-- 说明: 扩展 New-API 数据库，添加订阅分摊功能
-- ============================================

-- ============================================
-- 1. 订阅管理表
-- ============================================

-- 订阅表（存储 Claude Pro、GPT Plus 等订阅信息）
CREATE TABLE IF NOT EXISTS subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID NOT NULL,  -- 引用 new-api 的 users 表

    -- 订阅信息
    provider VARCHAR(50) NOT NULL,  -- 'anthropic', 'openai', 'google'
    account_type VARCHAR(50),  -- 'claude-pro', 'gpt-plus', 'gemini-advanced'

    -- 认证信息（加密存储）
    auth_method VARCHAR(20) NOT NULL,  -- 'oauth', 'api_key'
    credentials JSONB NOT NULL,  -- OAuth token 或 API Key

    -- 额度管理
    monthly_quota INTEGER,  -- 月度额度（tokens）
    quota_reset_day INTEGER DEFAULT 1,  -- 每月重置日
    max_concurrent_requests INTEGER DEFAULT 5,  -- 最大并发请求数

    -- 状态
    is_active BOOLEAN DEFAULT true,
    last_health_check TIMESTAMP,
    health_status VARCHAR(20) DEFAULT 'unknown',  -- 'healthy', 'error', 'unknown'

    -- 时间戳
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),

    -- 约束
    CONSTRAINT subscriptions_owner_id_fkey FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 索引
CREATE INDEX idx_subscriptions_owner_id ON subscriptions(owner_id);
CREATE INDEX idx_subscriptions_provider ON subscriptions(provider);
CREATE INDEX idx_subscriptions_is_active ON subscriptions(is_active);

-- ============================================
-- 2. 订阅成员表（拼车功能）
-- ============================================

CREATE TABLE IF NOT EXISTS subscription_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID NOT NULL,
    user_id UUID NOT NULL,

    -- 分摊配置
    share_percentage DECIMAL(5, 2) NOT NULL DEFAULT 50.00,  -- 分摊比例 (0-100)
    monthly_quota_limit INTEGER,  -- 个人月度限额（可选）

    -- 使用统计
    used_this_month INTEGER DEFAULT 0,
    last_used_at TIMESTAMP,

    -- 时间戳
    joined_at TIMESTAMP DEFAULT NOW(),

    -- 约束
    CONSTRAINT subscription_members_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES subscriptions(id) ON DELETE CASCADE,
    CONSTRAINT subscription_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT subscription_members_unique UNIQUE(subscription_id, user_id)
);

-- 索引
CREATE INDEX idx_subscription_members_subscription_id ON subscription_members(subscription_id);
CREATE INDEX idx_subscription_members_user_id ON subscription_members(user_id);

-- ============================================
-- 3. Token 使用日志表
-- ============================================

CREATE TABLE IF NOT EXISTS token_usage_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID,
    user_id UUID NOT NULL,

    -- 请求信息
    model_name VARCHAR(100) NOT NULL,
    request_type VARCHAR(20) NOT NULL,  -- 'chat', 'completion', 'embedding'

    -- Token 消耗
    input_tokens INTEGER NOT NULL DEFAULT 0,
    output_tokens INTEGER NOT NULL DEFAULT 0,
    cache_read_tokens INTEGER NOT NULL DEFAULT 0,
    total_tokens INTEGER GENERATED ALWAYS AS (input_tokens + output_tokens + cache_read_tokens) STORED,

    -- 成本计算
    cost_calculated DECIMAL(10, 6) NOT NULL DEFAULT 0.000000,
    currency VARCHAR(3) DEFAULT 'USD',

    -- 时间戳
    request_timestamp TIMESTAMP DEFAULT NOW(),

    -- 元数据（可选）
    metadata JSONB,  -- 存储请求详情、错误信息等

    -- 约束
    CONSTRAINT token_usage_logs_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES subscriptions(id) ON DELETE SET NULL,
    CONSTRAINT token_usage_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 索引
CREATE INDEX idx_token_usage_logs_subscription_id ON token_usage_logs(subscription_id);
CREATE INDEX idx_token_usage_logs_user_id ON token_usage_logs(user_id);
CREATE INDEX idx_token_usage_logs_request_timestamp ON token_usage_logs(request_timestamp);
CREATE INDEX idx_token_usage_logs_model_name ON token_usage_logs(model_name);

-- ============================================
-- 4. 分摊账单表
-- ============================================

CREATE TABLE IF NOT EXISTS split_bills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID NOT NULL,
    billing_period DATE NOT NULL,  -- 2025-04-01

    -- 账单信息
    total_cost DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    currency VARCHAR(3) DEFAULT 'CNY',
    total_tokens INTEGER NOT NULL DEFAULT 0,

    -- 状态
    status VARCHAR(20) DEFAULT 'pending',  -- 'pending', 'paid', 'overdue'

    -- 时间戳
    created_at TIMESTAMP DEFAULT NOW(),
    paid_at TIMESTAMP,

    -- 约束
    CONSTRAINT split_bills_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES subscriptions(id) ON DELETE CASCADE,
    CONSTRAINT split_bills_unique UNIQUE(subscription_id, billing_period)
);

-- 索引
CREATE INDEX idx_split_bills_subscription_id ON split_bills(subscription_id);
CREATE INDEX idx_split_bills_billing_period ON split_bills(billing_period);
CREATE INDEX idx_split_bills_status ON split_bills(status);

-- ============================================
-- 5. 账单明细表
-- ============================================

CREATE TABLE IF NOT EXISTS split_bill_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bill_id UUID NOT NULL,
    user_id UUID NOT NULL,

    -- 分摊信息
    share_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    usage_tokens INTEGER NOT NULL DEFAULT 0,
    usage_percentage DECIMAL(5, 2) NOT NULL DEFAULT 0.00,

    -- 状态
    is_paid BOOLEAN DEFAULT false,
    paid_at TIMESTAMP,

    -- 约束
    CONSTRAINT split_bill_items_bill_id_fkey FOREIGN KEY (bill_id) REFERENCES split_bills(id) ON DELETE CASCADE,
    CONSTRAINT split_bill_items_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 索引
CREATE INDEX idx_split_bill_items_bill_id ON split_bill_items(bill_id);
CREATE INDEX idx_split_bill_items_user_id ON split_bill_items(user_id);

-- ============================================
-- 6. 模型定价表
-- ============================================

CREATE TABLE IF NOT EXISTS model_pricing (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    model_name VARCHAR(100) NOT NULL UNIQUE,

    -- 定价信息（每 1K tokens 的价格，单位：美元）
    input_price DECIMAL(10, 6) NOT NULL DEFAULT 0.000000,
    output_price DECIMAL(10, 6) NOT NULL DEFAULT 0.000000,
    cache_read_price DECIMAL(10, 6) DEFAULT 0.000000,

    -- 元数据
    provider VARCHAR(50),
    currency VARCHAR(3) DEFAULT 'USD',
    effective_date DATE DEFAULT CURRENT_DATE,

    -- 时间戳
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_model_pricing_model_name ON model_pricing(model_name);

-- 插入默认定价（示例）
INSERT INTO model_pricing (model_name, provider, input_price, output_price) VALUES
('claude-3-5-sonnet-20241022', 'anthropic', 0.003000, 0.015000),
('claude-3-opus-20240229', 'anthropic', 0.015000, 0.075000),
('gpt-4o', 'openai', 0.002500, 0.010000),
('gpt-4o-mini', 'openai', 0.000150, 0.000600),
('gemini-2.5-flash', 'google', 0.000075, 0.000300)
ON CONFLICT (model_name) DO NOTHING;

-- ============================================
-- 7. 更新触发器
-- ============================================

-- 订阅表 updated_at 自动更新
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_subscriptions_updated_at
    BEFORE UPDATE ON subscriptions
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 8. 视图
-- ============================================

-- 订阅使用统计视图
CREATE OR REPLACE VIEW subscription_usage_stats AS
SELECT
    s.id AS subscription_id,
    s.provider,
    s.account_type,
    COUNT(DISTINCT sm.user_id) AS member_count,
    SUM(tul.total_tokens) AS total_tokens_used,
    SUM(tul.cost_calculated) AS total_cost,
    MAX(tul.request_timestamp) AS last_used_at
FROM subscriptions s
LEFT JOIN subscription_members sm ON s.id = sm.subscription_id
LEFT JOIN token_usage_logs tul ON s.id = tul.subscription_id
    AND tul.request_timestamp >= date_trunc('month', CURRENT_DATE)
GROUP BY s.id, s.provider, s.account_type;

-- ============================================
-- 9. 注释
-- ============================================

COMMENT ON TABLE subscriptions IS 'AI 服务订阅信息表（Claude Pro、GPT Plus 等）';
COMMENT ON TABLE subscription_members IS '订阅成员表（拼车功能）';
COMMENT ON TABLE token_usage_logs IS 'Token 使用日志表';
COMMENT ON TABLE split_bills IS '分摊账单表';
COMMENT ON TABLE split_bill_items IS '账单明细表';
COMMENT ON TABLE model_pricing IS '模型定价表';

COMMENT ON COLUMN subscriptions.credentials IS 'OAuth token 或 API Key，应加密存储';
COMMENT ON COLUMN subscription_members.share_percentage IS '分摊比例（0-100）';
COMMENT ON COLUMN token_usage_logs.cost_calculated IS '本次请求的成本（美元）';
COMMENT ON COLUMN split_bills.billing_period IS '账单周期（每月 1 日）';

-- ============================================
-- 10. 完成
-- ============================================

-- 输出成功信息
DO $$
BEGIN
    RAISE NOTICE '============================================';
    RAISE NOTICE 'AI Gateway 数据库初始化完成！';
    RAISE NOTICE '============================================';
    RAISE NOTICE '已创建表：';
    RAISE NOTICE '  - subscriptions (订阅表)';
    RAISE NOTICE '  - subscription_members (订阅成员)';
    RAISE NOTICE '  - token_usage_logs (使用日志)';
    RAISE NOTICE '  - split_bills (账单)';
    RAISE NOTICE '  - split_bill_items (账单明细)';
    RAISE NOTICE '  - model_pricing (模型定价)';
    RAISE NOTICE '============================================';
END $$;
