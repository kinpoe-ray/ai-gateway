#!/bin/bash

# ============================================
# AI Gateway 更新脚本
# ============================================
# 功能: 更新服务、更新 submodule、数据库迁移
# ============================================

set -e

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

# 1. 备份当前版本
log_info "备份当前版本..."
./scripts/backup.sh

# 2. 更新 Git 仓库
log_info "更新代码..."
git pull origin main

# 3. 更新 Submodule
log_info "更新第三方服务..."
git submodule update --remote --merge

# 4. 更新依赖
if [ -d "landing-page" ]; then
    log_info "更新落地页依赖..."
    cd landing-page
    npm install
    cd ..
fi

# 5. 数据库迁移
log_info "执行数据库迁移..."
# TODO: 实现迁移逻辑
# docker-compose exec postgres psql -U postgres -d ai_gateway -f gateway-api/migrations/002_xxx.sql

# 6. 重建并启动服务
log_info "重建 Docker 镜像..."
docker-compose build

log_info "重启服务..."
docker-compose down
docker-compose up -d

# 7. 等待服务就绪
log_info "等待服务启动..."
sleep 10

# 8. 健康检查
log_info "执行健康检查..."
if curl -f http://localhost:3000/api/status > /dev/null 2>&1; then
    log_info "服务健康检查通过 ✓"
else
    log_error "服务健康检查失败，请查看日志"
    exit 1
fi

log_info "更新完成！"
