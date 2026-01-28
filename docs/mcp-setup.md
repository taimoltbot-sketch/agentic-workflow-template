# MCP 配置指南

Model Context Protocol (MCP) 讓 Agent 能夠與外部服務互動。

## 使用的 MCP Servers

### 1. Plane MCP

專案管理整合，用於：
- 讀取任務詳情
- 建立新任務
- 更新任務狀態
- 同步開發進度

**配置：**
```json
{
  "name": "plane-mcp",
  "config": {
    "api_url": "http://localhost:8000/api/v1",
    "api_key": "your-plane-api-key",
    "workspace": "your-workspace-slug"
  }
}
```

**取得 API Key：**
1. 登入 Plane
2. 前往 Settings → API Tokens
3. 建立新的 token

### 2. GitHub MCP

GitHub 整合，用於：
- 讀取 PR 資訊
- 建立 PR comments
- 管理 Issues

**配置：**
```json
{
  "name": "github-mcp",
  "config": {
    "token": "your-github-token"
  }
}
```

**取得 Token：**
1. GitHub → Settings → Developer settings → Personal access tokens
2. 選擇 Fine-grained tokens
3. 授權以下權限：
   - `repo` (讀寫)
   - `workflow` (如果使用 Actions)

### 3. Filesystem MCP

檔案系統存取，用於：
- 讀取專案檔案
- 寫入生成的檔案
- 搜尋程式碼

**配置：**
```json
{
  "name": "filesystem-mcp",
  "config": {
    "allowed_paths": ["./"]
  }
}
```

## 安裝 MCP Servers

使用 MCP CLI：

```bash
# 安裝 MCP CLI
npm install -g @anthropic/mcp

# 安裝 Plane MCP
mcp install plane-mcp

# 安裝 GitHub MCP
mcp install github-mcp

# 安裝 Filesystem MCP
mcp install filesystem-mcp
```

## 配置檔案

MCP 配置在 `.agent/config.json`：

```json
{
  "mcp": {
    "servers": [
      {
        "name": "plane-mcp",
        "enabled": true,
        "config": {
          "api_url": "${PLANE_API_URL}",
          "api_key": "${PLANE_API_KEY}",
          "workspace": "${PLANE_WORKSPACE}"
        }
      }
    ]
  }
}
```

環境變數放在 `.env`：

```bash
PLANE_API_URL=http://localhost:8000/api/v1
PLANE_API_KEY=your-key-here
PLANE_WORKSPACE=my-workspace
```

## 驗證 MCP 連線

```bash
# 測試 Plane 連線
mcp test plane-mcp

# 列出所有可用的 MCP
mcp list
```

## 故障排除

### Plane MCP 連線失敗

1. 確認 Plane 服務已啟動
2. 確認 API URL 正確
3. 確認 API Key 有效

### GitHub MCP 權限不足

1. 檢查 token 權限
2. 確認 token 未過期
3. 確認 repo 存取權限

## 自訂 MCP

如果需要整合其他服務，可以開發自訂 MCP：

```typescript
// my-mcp-server.ts
import { Server } from "@modelcontextprotocol/sdk/server";

const server = new Server({
  name: "my-mcp",
  version: "1.0.0"
});

server.setRequestHandler("my-tool", async (request) => {
  // 處理請求
  return { result: "success" };
});

server.listen();
```

## 參考資源

- [MCP 官方文檔](https://modelcontextprotocol.io)
- [Plane API 文檔](https://docs.plane.so/api-reference)
- [GitHub REST API](https://docs.github.com/en/rest)
