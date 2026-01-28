---
name: init-workflow
description: 初始化 Agentic Workflow 環境 - 檢測依賴、安裝 MCP、啟動容器、配置 secrets
user-invocable: true
metadata: {"moltbot":{"emoji":"🛠️","requires":{"bins":["docker","git"]}}}
---

# Init Workflow Skill

初始化完整的 Agentic 開發環境。

## 觸發方式

```
/init-workflow
```

或執行腳本：
```bash
./scripts/init-agent.sh
```

## 執行步驟

### Step 1: 環境檢測

檢查以下依賴是否已安裝：

```bash
# 必要依賴
docker --version
docker compose version
git --version
node --version  # >= 22

# 可選依賴
python3 --version  # >= 3.11
uv --version       # Python 套件管理
```

如果缺少必要依賴，停止並提示使用者安裝。

### Step 2: MCP 安裝

安裝專案所需的 MCP servers：

```bash
# Plane MCP (專案管理)
npx -y @anthropic/mcp install plane-mcp

# GitHub MCP
npx -y @anthropic/mcp install github-mcp

# Filesystem MCP
npx -y @anthropic/mcp install filesystem-mcp
```

### Step 3: 容器啟動 (可選)

如果 `docker-compose.yml` 存在，啟動本地服務：

```bash
# 啟動 Plane (專案管理) + SigNoz (監控)
docker compose up -d

# 等待服務就緒
docker compose ps
```

### Step 4: Secrets 配置

互動式引導使用者配置：

1. 複製 `.env.example` 到 `.env`
2. 提示輸入：
   - `PLANE_API_KEY`: Plane 專案的 API Key
   - `GITHUB_TOKEN`: GitHub Personal Access Token (需要 repo, workflow 權限)
   - `PLANE_WORKSPACE`: Plane workspace slug

```bash
cp .env.example .env
# 編輯 .env 填入實際值
```

### Step 5: 驗證

確認所有服務正常：

```bash
# 測試 Plane 連線
curl -H "X-API-Key: $PLANE_API_KEY" $PLANE_API_URL/workspaces/

# 測試 GitHub 連線
gh auth status
```

## 輸出

初始化完成後，顯示：

```
✅ 環境檢測通過
✅ MCP 安裝完成
✅ 容器啟動完成 (如適用)
✅ Secrets 已配置

🚀 準備就緒！執行 /planner 開始規劃專案
```

## 故障排除

| 問題 | 解決方案 |
|------|----------|
| Docker 未安裝 | `brew install docker` 或 [Docker Desktop](https://docker.com) |
| Node 版本過舊 | `nvm install 22` |
| MCP 安裝失敗 | 檢查網路連線，或手動 `npm install -g @plane/mcp` |
