---
name: continuous-learning
description: Instinct-based 學習系統 - 觀察 session 活動，建立 atomic instincts，進化成 skills/commands/agents
user-invocable: true
version: 2.0.0
metadata: {"moltbot":{"emoji":"🧬"}}
---

# Continuous Learning Skill

讓 Agent 從每次 session 中學習，持續進化。

## 核心概念

將開發過程中觀察到的模式轉化為「Instincts」— 微型學習行為，最終進化成可重用的 skills。

```
Session 活動
    ↓ 觀察
Observations (prompts, tool calls, outcomes)
    ↓ 模式偵測
Instincts (原子行為 + 信心分數)
    ↓ 演化
Skills / Commands / Agents
```

## Instinct 模型

一個 Instinct 是一個小型學習行為：

```yaml
---
id: prefer-functional-style
trigger: "when writing new functions"
confidence: 0.7
domain: "code-style"
source: "session-observation"
created: "2024-01-15"
evidence_count: 5
---

# Prefer Functional Style

## Action
使用 functional patterns 而非 classes，當適合時。

## Evidence
- 觀察到 5 次偏好 functional pattern
- 使用者在 2024-01-15 修正 class-based 為 functional
- 與專案的整體風格一致
```

**屬性：**
- **Atomic** — 一個 trigger，一個 action
- **Confidence-weighted** — 0.3 = 試探性, 0.9 = 近乎確定
- **Domain-tagged** — code-style, testing, git, debugging, workflow 等
- **Evidence-backed** — 追蹤是什麼觀察產生的

## 觸發方式

```
/learn status          # 查看所有學習到的 instincts
/learn evolve          # 將相關 instincts 演化成 skills
/learn export          # 匯出 instincts 分享
/learn import <file>   # 匯入他人的 instincts
```

## 運作流程

### 1. 觀察 (Observation)

在每個 session 中自動記錄：
- 使用者的 prompts
- 執行的 tool calls
- 結果和 outcomes
- 使用者的修正

**儲存位置：** `.agent/learning/observations.jsonl`

```jsonl
{"timestamp": "2024-01-15T10:30:00Z", "type": "tool_call", "tool": "edit", "file": "app/api.py", "outcome": "success"}
{"timestamp": "2024-01-15T10:31:00Z", "type": "user_correction", "before": "class UserService", "after": "def get_user()"}
```

### 2. 模式偵測 (Pattern Detection)

分析觀察記錄，偵測以下模式：

| 模式類型 | 說明 | 範例 |
|----------|------|------|
| `user_corrections` | 使用者修正 agent 的行為 | Class → Function |
| `error_resolutions` | 錯誤如何被解決 | Import error → 安裝套件 |
| `repeated_workflows` | 重複的工作流程 | 每次都先跑測試 |
| `tool_preferences` | 工具偏好 | 偏好用 uv 而非 pip |
| `style_patterns` | 程式碼風格偏好 | 偏好 f-string |

### 3. 建立 Instinct

當偵測到模式，建立或更新 instinct：

**儲存位置：** `.agent/learning/instincts/`

```markdown
# .agent/learning/instincts/use-uv-not-pip.md

---
id: use-uv-not-pip
trigger: "when installing python packages"
confidence: 0.8
domain: "tooling"
source: "session-observation"
---

# Use uv Instead of pip

## Action
使用 `uv add` 而非 `pip install` 安裝 Python 套件。

## Evidence
- 觀察到 8 次使用 uv
- 使用者曾修正 pip → uv
- 專案使用 uv.lock
```

### 4. 信心分數演化

| 分數 | 意義 | 行為 |
|------|------|------|
| 0.3 | 試探性 | 建議但不強制 |
| 0.5 | 中等 | 相關時套用 |
| 0.7 | 強烈 | 自動套用 |
| 0.9 | 近乎確定 | 核心行為 |

**信心增加：**
- 模式被重複觀察
- 使用者沒有修正建議的行為
- 其他來源的 instincts 同意

**信心減少：**
- 使用者明確修正行為
- 長時間沒觀察到模式
- 出現矛盾的證據

### 5. 演化成 Skills

當相關 instincts 累積足夠 (>= 3 個)，可以演化成：

| 類型 | 說明 |
|------|------|
| **Command** | 單一動作，如 `/format` |
| **Skill** | 完整的 SKILL.md |
| **Agent** | 專門的 sub-agent |

**演化範例：**
```
Instincts:
├── use-ruff-format (0.8)
├── sort-imports (0.7)
├── add-type-hints (0.6)
└── remove-unused-imports (0.9)

Evolved into:
└── skills/code-formatting/SKILL.md
```

## 目錄結構

```
.agent/learning/
├── config.json              # 學習配置
├── observations.jsonl       # 當前觀察記錄
├── observations.archive/    # 已處理的觀察
├── instincts/
│   ├── personal/            # 自動學習的 instincts
│   │   ├── use-uv-not-pip.md
│   │   ├── prefer-functional.md
│   │   └── always-test-first.md
│   └── inherited/           # 從他人匯入的
│       └── team-conventions.md
└── evolved/
    ├── commands/            # 演化出的 commands
    ├── skills/              # 演化出的 skills
    └── agents/              # 演化出的 agents
```

## 配置

```json
// .agent/learning/config.json
{
  "version": "2.0",
  "observation": {
    "enabled": true,
    "max_file_size_mb": 10,
    "archive_after_days": 7
  },
  "instincts": {
    "min_confidence": 0.3,
    "auto_apply_threshold": 0.7,
    "confidence_decay_rate": 0.05
  },
  "evolution": {
    "cluster_threshold": 3,
    "auto_evolve": false
  },
  "patterns_to_detect": [
    "user_corrections",
    "error_resolutions",
    "repeated_workflows",
    "tool_preferences",
    "style_patterns"
  ]
}
```

## 隱私

- 觀察記錄只存在**本地**
- 只有 **instincts** (模式) 可以匯出
- 不分享實際程式碼或對話內容
- 你控制匯出什麼

## 使用範例

### 查看學習狀態
```
/learn status

📊 Learning Status
==================

Instincts: 12 total
├── code-style: 4 (avg confidence: 0.72)
├── testing: 3 (avg confidence: 0.65)
├── tooling: 3 (avg confidence: 0.85)
└── workflow: 2 (avg confidence: 0.55)

Recent observations: 45 (last 7 days)
Ready to evolve: 1 cluster (code-formatting)
```

### 演化成 Skill
```
/learn evolve

🧬 Evolution Analysis
=====================

Found 1 cluster ready to evolve:

Cluster: code-formatting (4 instincts)
├── use-ruff-format (0.8)
├── sort-imports (0.7)
├── add-type-hints (0.6)
└── remove-unused-imports (0.9)

Proposed: Create skill "code-formatting"

Proceed? [y/N]
```

## 向後相容

與現有 skills 完全相容：
- 現有 `.agent/skills/` 仍然有效
- 學習系統是額外的增強
- 可以平行運作

## 相關資源

- [Homunculus](https://github.com/humanplane/homunculus) - v2 架構靈感來源
- [Skill Creator](https://skill-creator.app) - 從 repo 歷史產生 instincts

## 相關 Skills

- `/planner` - 規劃使用學習到的模式
- `/tdd` - 開發時持續觀察
