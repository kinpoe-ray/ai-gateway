#!/bin/bash

# ============================================
# AI Gateway 备份脚本
# ============================================
# 功能: 备份数据库、配置文件、用户数据
# ============================================

set -e

# 配置
BACKUP_DIR="./backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="ai_gateway_${DATE}"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# 创建备份目录
mkdir -p ${BACKUP_DIR}

log_info "开始备份 AI Gateway..."
log_info "备份名称: ${BACKUP_NAME}"

# 1. 备份数据库
log_info "备份数据库..."
docker-compose exec -T postgres pg_dump -U postgres ai_gateway > ${BACKUP_DIR}/${BACKUP_NAME}_database.sql

# 2. 备份配置文件
log_info "备份配置文件..."
mkdir -p ${BACKUP_DIR}/${BACKUP_NAME}
cp .env ${BACKUP_DIR}/${BACKUS_NAME}/.env
cp docker-compose.yml ${BACKUP_DIR}/${BACKUP_NAME}/

# 3. 备份用户数据
log_info "备份用户数据..."
tar -czf ${BACKUP_DIR}/${BACKUP_NAME}_data.tar.gz ./data

# 4. 压缩备份
log_info "压缩备份..."
tar -czf ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz ${BACKUP_DIR}/${BACKUP_NAME}*

# 5. 清理临时文件
rm -rf ${BACKUP_DIR}/${BACKUP_NAME}
rm ${BACKUP_DIR}/${BACKUP_NAME}_database.sql
rm ${BACKUP_DIR}/${BACKUP_NAME}_data.tar.gz

# 6. 删除 7 天前的备份
log_info "清理旧备份..."
find ${BACKUP_DIR} -name "ai_gateway_*.tar.gz" -mtime +7 -delete

log_info "备份完成: ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz"

# 显示备份大小
SIZE=$(du -h ${BACKUP_DIR}/${BACKUP_NAME}.tar.gz | cut -f1)
log_info "备份大小: ${SIZE}"
