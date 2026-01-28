---
name: code-review
description: AI 程式碼審查 - 檢查程式碼品質、風格、複雜度、效能問題
user-invocable: true
metadata: {"moltbot":{"emoji":"👀"}}
---

# Code Review Skill

自動化程式碼審查，可在本地執行或由 GitHub Actions 觸發。

## 觸發方式

### 本地執行
```
/code-review [檔案或目錄]
```

### CI 自動執行
當 PR 建立或更新時由 GitHub Actions 觸發。

## 審查清單

### 1. 程式碼風格 (Style)

- [ ] 命名是否清晰且有意義？
- [ ] 是否遵循專案的 coding conventions？
- [ ] 縮排和格式是否一致？
- [ ] 註解是否必要且有幫助？

```python
# ❌ Bad
def f(x, y):
    return x + y

# ✅ Good
def calculate_total_price(base_price: float, tax_rate: float) -> float:
    """計算含稅總價"""
    return base_price * (1 + tax_rate)
```

### 2. 複雜度 (Complexity)

- [ ] 函式是否過長？(建議 < 50 行)
- [ ] 巢狀層級是否過深？(建議 < 4 層)
- [ ] 圈複雜度是否過高？(建議 < 10)
- [ ] 是否可以拆解為更小的函式？

```python
# ❌ Bad - 過度巢狀
def process(data):
    if data:
        for item in data:
            if item.active:
                if item.valid:
                    for sub in item.subs:
                        if sub.ready:
                            # 太深了！
                            pass

# ✅ Good - Early return + 拆解
def process(data):
    if not data:
        return
    
    active_items = [i for i in data if i.active and i.valid]
    for item in active_items:
        process_item(item)
```

### 3. 效能 (Performance)

- [ ] 是否有不必要的迴圈？
- [ ] 是否有 N+1 查詢問題？
- [ ] 是否正確使用快取？
- [ ] 大量資料是否有分頁？

```python
# ❌ Bad - N+1 問題
users = db.query(User).all()
for user in users:
    print(user.posts)  # 每次都查詢！

# ✅ Good - Eager loading
users = db.query(User).options(joinedload(User.posts)).all()
```

### 4. 錯誤處理 (Error Handling)

- [ ] 是否有適當的 try-catch？
- [ ] 錯誤訊息是否清晰？
- [ ] 是否有 catch 後沒處理的情況？
- [ ] 是否考慮邊界情況？

```python
# ❌ Bad - 吞掉錯誤
try:
    do_something()
except:
    pass

# ✅ Good - 適當處理
try:
    do_something()
except ValidationError as e:
    logger.warning(f"Validation failed: {e}")
    raise HTTPException(status_code=400, detail=str(e))
except Exception as e:
    logger.error(f"Unexpected error: {e}", exc_info=True)
    raise
```

### 5. 測試 (Testing)

- [ ] 是否有對應的測試？
- [ ] 測試是否覆蓋主要路徑？
- [ ] 測試是否覆蓋邊界情況？
- [ ] 測試是否可讀且可維護？

### 6. 安全性 (Security) → 見 `/security-review`

## 輸出格式

```markdown
## Code Review Report

### 📊 Summary
- Files reviewed: 5
- Issues found: 3
- Severity: 🔴 1 Critical, 🟡 2 Warnings

### 🔴 Critical Issues

#### 1. SQL Injection Risk
**File:** `app/api/users.py:45`
**Issue:** Raw SQL with string interpolation
**Suggestion:** Use parameterized queries

```python
# Before
query = f"SELECT * FROM users WHERE id = {user_id}"

# After
query = "SELECT * FROM users WHERE id = :id"
result = db.execute(query, {"id": user_id})
```

### 🟡 Warnings

#### 2. Missing Error Handling
**File:** `app/services/payment.py:23`
...

### ✅ Good Practices Found
- Consistent naming conventions
- Good test coverage (85%)
```

## Plane 整合

如果是 CI 觸發：
- Review 通過 → Approve PR + 更新 Plane 狀態
- 有問題 → Request Changes + 在 Plane 建立修復任務

## 相關 Skills

- `/security-review` - 深度安全審查
- `/refactor-clean` - 自動修復問題
- `/tdd` - 修復後回到開發
