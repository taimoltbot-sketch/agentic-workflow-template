---
name: code-review
description: AI 程式碼審查專家 - 結合現代 AI 工具、靜態分析、安全掃描、效能優化的全面審查
user-invocable: true
metadata: {"moltbot":{"emoji":"👀","requires":{"bins":["git"]}}}
---

# Code Review Skill

Elite 程式碼審查，結合 AI 分析與傳統 best practices。

## 觸發方式

### 本地執行
```
/code-review [檔案或目錄]
/code-review --pr  # 審查目前 PR 的變更
```

### CI 自動執行
當 PR 建立或更新時由 GitHub Actions 觸發。

## 審查能力

### 🤖 AI-Powered 分析
- 自然語言理解程式碼意圖
- Context-aware 建議
- 自動產生 PR 評論
- 偵測邏輯錯誤和潛在 bugs

### 🔍 靜態分析整合
- SonarQube / CodeQL / Semgrep
- Ruff (Python) / ESLint (JS/TS)
- 圈複雜度分析
- 技術債評估

### 🔐 安全審查 (見 `/security-review`)
- OWASP Top 10 檢查
- Secrets 掃描
- 依賴漏洞掃描

### ⚡ 效能分析
- N+1 查詢偵測
- 記憶體洩漏風險
- 不必要的迴圈
- 快取策略建議

## 審查清單

### 1. 正確性 (Correctness)

- [ ] 程式碼是否符合需求？
- [ ] 邏輯是否正確？
- [ ] 邊界情況是否處理？
- [ ] 錯誤情況是否考慮？

```python
# ❌ 沒處理邊界
def get_average(numbers):
    return sum(numbers) / len(numbers)  # 如果 numbers 是空的？

# ✅ 處理邊界
def get_average(numbers: list[float]) -> float | None:
    if not numbers:
        return None
    return sum(numbers) / len(numbers)
```

### 2. 可讀性 (Readability)

- [ ] 命名是否清晰且有意義？
- [ ] 函式是否太長？(建議 < 50 行)
- [ ] 巢狀層級是否過深？(建議 < 4 層)
- [ ] 註解是否必要且有幫助？

```python
# ❌ 不清楚的命名
def f(x, y):
    return x + y

# ✅ 清楚的命名
def calculate_total_price(base_price: float, tax_rate: float) -> float:
    """計算含稅總價"""
    return base_price * (1 + tax_rate)
```

### 3. 複雜度 (Complexity)

- [ ] 圈複雜度是否過高？(建議 < 10)
- [ ] 是否可以拆解為更小的函式？
- [ ] 是否有重複的程式碼？

```python
# ❌ 過度巢狀
def process(data):
    if data:
        for item in data:
            if item.active:
                if item.valid:
                    for sub in item.subs:
                        if sub.ready:
                            # 太深了！
                            pass

# ✅ Early return + 拆解
def process(data):
    if not data:
        return
    
    active_items = [i for i in data if i.active and i.valid]
    for item in active_items:
        process_item(item)
```

### 4. 效能 (Performance)

- [ ] 是否有不必要的迴圈？
- [ ] 是否有 N+1 查詢問題？
- [ ] 是否正確使用快取？
- [ ] 大量資料是否有分頁？

```python
# ❌ N+1 問題
users = await db.query(User).all()
for user in users:
    orders = await db.query(Order).filter(Order.user_id == user.id).all()

# ✅ Eager loading
users = await db.query(User).options(selectinload(User.orders)).all()
```

### 5. 錯誤處理 (Error Handling)

- [ ] 是否有適當的 try-except？
- [ ] 錯誤訊息是否清晰？
- [ ] 是否有 catch 後沒處理的情況？

```python
# ❌ 吞掉錯誤
try:
    do_something()
except:
    pass

# ✅ 適當處理
try:
    do_something()
except ValidationError as e:
    logger.warning(f"Validation failed: {e}")
    raise HTTPException(status_code=400, detail=str(e))
except Exception as e:
    logger.error(f"Unexpected error: {e}", exc_info=True)
    raise
```

### 6. 測試 (Testing)

