---
name: verify
description: Verification Loop - 6 階段驗證，確保程式碼品質後才能 commit/PR
user-invocable: true
metadata: {"moltbot":{"emoji":"✅"}}
---

# Verification Loop Skill

完整的程式碼驗證系統，在 commit 或 PR 前確保品質。

## 觸發方式

```
/verify [目錄或檔案]
```

## 使用時機

- 完成一個功能或重大變更後
- 建立 PR 前
- 重構後
- 想確認品質閘門是否通過

## 六階段驗證

### Phase 1: Build Verification 🏗️

確認專案可以建置：

```bash
# Python
uv run python -m py_compile app/**/*.py 2>&1

# TypeScript/Node.js
npm run build 2>&1 | tail -20
# 或
pnpm build 2>&1 | tail -20

# Go
go build ./... 2>&1
```

**規則：如果 build 失敗，立即停止並修復。**

### Phase 2: Type Check 📝

靜態型別檢查：

```bash
# Python (mypy)
uv run mypy app/ --ignore-missing-imports 2>&1 | head -30

# Python (pyright - 更嚴格)
pyright . 2>&1 | head -30

# TypeScript
npx tsc --noEmit 2>&1 | head -30
```

報告所有型別錯誤，Critical 的必須修復。

### Phase 3: Lint Check 🧹

程式碼風格檢查：

```bash
# Python
uv run ruff check app/ 2>&1 | head -30
uv run ruff format --check app/ 2>&1

# TypeScript/JavaScript
npm run lint 2>&1 | head -30
# 或
eslint . --ext .ts,.tsx 2>&1 | head -30
```

### Phase 4: Test Suite 🧪

執行測試並檢查覆蓋率：

```bash
# Python
uv run pytest --cov=app --cov-report=term-missing --cov-fail-under=80 2>&1 | tail -50

# TypeScript/JavaScript
npm test -- --coverage 2>&1 | tail -50
# 或
vitest run --coverage 2>&1 | tail -50
```

**報告格式：**
```
Tests:     42 passed, 2 failed
Coverage:  87.5%
Threshold: 80% ✓
```

### Phase 5: Security Scan 🔐

快速安全掃描：

```bash
# 檢查硬編碼 secrets
grep -rn "sk-" --include="*.py" --include="*.ts" . 2>/dev/null | grep -v node_modules | head -10
grep -rn "api_key\s*=\s*['\"]" --include="*.py" --include="*.ts" . 2>/dev/null | grep -v node_modules | head -10
grep -rn "password\s*=\s*['\"]" --include="*.py" --include="*.ts" . 2>/dev/null | grep -v node_modules | grep -v test | head -10

# 檢查 debug 程式碼
grep -rn "console.log" --include="*.ts" --include="*.tsx" src/ 2>/dev/null | head -10
grep -rn "print(" --include="*.py" app/ 2>/dev/null | grep -v __pycache__ | head -10
grep -rn "debugger" --include="*.ts" --include="*.js" src/ 2>/dev/null | head -10

# Python 特定安全掃描
bandit -r app/ -f json 2>/dev/null | jq '.results | length'

# Node.js 依賴漏洞
npm audit --json 2>/dev/null | jq '.metadata.vulnerabilities'
```

### Phase 6: Diff Review 📋

檢視變更內容：

```bash
# 變更統計
git diff --stat

# 變更的檔案
git diff HEAD --name-only

# 新增的檔案
git status --porcelain | grep "^??" | head -10
```

**Review 每個變更檔案：**
- 是否有非預期的變更？
- 是否缺少錯誤處理？
- 是否有潛在的邊界情況？
- 是否有安全風險？

## 輸出格式

```
╔══════════════════════════════════════════╗
║         VERIFICATION REPORT              ║
╠══════════════════════════════════════════╣
║ Build:     ✅ PASS                       ║
║ Types:     ✅ PASS (0 errors)            ║
║ Lint:      ⚠️  WARN (3 warnings)         ║
║ Tests:     ✅ PASS (42/42, 87.5%)        ║
║ Security:  ✅ PASS (0 issues)            ║
║ Diff:      📝 5 files changed            ║
╠══════════════════════════════════════════╣
║ Overall:   ✅ READY for commit           ║
╚══════════════════════════════════════════╝

Warnings to address (optional):
1. [Lint] Line too long in app/services/user.py:45
2. [Lint] Unused import in app/api/auth.py:3
3. [Lint] Missing docstring in app/utils/helpers.py:12
```

## 狀態定義

| 狀態 | 意義 |
|------|------|
| ✅ PASS | 完全通過 |
| ⚠️ WARN | 有警告但可接受 |
| ❌ FAIL | 失敗，必須修復 |

## 整體判定

| 條件 | 結果 |
|------|------|
| 任何 ❌ FAIL | NOT READY |
| 只有 ⚠️ WARN | READY (建議修復) |
| 全部 ✅ PASS | READY |

## 持續模式

對於長時間開發 session，建議：

- 每完成一個函式後執行
- 每完成一個 component 後執行
- 切換到下一個任務前執行

**設定心理檢查點：**
```
完成函式 → /verify
完成測試 → /verify
準備 commit → /verify
```

## 與 Hooks 的關係

此 skill 提供完整的驗證流程。

如果專案有設定 Git hooks (pre-commit)，它們會自動執行部分檢查。
此 skill 提供更深入、更完整的驗證。

## 自動修復

發現問題時，可以嘗試自動修復：

```bash
# Lint 自動修復
ruff check --fix app/
ruff format app/

# TypeScript 自動修復
eslint --fix .

# 移除未使用的 imports
autoflake --remove-all-unused-imports --in-place app/**/*.py
```

## 相關 Skills

- `/tdd` - TDD 開發流程 (內含 verify)
- `/build-fix` - 修復建置錯誤
- `/code-review` - 更深入的程式碼審查
- `/security-review` - 完整安全審查
