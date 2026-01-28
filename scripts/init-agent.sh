#!/bin/bash
# =============================================================================
# Agentic Workflow - 初始化腳本
# =============================================================================

set -e

echo "🛠️  Agentic Workflow 初始化"
echo "=================================="

# 顏色定義
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

check_command() {
    if command -v "$1" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 已安裝: $($1 --version 2>&1 | head -n1)"
        return 0
    else
        echo -e "${RED}✗${NC} $1 未安裝"
        return 1
    fi
}

# Step 1: 環境檢測
echo ""
echo "📋 Step 1: 環境檢測"
echo "-------------------"

MISSING_DEPS=0

check_command "docker" || MISSING_DEPS=1
check_command "git" || MISSING_DEPS=1
check_command "node" || MISSING_DEPS=1

# 可選依賴
echo ""
echo "可選依賴:"
check_command "python3" || true
check_command "uv" || true

if [ $MISSING_DEPS -eq 1 ]; then
    echo ""
    echo -e "${RED}錯誤: 缺少必要依賴，請先安裝後再執行${NC}"
    exit 1
fi

# Step 2: 複製環境變數
echo ""
echo "📋 Step 2: 環境配置"
echo "-------------------"

if [ ! -f .env ]; then
    if [ -f .env.example ]; then
        cp .env.example .env
        echo -e "${GREEN}✓${NC} 已建立 .env (從 .env.example 複製)"
        echo -e "${YELLOW}⚠${NC} 請編輯 .env 填入實際的 API Keys"
    else
        echo -e "${YELLOW}⚠${NC} .env.example 不存在，跳過"
    fi
else
    echo -e "${GREEN}✓${NC} .env 已存在"
fi

# Step 3: MCP 安裝 (如果需要)
echo ""
echo "📋 Step 3: MCP 配置"
echo "-------------------"

if [ -f ".agent/config.json" ]; then
    echo -e "${GREEN}✓${NC} MCP 配置檔案存在"
    echo "  MCP servers 將在 Agent 啟動時自動載入"
else
    echo -e "${YELLOW}⚠${NC} .agent/config.json 不存在"
fi

# Step 4: Docker 容器 (可選)
echo ""
echo "📋 Step 4: Docker 服務"
echo "----------------------"

if [ -f "docker-compose.yml" ]; then
    echo "發現 docker-compose.yml"
    read -p "是否啟動 Docker 服務? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        docker compose up -d
        echo -e "${GREEN}✓${NC} Docker 服務已啟動"
        docker compose ps
    else
        echo "跳過 Docker 啟動"
    fi
else
    echo "無 docker-compose.yml，跳過"
fi

# Step 5: 完成
echo ""
echo "=================================="
echo -e "${GREEN}🚀 初始化完成！${NC}"
echo ""
echo "下一步:"
echo "  1. 編輯 .env 填入 API Keys"
echo "  2. 在 AI Agent 中執行 /planner 開始規劃"
echo ""
