---
name: doc-updater
description: 文檔同步 - 當程式碼變更時，自動檢查並更新 API 文檔、RFC、README
user-invocable: true
metadata: {"moltbot":{"emoji":"📝"}}
---

# Doc Updater Skill

確保文檔與程式碼保持同步。

## 觸發方式

```
/doc-updater [檔案或目錄]
```

## 功能

### 1. API 文檔同步

檢查 API endpoints 與文檔是否一致：

```
📝 API Documentation Check

Endpoint                | Code | Docs | Status
------------------------|------|------|--------
GET /api/v1/users       | ✅   | ✅   | ✅ Synced
POST /api/v1/users      | ✅   | ✅   | ✅ Synced
DELETE /api/v1/users/:id| ✅   | ❌   | ⚠️ Missing in docs
GET /api/v1/orders      | ✅   | ⚠️   | ⚠️ Outdated

Actions:
1. 新增 DELETE /api/v1/users/:id 到文檔
2. 更新 GET /api/v1/orders 的 response schema
```

### 2. RFC 狀態更新

追蹤 RFC 實作進度：

```
📋 RFC Implementation Status

RFC-001: User Authentication
├── [x] POST /auth/login (merged: #123)
├── [x] POST /auth/register (merged: #124)
├── [ ] POST /auth/forgot-password (in progress: #130)
└── [ ] POST /auth/reset-password (not started)

Progress: 50% (2/4 tasks completed)

Action: Update RFC-001 status to "In Progress"
```

### 3. README 更新

檢查 README 是否需要更新：

- [ ] 安裝步驟是否過時？
- [ ] 環境變數清單是否完整？
- [ ] 使用範例是否正確？

### 4. 變更日誌

自動產生 CHANGELOG 條目：

```markdown
## [Unreleased]

### Added
- User authentication endpoints (#123, #124)
- Rate limiting on login endpoint (#125)

### Changed
- Updated user response schema (#126)

### Fixed
- Fixed password validation (#127)
```

## 文檔模板

### API Endpoint 文檔

```markdown
## POST /api/v1/users

建立新使用者

### Request

```json
{
  "email": "user@example.com",
  "name": "John Doe",
  "password": "securepassword123"
}
```

### Response

**201 Created**
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "name": "John Doe",
  "created_at": "2024-01-15T10:30:00Z"
}
```

**400 Bad Request**
```json
{
  "error": "validation_error",
  "details": [
    {"field": "email", "message": "Invalid email format"}
  ]
}
```

### Example

```bash
curl -X POST https://api.example.com/api/v1/users \
  -H "Content-Type: application/json" \
  -d '{"email": "user@example.com", "name": "John", "password": "pass123"}'
```
```

## 自動化

### OpenAPI 產生

```bash
# FastAPI 自動產生 OpenAPI spec
curl http://localhost:8000/openapi.json > docs/api/openapi.json
```

### 型別文檔

```bash
# 產生 TypeScript 型別文檔
typedoc --out docs/types src/
```

## 驗證

執行後驗證：

1. **連結檢查** - 確認所有文檔連結有效
2. **範例測試** - 確認程式碼範例可執行
3. **格式檢查** - 確認 Markdown 格式正確

```bash
# 連結檢查
markdown-link-check docs/**/*.md

# 格式檢查
markdownlint docs/
```

## 相關 Skills

- `/planner` - RFC 規劃
- `/code-review` - 程式碼與文檔一致性檢查
