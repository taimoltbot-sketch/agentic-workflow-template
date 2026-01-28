---
name: tdd
description: TDD 開發核心 - 執行 Red-Green-Refactor 循環，動態載入技術棧 skills，整合 Plane 任務
user-invocable: true
metadata: {"moltbot":{"emoji":"🔨","requires":{"env":["PLANE_API_KEY"]}}}
---

# TDD Skill

工程師的日常開發模式，嚴格遵循 **Test-Driven Development**。

## 觸發方式

```
/tdd [任務描述或 Plane Issue ID]
```

## 核心循環: Red-Green-Refactor

```
🔴 RED    → 寫一個會失敗的測試
    ↓
🟢 GREEN  → 寫最少的程式碼讓測試通過
    ↓
🔵 REFACTOR → 重構，保持測試通過
    ↓
💾 COMMIT → 提交變更
    ↓
🔁 REPEAT → 下一個測試案例
```

## 完整流程

### Step 1: Pick Task (從 Plane 讀取任務)

```
/tdd ISSUE-123
```

Agent 會：
1. 透過 Plane MCP 讀取任務詳情
2. 理解 Acceptance Criteria
3. 規劃測試案例

### Step 2: 動態載入 Context Skills

根據任務類型自動掛載對應的 patterns：

| 任務類型 | 載入的 Skills |
|----------|---------------|
| Backend API | `backend-patterns`, `fastapi-template` |
| Frontend UI | `frontend-patterns`, `react-patterns` |
| Database | `backend-patterns`, `sql-patterns` |
| E2E Test | `e2e-patterns`, `playwright` |

### Step 3: Red Phase (寫失敗測試)

**規則：**
- 先寫測試，再寫實作
- 測試要具體，不要模糊
- 一次只測一個行為

```python
# tests/test_auth.py
def test_login_with_valid_credentials():
    """應該回傳 JWT token 當帳密正確"""
    response = client.post("/auth/login", json={
        "email": "user@example.com",
        "password": "correct_password"
    })
    assert response.status_code == 200
    assert "access_token" in response.json()

def test_login_with_invalid_password():
    """應該回傳 401 當密碼錯誤"""
    response = client.post("/auth/login", json={
        "email": "user@example.com",
        "password": "wrong_password"
    })
    assert response.status_code == 401
```

**執行測試確認失敗：**
```bash
pytest tests/test_auth.py -v
# 預期: FAILED
```

### Step 4: Green Phase (讓測試通過)

**規則：**
- 寫最少的程式碼讓測試通過
- 不要過度設計
- 先求對，再求好

```python
# app/api/auth.py
@router.post("/login")
async def login(credentials: LoginRequest):
    user = await get_user_by_email(credentials.email)
    if not user or not verify_password(credentials.password, user.hashed_password):
        raise HTTPException(status_code=401, detail="Invalid credentials")
    
    token = create_access_token(user.id)
    return {"access_token": token}
```

**執行測試確認通過：**
```bash
pytest tests/test_auth.py -v
# 預期: PASSED
```

### Step 5: Refactor Phase (重構)

**規則：**
- 測試必須保持通過
- 消除重複程式碼
- 改善可讀性
- 不增加新功能

**常見重構：**
- 抽取共用函式
- 改善命名
- 簡化條件判斷
- 加入 type hints

### Step 6: Commit (提交)

使用 Conventional Commits 格式：

```bash
git add -A
git commit -m "feat(auth): implement login endpoint

- Add POST /auth/login endpoint
- Return JWT token on success
- Return 401 on invalid credentials

Closes: ISSUE-123"
```

### Step 7: Push & PR

```bash
git push origin feature/auth-login
# 建立 PR 觸發 CI Review
```

## 測試覆蓋率要求

- **最低要求:** 80% coverage
- **目標:** 90%+ coverage

```bash
pytest --cov=app --cov-report=html
```

## Plane 狀態同步

| 開發階段 | Plane 狀態 |
|----------|------------|
| 開始任務 | `In Progress` |
| PR 建立 | `In Review` |
| PR 合併 | `Done` |
| 需要修改 | `In Progress` |

## 相關 Skills

- `/planner` - 回到規劃階段
- `/code-review` - 本地跑 Review
- `/refactor-clean` - 深度重構
- `/build-fix` - 修復建置錯誤
