---
name: refactor-clean
description: 程式碼重構與清理 - 移除未使用的程式碼、改善結構、減少技術債
user-invocable: true
metadata: {"moltbot":{"emoji":"🧹"}}
---

# Refactor Clean Skill

深度程式碼清理與重構。

## 觸發方式

```
/refactor-clean [檔案或目錄]
```

## 清理項目

### 1. Dead Code 移除

#### 未使用的 imports
```python
# Before
import os
import sys  # 未使用
import json  # 未使用
from typing import List

def get_files():
    return os.listdir(".")

# After
import os
from typing import List

def get_files():
    return os.listdir(".")
```

#### 未使用的變數
```python
# Before
def process(data):
    result = []
    temp = {}  # 未使用
    for item in data:
        result.append(item)
    return result

# After
def process(data):
    result = []
    for item in data:
        result.append(item)
    return result
```

#### 未使用的函式
```python
# 標記為 deprecated 或直接移除
def old_function():  # 沒有任何地方呼叫
    pass
```

### 2. 程式碼簡化

#### 簡化條件判斷
```python
# Before
if condition == True:
    return True
else:
    return False

# After
return condition
```

#### 使用 list comprehension
```python
# Before
result = []
for item in data:
    if item.active:
        result.append(item.name)

# After
result = [item.name for item in data if item.active]
```

#### 使用 f-strings
```python
# Before
message = "Hello, " + name + "! You have " + str(count) + " messages."

# After
message = f"Hello, {name}! You have {count} messages."
```

### 3. 結構改善

#### 抽取重複程式碼
```python
# Before
def create_user(data):
    validate_email(data['email'])
    validate_password(data['password'])
    # ... 20 lines of code
    
def update_user(data):
    validate_email(data['email'])
    validate_password(data['password'])
    # ... same validation logic

# After
def validate_user_data(data):
    validate_email(data['email'])
    validate_password(data['password'])

def create_user(data):
    validate_user_data(data)
    # ...
```

#### 拆分過長函式
```python
# Before: 100+ 行的函式

# After: 拆分為多個小函式，每個 < 30 行
```

### 4. 型別標註

```python
# Before
def process(data):
    return [item for item in data if item]

# After
def process(data: list[dict]) -> list[dict]:
    return [item for item in data if item]
```

## 工具整合

### Python
```bash
# 移除未使用的 imports
autoflake --remove-all-unused-imports --in-place file.py

# 格式化
ruff format .

# 檢查
ruff check . --fix
```

### TypeScript
```bash
# ESLint 自動修復
eslint --fix .

# 移除未使用的 exports
ts-prune
```

## 安全規則

- **保持測試通過** - 每次重構後執行測試
- **小步前進** - 一次只做一種重構
- **保留 commit 歷史** - 方便追蹤變更
- **不改變行為** - 重構不應該改變功能

## 輸出

```markdown
## Refactor Report

### Removed
- 12 unused imports
- 3 unused variables
- 1 unused function

### Simplified
- 5 conditional statements
- 3 loops converted to comprehensions

### Improved
- Added type hints to 8 functions
- Extracted 2 common functions

### Stats
- Lines removed: 45
- Lines added: 12
- Net reduction: 33 lines
```

## 相關 Skills

- `/code-review` - 審查重構結果
- `/tdd` - 確保測試通過
