---
name: tdd
description: TDD 開發核心 - Red-Green-Refactor 循環 + Verification Loop，動態載入技術棧 skills，整合 Plane 任務
user-invocable: true
metadata: {"moltbot":{"emoji":"🔨","requires":{"env":["PLANE_API_KEY"]}}}
---

# TDD Skill

工程師的日常開發模式，嚴格遵循 **Test-Driven Development** + **Verification Loop**。

## 觸發方式

```
/tdd [任務描述或 Plane Issue ID]
```

## 核心循環: Red-Green-Refactor-Verify

```
🔴 RED      → 寫一個會失敗的測試
    ↓
🟢 GREEN    → 寫最少的程式碼讓測試通過
    ↓
🔵 REFACTOR → 重構，保持測試通過
    ↓
✅ VERIFY   → 執行 Verification Loop (6 階段)
    ↓
💾 COMMIT   → 提交變更
    ↓
🔁 REPEAT   → 下一個測試案例
```

## 完整流程

### Step 1: Pick Task (從 Plane 讀取任務)

```
/tdd ISSUE-123
```

Agent 會：
1. 透過 Plane MCP 讀取任務詳情
2. 理解 Acceptance Criteria
3. 規劃測試案例 (User Journeys → Test Cases)

**User Journey 格式：**
```
As a [role], I want to [action], so that [benefit]

Example:
As a user, I want to login with email/password,
so that I can access my protected resources.
```

### Step 2: 動態載入 Context Skills

根據任務類型自動掛載對應的 patterns：

| 任務類型 | 載入的 Skills |
|----------|---------------|
| Backend API | `backend-patterns`, `postgres-patterns` |
| Frontend UI | `frontend-patterns`, `react-patterns` |
| Database | `backend-patterns`, `database-optimizer` |
| E2E Test | `e2e-patterns`, `playwright` |

### Step 3: Red Phase (寫失敗測試)

**規則：**
- 先寫測試，再寫實作
- 測試要具體，不要模糊
- 一次只測一個行為
- 測試名稱要描述預期行為

```python
# tests/test_auth.py
import pytest
from httpx import AsyncClient

@pytest.mark.asyncio
class TestAuthLogin:
    async def test_returns_jwt_when_credentials_valid(self, client: AsyncClient):
        """應該回傳 JWT token 當帳密正確"""
        response = await client.post("/auth/login", json={
            "email": "user@example.com",
            "password": "correct_password"
        })
        assert response.status_code == 200
        assert "access_token" in response.json()
        assert response.json()["token_type"] == "bearer"

    async def test_returns_401_when_password_invalid(self, client: AsyncClient):
        """應該回傳 401 當密碼錯誤"""
        response = await client.post("/auth/login", json={
            "email": "user@example.com",
            "password": "wrong_password"
        })
        assert response.status_code == 401
        assert "Invalid credentials" in response.json()["detail"]

    async def test_returns_401_when_user_not_found(self, client: AsyncClient):
        """應該回傳 401 當使用者不存在 (不洩漏使用者是否存在)"""
        response = await client.post("/auth/login", json={
            "email": "nonexistent@example.com",
            "password": "any_password"
        })
        assert response.status_code == 401
        # 錯誤訊息應與密碼錯誤相同 (安全考量)
        assert "Invalid credentials" in response.json()["detail"]

    async def test_returns_422_when_email_invalid(self, client: AsyncClient):
        """應該回傳 422 當 email 格式錯誤"""
        response = await client.post("/auth/login", json={
            "email": "not-an-email",
            "password": "password123"
        })
        assert response.status_code == 422
```

**執行測試確認失敗：**
```bash
pytest tests/test_auth.py -v
# 預期: FAILED (因為還沒實作)
```

### Step 4: Green Phase (讓測試通過)

**規則：**
- 寫最少的程式碼讓測試通過
- 不要過度設計 (YAGNI)
- 先求對，再求好

```python
# app/api/auth.py
from fastapi import APIRouter, HTTPException, status
from app.schemas.auth import LoginRequest, TokenResponse
from app.services.auth_service import AuthService

router = APIRouter(prefix="/auth", tags=["auth"])

@router.post("/login", response_model=TokenResponse)
async def login(credentials: LoginRequest, auth_service: AuthService = Depends()):
    user = await auth_service.authenticate(credentials.email, credentials.password)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid credentials",
            headers={"WWW-Authenticate": "Bearer"}
        )
    
    token = auth_service.create_access_token(user.id)
    return TokenResponse(access_token=token, token_type="bearer")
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
- 移除未使用的 imports

### Step 6: Verification Loop ✅

**在 commit 前執行 6 階段驗證：**

#### Phase 1: Build Check
```bash
# Python
uv run python -m py_compile app/**/*.py

