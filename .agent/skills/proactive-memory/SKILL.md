---
name: proactive-memory
description: 主動式記憶系統 - 24/7 背景運作，預測使用者意圖，自動準備 context，減少 token 成本
user-invocable: true
metadata: {"moltbot":{"emoji":"🧠"}}
---

# Proactive Memory Skill

讓 Agent 從被動回應變成主動預測，持續學習使用者意圖。

## 核心概念

傳統 Agent 是**反應式**：使用者問 → Agent 答。

Proactive Memory 是**主動式**：
- 持續觀察使用者行為
- 預測下一步需求
- 提前準備相關 context
- 減少冗餘 LLM 呼叫

```
┌─────────────────────────────────────────────────┐
│  1. USER INITIAL QUERY                          │
│  └─ 使用者輸入、context、觸發事件              │
└─────────────────────────────────────────────────┘
                      ↓
    ┌─────────────────────────────────────────────────┐
    │  2. AGENT PLANNING / ACTIONS                    │
    │  └─ 分析請求、執行任務                          │
    │     從記憶中檢索相關 context                    │
    └─────────────────────────────────────────────────┘
                          ↓
    ┌─────────────────────────────────────────────────┐
    │  3. MEMORIZE & UPDATE TODOLIST                  │
    │  └─ 儲存新的 insights、facts、偏好              │
    │     根據進度更新任務清單                        │
    └─────────────────────────────────────────────────┘
                          ↓
    ┌─────────────────────────────────────────────────┐
    │  4. PREDICT USER INTENT                         │
    │  └─ 預測下一步需求                              │
    │     主動準備相關 context                        │
    └─────────────────────────────────────────────────┘
                          ↓
    ┌─────────────────────────────────────────────────┐
    │  5. LOOP (2 → 4)                                │
    │  └─ 持續迭代直到任務完成                        │
    │     Agent-driven 主動工作流                     │
    └─────────────────────────────────────────────────┘
```

## 三層記憶架構

```
┌─────────────────────────────────────────┐
│            Category Layer               │  ← 高層摘要
│  (專案、主題、領域)                      │
├─────────────────────────────────────────┤
│              Item Layer                 │  ← 具體事實
│  (決策、偏好、學到的東西)                │
├─────────────────────────────────────────┤
│            Resource Layer               │  ← 原始資料
│  (對話、文件、程式碼)                    │
└─────────────────────────────────────────┘
```

| Layer | 反應式用途 | 主動式用途 |
|-------|-----------|-----------|
| **Resource** | 直接存取原始資料 | 背景監控新模式 |
| **Item** | 精確的事實檢索 | 從互動中即時提取 |
| **Category** | 摘要級概覽 | 自動組裝預測 context |

## 使用場景

### 1. 開發流程記憶

```python
# Agent 觀察到的開發模式：
- 每次開新 feature 都先建 branch
- 習慣先寫測試再寫實作
- 偏好用 uv 而非 pip
- 常用的 commit message 格式

# 主動行為：
Agent: "我注意到你開始做新的 auth 功能。
        根據你的習慣，我已經：
        1. 建立了 feature/auth-login branch
        2. 準備了測試檔案結構
        3. 載入了相關的 backend-patterns
        
        要開始 TDD 嗎？"
```

### 2. 專案 Context 記憶

```python
# Agent 記住的專案資訊：
- 技術棧：FastAPI + PostgreSQL + Redis
- 團隊慣例：PR 需要 2 人 approve
- 常見問題：Redis 連線偶爾超時
- 待辦事項：重構 user service

# 主動行為：
Agent: "你上次提到要重構 user service，
        現在 auth 功能完成了，要開始嗎？
        我已經分析了現有的程式碼，
        發現 3 個可以優化的地方。"
```

### 3. 錯誤解決記憶

```python
# Agent 記住的解決方案：
- ImportError: xxx → 需要 uv add xxx
- Connection refused → 檢查 Docker 是否啟動
- 401 Unauthorized → Token 過期，重新登入

# 主動行為：
# 看到相似錯誤時，直接提供解決方案
Agent: "這個 ImportError 我們上週遇過，
        解決方法是 `uv add pydantic-settings`。
        要我直接執行嗎？"
```

## 實作方式

### 記憶儲存

**位置：** `.agent/memory/`

```
.agent/memory/
├── config.json           # 記憶配置
├── categories/           # 分類摘要
│   ├── projects.json
│   ├── preferences.json
│   └── solutions.json
├── items/                # 具體記憶
│   ├── 2024-01-15/
│   │   ├── decision-001.json
│   │   └── learning-002.json
│   └── 2024-01-16/
└── resources/            # 原始資料參照
    └── index.json
```

### 記憶項目格式

```json
// items/2024-01-15/decision-001.json
{
  "id": "decision-001",
  "type": "decision",
  "timestamp": "2024-01-15T10:30:00Z",
  "category": "architecture",
  "content": "選擇 FastAPI 而非 Flask，因為需要 async 支援",
  "context": {
    "project": "docbrain",
    "related_files": ["app/main.py"]
  },
  "confidence": 0.9,
  "last_accessed": "2024-01-20T15:00:00Z"
}
```

### 主動 Context 載入

```python
# 當開始新任務時，自動載入相關記憶
async def prepare_context(task: str) -> Context:
    # 1. 從 task 描述提取關鍵字
    keywords = extract_keywords(task)
    
    # 2. 搜尋相關記憶
    relevant_memories = await memory.search(
        keywords=keywords,
        categories=["decisions", "preferences", "solutions"],
        limit=10
    )
    
    # 3. 組裝 context
    return Context(
        memories=relevant_memories,
        recent_items=await memory.get_recent(days=7),
        active_todos=await memory.get_todos()
    )
```

## Token 成本優化

### 傳統方式（昂貴）

```
每次對話都傳送完整 context
→ 大量重複的 token
→ 成本高
```

### Proactive Memory（省成本）

```
1. 記憶儲存在本地
2. 只載入相關的記憶
3. 摘要層減少 token
4. 快取常用 context

→ Token 使用減少 60-80%
```

## 配置

```json
// .agent/memory/config.json
{
  "version": "1.0",
  "storage": {
    "type": "local",  // local | postgres | redis
    "path": ".agent/memory"
  },
  "retention": {
    "resource_days": 30,
    "item_days": 90,
    "category_days": 365
  },
  "prediction": {
    "enabled": true,
    "confidence_threshold": 0.7
  },
  "categories": {
    "auto_create": true,
    "max_items_per_category": 100
  }
}
```

## 整合 Continuous Learning

Proactive Memory 與 Continuous Learning 互補：

| 系統 | 關注點 | 產出 |
|------|--------|------|
| Continuous Learning | 行為模式 | Instincts (怎麼做) |
| Proactive Memory | 知識和 context | Memories (知道什麼) |

```
Continuous Learning: "使用者喜歡用 functional style"
Proactive Memory: "這個專案用 FastAPI，上次的決策是..."

兩者結合 = 更聰明的 Agent
```

## 隱私考量

- 所有記憶儲存在**本地**
- 敏感資訊可標記為 `private`
- 支援選擇性遺忘 (`/memory forget <id>`)
- 匯出時自動過濾敏感資料

## 相關 Skills

- `/learn` - Continuous Learning (行為學習)
- `/planner` - 使用記憶中的 context 規劃
- `/tdd` - 開發時記錄決策和學習
