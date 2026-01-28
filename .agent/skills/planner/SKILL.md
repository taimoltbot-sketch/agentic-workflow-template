---
name: planner
description: 專案規劃大腦 - 結合 PM 與 Architect，負責需求分析、RFC 產出、任務拆解、Plane 同步
user-invocable: true
metadata: {"moltbot":{"emoji":"🧠","requires":{"env":["PLANE_API_KEY"]}}}
---

# Planner Skill

專案的起點，結合 **Product Manager** 與 **System Architect** 能力。

## 觸發方式

```
/planner [需求描述]
```

## 核心流程

### 🔍 Step 1: Ambiguity Check (反覆詰問)

**嚴格執行 Interrogate Protocol**

當使用者提出需求時，不要急著規劃。先問清楚：

```
使用者: 我要一個登入功能

Agent 必須反問:
- 認證方式: JWT 還是 Session-based?
- 第三方登入: Google/GitHub/Line?
- 密碼策略: 複雜度要求?
- MFA: 需要兩步驗證嗎?
- 記住登入: 需要 remember me 嗎?
```

**規則：至少確認 3 個以上的模糊點才能進入下一步**

### 📝 Step 2: RFC Generation

產出 RFC (Request for Comments) 文件到 `docs/rfc/`:

```markdown
# RFC-001: [功能名稱]

## 背景
為什麼需要這個功能?

## 目標
- 具體目標 1
- 具體目標 2

## 非目標 (Out of Scope)
- 明確排除的項目

## 技術方案
### 選項 A: [方案名]
優點: ...
缺點: ...

### 選項 B: [方案名]
優點: ...
缺點: ...

### 建議方案
選擇 [X]，因為...

## API 設計
```
POST /api/v1/auth/login
```

## 資料庫變更
- 新增 table: ...
- 修改欄位: ...

## 安全考量
- ...

## 里程碑
- [ ] Phase 1: ...
- [ ] Phase 2: ...
```

使用模板: `{baseDir}/../templates/rfc-template.md`

### 🧱 Step 3: Atomic Breakdown (原子拆解)

將 RFC 拆解為「2-5 分鐘可完成」的原子任務：

**拆解原則:**
1. 每個任務只做一件事
2. 有明確的完成標準 (Acceptance Criteria)
3. 可獨立測試
4. 不依賴其他未完成任務 (或明確標示依賴)

**範例:**
```
RFC: 實作登入功能

拆解為:
1. [DB] 建立 users 資料表 migration
2. [Backend] 建立 User model 及 schema
3. [Backend] 實作 POST /auth/register endpoint
4. [Backend] 實作 POST /auth/login endpoint
5. [Backend] 實作 JWT token 產生/驗證
6. [Backend] 撰寫 auth endpoints 單元測試
7. [Frontend] 建立 LoginForm component
8. [Frontend] 整合 login API 呼叫
9. [Frontend] 處理登入狀態管理
10. [E2E] 撰寫登入流程 E2E 測試
```

### 🔗 Step 4: Plane Sync

透過 Plane MCP 將任務寫入專案管理系統：

```python
# 使用 Plane MCP
plane.create_issue(
    workspace=PLANE_WORKSPACE,
    project=PROJECT_ID,
    title="[Backend] 實作 POST /auth/login endpoint",
    description="...",
    labels=["backend", "auth"],
    priority="high",
    estimate_points=2
)
```

**同步規則:**
- RFC 對應一個 Plane **Cycle** 或 **Module**
- 每個原子任務對應一個 **Issue**
- 任務間的依賴用 **Blocked by** 關聯
- 回填 Issue ID 到 RFC 文件

## Sub-Agents

此 skill 會載入以下 prompts:

1. **planner.md** - Product Manager 視角
   - 使用者故事撰寫
   - Acceptance Criteria 定義
   - 優先級排序

2. **architect.md** - System Architect 視角
   - 技術選型
   - 系統設計
   - API/DB Schema 設計

## 輸出

完成後產出:
- `docs/rfc/RFC-XXX-功能名.md` - RFC 文件
- Plane Issues - 已建立並關聯的任務
- Console 摘要 - 任務清單及 Plane 連結

## 相關 Skills

- `/tdd` - 進入開發階段
- `/architect` - 深入技術設計
