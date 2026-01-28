# RFC-XXX: [功能名稱]

> 使用此模板建立新的 RFC 文件
> 將此檔案複製到 `docs/rfc/` 並命名為 `RFC-XXX-功能名.md`

## Status

- [ ] Draft
- [ ] Review
- [ ] Approved
- [ ] Implemented

**Author:** [你的名字]
**Created:** YYYY-MM-DD
**Updated:** YYYY-MM-DD

---

## 1. 背景 (Context)

### 問題描述
為什麼需要這個功能？目前的痛點是什麼？

### 相關資料
- 相關 Issue: #XXX
- 相關討論: [連結]

---

## 2. 目標 (Goals)

### 必須達成 (Must Have)
- [ ] 目標 1
- [ ] 目標 2

### 最好能有 (Should Have)
- [ ] 目標 3

### 明確排除 (Out of Scope)
- 不在此次範圍內的項目
- 未來可能做但現在不做的

---

## 3. 使用者故事 (User Stories)

### Story 1
**As a** [角色]
**I want** [功能]
**So that** [效益]

**Acceptance Criteria:**
- Given [前提條件]
- When [操作]
- Then [預期結果]

---

## 4. 技術方案 (Technical Design)

### 4.1 架構概覽

```
[在此放架構圖]
```

### 4.2 API 設計

#### Endpoint 1: [描述]
```
POST /api/v1/resource
Content-Type: application/json

Request:
{
  "field": "value"
}

Response (201):
{
  "id": "uuid",
  "field": "value",
  "created_at": "timestamp"
}

Response (400):
{
  "error": "validation_error",
  "message": "..."
}
```

### 4.3 資料庫變更

```sql
-- Migration: YYYYMMDD_description.sql

CREATE TABLE table_name (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    -- columns
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_table_column ON table_name(column);
```

### 4.4 方案比較

| 方案 | 優點 | 缺點 | 建議 |
|------|------|------|------|
| 方案 A | ... | ... | |
| 方案 B | ... | ... | ✅ |

**選擇方案 B，因為：**
- 理由 1
- 理由 2

---

## 5. 安全考量 (Security)

- [ ] 輸入驗證
- [ ] 認證要求
- [ ] 授權檢查
- [ ] 敏感資料處理
- [ ] Rate limiting

---

## 6. 效能考量 (Performance)

- 預期負載: X requests/second
- 快取策略: [描述]
- 資料庫索引: [列出]

---

## 7. 監控與觀測 (Observability)

- Logs: 需要記錄哪些事件
- Metrics: 需要追蹤哪些指標
- Alerts: 需要設定哪些警報

---

## 8. 實作計畫 (Implementation Plan)

### 里程碑

| Phase | 任務 | 預估時間 | 負責人 |
|-------|------|----------|--------|
| 1 | 資料庫 migration | 0.5h | |
| 2 | Backend API | 2h | |
| 3 | 單元測試 | 1h | |
| 4 | Frontend UI | 2h | |
| 5 | E2E 測試 | 1h | |

### 原子任務清單

- [ ] `[DB]` 建立 migration
- [ ] `[Backend]` 建立 model
- [ ] `[Backend]` 實作 endpoint
- [ ] `[Backend]` 撰寫測試
- [ ] `[Frontend]` 建立 component
- [ ] `[E2E]` 撰寫 E2E 測試

---

## 9. Rollout 計畫

### 部署策略
- [ ] Feature flag
- [ ] Gradual rollout
- [ ] Full release

### Rollback 計畫
如果發生問題：
1. ...
2. ...

---

## 10. 開放問題 (Open Questions)

- [ ] 問題 1: ...
- [ ] 問題 2: ...

---

## 變更紀錄 (Changelog)

| 日期 | 作者 | 變更內容 |
|------|------|----------|
| YYYY-MM-DD | | 初始版本 |