# TypeScript
npm run build 2>&1 | tail -20
```
如果 build 失敗，**停止並修復**。

#### Phase 2: Type Check
```bash
# Python
uv run mypy app/ --ignore-missing-imports 2>&1 | head -30

# TypeScript
npx tsc --noEmit 2>&1 | head -30
```

#### Phase 3: Lint Check
```bash
# Python
uv run ruff check app/ 2>&1 | head -30

# TypeScript
npm run lint 2>&1 | head -30
```

#### Phase 4: Test Suite
```bash
# Python
uv run pytest --cov=app --cov-report=term-missing 2>&1 | tail -50

# TypeScript
npm test -- --coverage 2>&1 | tail -50
```

**Coverage 要求：**
- 最低: 80%
- 目標: 90%+

#### Phase 5: Security Scan
```bash
# 檢查硬編碼 secrets
grep -rn "sk-\|api_key\|password\s*=" --include="*.py" app/ 2>/dev/null | head -10

# 檢查 console.log/print
grep -rn "console.log\|print(" --include="*.py" --include="*.ts" app/ src/ 2>/dev/null | head -10
```

#### Phase 6: Diff Review
```bash
git diff --stat
git diff HEAD --name-only
```

**Verification Report 格式：**
```
VERIFICATION REPORT
==================

Build:     [PASS/FAIL]
Types:     [PASS/FAIL] (X errors)
Lint:      [PASS/FAIL] (X warnings)
Tests:     [PASS/FAIL] (X/Y passed, Z% coverage)
Security:  [PASS/FAIL] (X issues)
Diff:      [X files changed]

Overall:   [READY/NOT READY] for commit
```

### Step 7: Commit (提交)

只有 Verification 全部通過才能 commit。

使用 Conventional Commits 格式：

```bash
git add -A
git commit -m "feat(auth): implement login endpoint

- Add POST /auth/login endpoint
- Return JWT token on success
- Return 401 on invalid credentials
- 100% test coverage

Verification: Build ✓ Types ✓ Lint ✓ Tests ✓ Security ✓

Closes: ISSUE-123"
```

### Step 8: Push & PR

```bash
git push origin feature/auth-login
# 建立 PR 觸發 CI Review
```

## 測試模式

### Unit Test Pattern
```python
# Arrange
user = create_test_user()
# Act
result = await service.process(user)
# Assert
assert result.success is True
```

### Integration Test Pattern
```python
@pytest.fixture
async def client():
    async with AsyncClient(app=app, base_url="http://test") as ac:
        yield ac
```

### E2E Test Pattern (Playwright)
```typescript
test('user can login', async ({ page }) => {
  await page.goto('/login');
  await page.fill('input[name="email"]', 'user@example.com');
  await page.fill('input[name="password"]', 'password123');
  await page.click('button[type="submit"]');
  await expect(page).toHaveURL('/dashboard');
});
```

## Mocking External Services

```python
# conftest.py
@pytest.fixture
def mock_external_api(mocker):
    return mocker.patch(
        'app.services.external.call_api',
        return_value={"status": "ok"}
    )
```

## 常見錯誤避免

### ❌ 測試實作細節
```python
# Bad: 測試內部狀態
assert component._internal_count == 5
```

### ✅ 測試使用者可見行為
```python
# Good: 測試輸出
assert response.json()["count"] == 5
```

### ❌ 脆弱的選擇器
```python
# Bad: CSS class 會變
await page.click('.btn-xyz-123')
```

### ✅ 語義化選擇器
```python
# Good: 穩定的選擇器
await page.click('button:has-text("Submit")')
await page.click('[data-testid="submit-btn"]')
```

## Plane 狀態同步

| 開發階段 | Plane 狀態 |
|----------|------------|
| 開始任務 | `In Progress` |
| Verification 通過 | `Ready for Review` |
| PR 建立 | `In Review` |
| PR 合併 | `Done` |
| 需要修改 | `In Progress` |

## 相關 Skills

- `/planner` - 回到規劃階段
- `/verify` - 單獨執行 Verification Loop
- `/code-review` - 本地跑 Review
- `/refactor-clean` - 深度重構
- `/build-fix` - 修復建置錯誤