- [ ] 是否有對應的測試？
- [ ] 測試是否覆蓋主要路徑？
- [ ] 測試是否覆蓋邊界情況？
- [ ] 測試是否可讀且可維護？

### 7. 安全性 (Security) → `/security-review`

- [ ] 輸入是否驗證？
- [ ] 是否有 SQL Injection 風險？
- [ ] 是否有 XSS 風險？
- [ ] 認證/授權是否正確？

### 8. 可維護性 (Maintainability)

- [ ] 是否遵循 SOLID 原則？
- [ ] 是否有適當的抽象？
- [ ] 依賴是否清楚？
- [ ] 是否容易擴展？

## 回饋準則

### 嚴重性分類

| 標籤 | 意義 | 處理方式 |
|------|------|----------|
| 🔴 **Critical** | 必須修復 | Block merge |
| 🟠 **High** | 應該修復 | 強烈建議 |
| 🟡 **Medium** | 建議修復 | 計畫修復 |
| 🟢 **Low** | 可選改善 | Nice to have |
| 💡 **Suggestion** | 建議 | 參考即可 |
| ❓ **Question** | 需要釐清 | 請回答 |

### 回饋風格

**具體，不模糊：**
```
# ❌ 模糊
"This could be improved"

# ✅ 具體
"Consider using `dict.get('key', default)` instead of checking 
 key existence first - it's more Pythonic and handles the None case"
```

**建設性，不只批評：**
```
# ❌ 只批評
"This is wrong"

# ✅ 建設性
"This works, but using a list comprehension here would be more 
 efficient and readable. Here's how:
 
 # Before
 result = []
 for item in items:
     if item.active:
         result.append(item)
 
 # After
 result = [item for item in items if item.active]"
```

**考慮 context：**
- 時間壓力
- 學習曲線
- 專案階段

## 輸出格式

```markdown
## Code Review Report

### 📊 Summary
- Files reviewed: 5
- Issues found: 8
- Severity: 🔴 1 Critical, 🟠 2 High, 🟡 3 Medium, 🟢 2 Low

### 🔴 Critical Issues

#### 1. SQL Injection Risk
**File:** `app/api/users.py:45`
**Issue:** Raw SQL with string interpolation
**Risk:** Attackers can execute arbitrary SQL

```python
# Current (vulnerable)
query = f"SELECT * FROM users WHERE id = {user_id}"

# Fixed (safe)
query = "SELECT * FROM users WHERE id = :id"
result = await db.execute(text(query), {"id": user_id})
```

### 🟠 High Priority

#### 2. Missing Error Handling
**File:** `app/services/payment.py:23`
**Issue:** External API call without try-except
**Risk:** Unhandled exceptions crash the request

```python
# Add error handling
try:
    response = await payment_gateway.charge(amount)
except PaymentError as e:
    logger.error(f"Payment failed: {e}")
    raise HTTPException(status_code=402, detail="Payment failed")
```

### 🟡 Medium Priority
...

### 🟢 Suggestions
...

### ✅ Good Practices Found
- Consistent naming conventions
- Good test coverage (87%)
- Clear separation of concerns

### 📈 Metrics
- Cyclomatic Complexity: avg 5.2 (good)
- Test Coverage: 87% (above threshold)
- Code Duplication: 2.1% (excellent)
```

## Plane 整合

### CI 觸發時：
- Review 通過 → Approve PR + 更新 Plane 狀態為 `Ready to Merge`
- 有 Critical → Request Changes + 在 Plane 建立修復任務
- 有 High → Comment + 標記需要關注

### 自動建立任務
發現需要追蹤的問題時，可以自動在 Plane 建立 Issue：
- 標籤: `code-quality`, `tech-debt`, `security`
- 優先級: 根據嚴重性自動設定
- 關聯: 連結到原始 PR

## 最佳實踐

1. **不要當 Gatekeeper** — 小問題就 approve
2. **假設善意** — 先問問題再批評
3. **及時回覆** — 24 小時內 review
4. **教學優先** — 解釋為什麼，不只指出問題
5. **考慮長期** — 技術債的影響

## 相關 Skills

- `/security-review` - 深度安全審查
- `/verify` - 快速驗證
- `/refactor-clean` - 自動修復問題
- `/tdd` - 回到開發流程
