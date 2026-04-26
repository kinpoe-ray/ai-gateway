#!/bin/bash

# ============================================
# AI Gateway 一键安装脚本
# ============================================
# 支持: Ubuntu/Debian/CentOS
# 要求: Docker + Docker Compose
# ============================================

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查系统
check_system() {
    log_info "检查系统环境..."

    # 检查操作系统
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        log_info "检测到 Linux 系统"
    else
        log_error "不支持的操作系统: $OSTYPE"
        exit 1
    fi

    # 检查 Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker 未安装，请先安装 Docker"
        exit 1
    fi

    # 检查 Docker Compose
    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        log_error "Docker Compose 未安装，请先安装 Docker Compose"
        exit 1
    fi

    log_info "系统环境检查通过 ✓"
}

# 安装依赖
install_dependencies() {
    log_info "安装系统依赖..."

    if [[ -f /etc/debian_version ]]; then
        # Debian/Ubuntu
        sudo apt-get update
        sudo apt-get install -y curl git wget
    elif [[ -f /etc/redhat-release ]]; then
        # CentOS/RHEL
        sudo yum install -y curl git wget
    fi

    log_info "依赖安装完成 ✓"
}

# 生成密钥
generate_secrets() {
    log_info "生成安全密钥..."

    if [[ ! -f .env ]]; then
        cp .env.example .env

        # 生成随机密钥
        JWT_SECRET=$(openssl rand -hex 32)
        SESSION_SECRET=$(openssl rand -hex 32)
        TOTP_ENCRYPTION_KEY=$(openssl rand -hex 32)
        POSTGRES_PASSWORD=$(openssl rand -hex 32)

        # 更新 .env 文件
        sed -i "s/your_jwt_secret_here_generate_with_openssl_rand_hex_32/$JWT_SECRET/" .env
        sed -i "s/your_session_secret_here/$SESSION_SECRET/" .env
        sed -i "s/your_totp_key_here_generate_with_openssl_rand_hex_32/$TOTP_ENCRYPTION_KEY/" .env
        sed -i "s/your_secure_password_here/$POSTGRES_PASSWORD/" .env

        log_info "密钥生成完成 ✓"
        log_warn "请妥善保存 .env 文件中的密钥！"
    else
        log_warn ".env 文件已存在，跳过密钥生成"
    fi
}

# 初始化数据库
init_database() {
    log_info "初始化数据库..."

    # 启动 PostgreSQL
    docker-compose up -d postgres

    # 等待 PostgreSQL 就绪
    log_info "等待 PostgreSQL 启动..."
    sleep 10

    # 执行迁移脚本
    docker-compose exec -T postgres psql -U postgres -d ai_gateway < gateway-api/migrations/001_init.sql

    log_info "数据库初始化完成 ✓"
}

# 启动服务
start_services() {
    log_info "启动所有服务..."

    docker-compose up -d

    log_info "等待服务启动..."
    sleep 5

    # 检查服务状态
    docker-compose ps

    log_info "服务启动完成 ✓"
}

# 显示访问信息
show_info() {
    echo ""
    log_info "============================================"
    log_info "AI Gateway 安装完成！"
    log_info "============================================"
    echo ""
    log_info "访问地址："
    echo "  - 控制台: http://localhost:3000"
    echo "  - 落地页: http://localhost:5173"
    echo "  - Grafana: http://localhost:3001"
    echo ""
    log_info "默认账号："
    echo "  - 管理员: admin"
    echo "  - 密码: 查看 .env 文件"
    echo ""
    log_warn "请修改默认密码！"
    echo ""
    log_info "常用命令："
    echo "  - 查看日志: docker-compose logs -f"
    echo "  - 停止服务: docker-compose down"
    echo "  - 重启服务: docker-compose restart"
    echo ""
}

# 主函数
main() {
    echo ""
    log_info "AI Gateway 安装向导"
    log_info "============================================"
    echo ""

    # 检查系统
    check_system

    # 安装依赖
    install_dependencies

    # 生成密钥
    generate_secrets

    # 初始化数据库
    init_database

    # 启动服务
    start_services

    # 显示信息
    show_info
}

# 执行主函数
main
