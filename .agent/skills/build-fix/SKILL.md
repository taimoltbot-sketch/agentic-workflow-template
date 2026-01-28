---
name: build-fix
description: 自動修復建置錯誤 - 讀取 error log 並修復常見問題
user-invocable: true
metadata: {"moltbot":{"emoji":"🔧"}}
---

# Build Fix Skill

當建置失敗時，自動分析錯誤並修復。

## 觸發方式

```
/build-fix [錯誤訊息或 log 檔案路徑]
```

## 常見問題自動修復

### Python 相關

#### Import 錯誤
```
ModuleNotFoundError: No module named 'xxx'
```
**修復:** 
```bash
uv add xxx
# 或
pip install xxx
```

#### Type 錯誤
```
TypeError: expected str, got int
```
**修復:** 檢查並修正型別

#### Syntax 錯誤
```
SyntaxError: invalid syntax
```
**修復:** 檢查語法，常見原因：
- 缺少冒號
- 縮排錯誤
- 括號不匹配

### TypeScript/JavaScript 相關

#### Module 找不到
```
Cannot find module 'xxx'
```
**修復:**
```bash
pnpm add xxx
```

#### Type 錯誤
```
Type 'X' is not assignable to type 'Y'
```
**修復:** 檢查並修正型別定義

### Docker 相關

#### Build 失敗
```
ERROR: failed to solve: process "/bin/sh -c ..." did not complete successfully
```
**修復:** 檢查 Dockerfile 中的指令

#### Port 衝突
```
Bind for 0.0.0.0:8000 failed: port is already allocated
```
**修復:**
```bash
# 找出佔用的 process
lsof -i :8000
# 或換 port
```

### 資料庫相關

#### Migration 錯誤
```
sqlalchemy.exc.OperationalError: relation "xxx" does not exist
```
**修復:**
```bash
alembic upgrade head
```

#### 連線錯誤
```
connection refused
```
**修復:** 檢查資料庫是否啟動，連線字串是否正確

## 流程

1. **解析錯誤** - 從 log 中提取關鍵資訊
2. **分類問題** - 判斷錯誤類型
3. **提出修復** - 根據錯誤類型提出解決方案
4. **自動修復** - 如果是簡單問題，直接修復
5. **驗證** - 重新執行建置確認修復成功

## 相關 Skills

- `/tdd` - 回到開發流程
- `/refactor-clean` - 清理程式碼
