# Skills 說明文檔

本專案使用 AgentSkills 規範，讓 AI Agent 能夠執行特定任務。

## 目錄結構

```
.agent/
├── skills/           # Skill 定義
├── prompts/          # Agent 角色 prompts
├── templates/        # 文件模板
├── learning/         # 學習資料 (auto-generated)
├── memory/           # 記憶資料 (auto-generated)
└── config.json       # MCP 配置
```

## 可用 Skills

### 🛠️ 初始化

| Skill | 指令 | 說明 |
|-------|------|------|
| init-workflow | `/init-workflow` | 環境初始化、MCP 安裝 |

### 🧠 規劃

| Skill | 指令 | 說明 |
|-------|------|------|
| planner | `/planner` | 需求分析、RFC、任務拆解 |

### 🔨 開發

| Skill | 指令 | 說明 |
|-------|------|------|
| tdd | `/tdd` | TDD 開發循環 + Verification |
| verify | `/verify` | 獨立 6 階段驗證 |
| backend-patterns | (自動載入) | Python/FastAPI 最佳實踐 |
| frontend-patterns | (自動載入) | React/Next.js 最佳實踐 |

### 👀 審查

| Skill | 指令 | 說明 |
|-------|------|------|
| code-review | `/code-review` | 程式碼品質審查 |
| security-review | `/security-review` | 安全漏洞審查 |

### 🔧 維護

| Skill | 指令 | 說明 |
|-------|------|------|
| build-fix | `/build-fix` | 自動修復建置錯誤 |
| refactor-clean | `/refactor-clean` | 程式碼清理 |
| ops-sre | `/ops-sre` | 效能監控分析 |
| doc-updater | `/doc-updater` | 文檔同步 |

### 🧬 學習與記憶

| Skill | 指令 | 說明 |
|-------|------|------|
| continuous-learning | `/learn status` | 查看學習到的 instincts |
| continuous-learning | `/learn evolve` | 進化 instincts 為 skills |
| continuous-learning | `/learn export` | 匯出 instincts |
| proactive-memory | `/memory` | 主動式記憶管理 |

### 📊 工具

| Skill | 指令 | 說明 |
|-------|------|------|
| database-optimizer | `/db-optimize` | 資料庫效能優化 |
| mermaid-expert | `/diagram` | Mermaid 圖表繪製 |

## Agent Prompts

| Prompt | 說明 |
|--------|------|
| planner.md | Product Manager 視角 |
| architect.md | System Architect 視角 |
| code-reviewer.md | Code Reviewer 視角 |
| security-reviewer.md | Security Engineer 視角 |

## 工作流程

```
/init-workflow → /planner → /tdd → /verify → /code-review → GitHub Actions → /ops-sre
```

## 學習系統

### Continuous Learning

觀察 session 活動，建立 atomic instincts：

```yaml
---
id: prefer-functional-style
trigger: "when writing new functions"
confidence: 0.7
domain: "code-style"
---
```

當相關 instincts 累積夠多，可以 evolve 成新的 skill。

### Proactive Memory

三層記憶架構：
- **Category Layer**: 高層摘要 (專案、主題)
- **Item Layer**: 具體事實 (決策、偏好)
- **Resource Layer**: 原始資料參照

主動預測使用者需求，減少 token 成本。

## 自訂 Skill

建立新的 skill：

1. 在 `.agent/skills/` 建立目錄
2. 建立 `SKILL.md` 檔案
3. 加入必要的 frontmatter

```markdown
---
name: my-skill
description: 我的自訂 skill
user-invocable: true
metadata: {"moltbot":{"emoji":"🎯"}}
---

# My Skill

說明如何使用這個 skill...
```

## 參考資源

- [AgentSkills 規範](https://agentskills.io)
- [Moltbot Skills 文檔](https://docs.molt.bot/tools/skills)
- [memU - Proactive Memory](https://github.com/NevaMind-AI/memU)
