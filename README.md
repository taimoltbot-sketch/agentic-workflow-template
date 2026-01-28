# 🚀 Agentic Workflow Template

一套完整的 AI Agent 驅動開發工作流模板，整合 Plane 專案管理 + GitHub Actions + MCP。

## 🎯 設計理念

將開發流程從「手工業」變成「流水線工廠」：

| 角色 | Skills | 職責 |
|------|--------|------|
| 🧠 **隊長** | `/planner` | PM + Architect，負責想 |
| 🔨 **工兵** | `/tdd` | TDD 開發循環，負責做 |
| 👀 **品管** | `/code-review`, `/security-review` | 程式碼審查，負責擋 |
| 🔧 **後勤** | `/build-fix`, `/refactor-clean`, `/verify` | 修復和清理，負責修 |
| 📊 **維運** | `/ops-sre`, `/doc-updater` | 監控和文檔，負責看 |
| 🧬 **進化** | `/learn`, `/memory` | 持續學習，負責進化 |

## ✨ 核心特色

### 🔄 完整開發生命週期
```
/planner → /tdd → /verify → /code-review → GitHub Actions → /ops-sre
```

### 🧬 自我進化能力
- **Continuous Learning**: 從 session 中學習行為模式，進化成新 skills
- **Proactive Memory**: 主動式記憶，預測使用者意圖

### 📊 多種圖表支援
- Mermaid 圖表專家，支援 10+ 圖表類型

### 🗄️ 資料庫優化
- 查詢分析、索引策略、N+1 偵測、快取設計

## 📁 目錄結構

```
.agent/
├── skills/           # Agent Skills (SKILL.md 格式)
│   ├── init-workflow/      # 環境初始化
│   ├── planner/            # 規劃 (PM + Architect)
│   ├── tdd/                # TDD 開發 + Verification
│   ├── verify/             # 獨立驗證循環
│   ├── code-review/        # 程式碼審查
│   ├── security-review/    # 安全審查
│   ├── build-fix/          # 建置修復
│   ├── refactor-clean/     # 重構清理
│   ├── ops-sre/            # 維運監控
│   ├── doc-updater/        # 文檔同步
│   ├── continuous-learning/# 持續學習
│   ├── proactive-memory/   # 主動式記憶
│   ├── database-optimizer/ # 資料庫優化
│   ├── mermaid-expert/     # 圖表繪製
│   ├── backend-patterns/   # Python/FastAPI 模式
│   └── frontend-patterns/  # React/Next.js 模式
├── prompts/          # Agent 角色定義
│   ├── planner.md
│   ├── architect.md
│   ├── code-reviewer.md
│   └── security-reviewer.md
├── templates/        # 文件模板
│   └── rfc-template.md
├── learning/         # 學習資料 (auto-generated)
└── memory/           # 記憶資料 (auto-generated)

.github/
└── workflows/
    └── ai-review.yml  # AI Code Review + Security Scan

docs/
├── skills.md         # Skills 說明
├── mcp-setup.md      # MCP 配置指南
└── rfc/              # RFC 文件存放處

scripts/
└── init-agent.sh     # 初始化腳本
```

## 🔧 MCP 整合

| MCP | 用途 |
|-----|------|
| `plane-mcp` | 專案管理同步 |
| `github-mcp` | GitHub PR/Issue 操作 |
| `filesystem-mcp` | 檔案系統存取 |

## 🚦 工作流程

```mermaid
graph LR
    A[/init-workflow] --> B[/planner]
    B --> C[/tdd]
    C --> D[/verify]
    D --> E[/code-review]
    E --> F[GitHub Actions]
    F --> G[/ops-sre]
    
    C -.-> H[/build-fix]
    H -.-> C
    
    subgraph Learning
        I[/learn]
        J[/memory]
    end
    
    C --> I
    C --> J
```

## 🏁 快速開始

```bash
# 1. Clone 此模板
git clone https://github.com/YOUR_USERNAME/agentic-workflow-template.git my-project
cd my-project

# 2. 執行初始化
./scripts/init-agent.sh

# 3. 開始規劃
# 在 AI Agent 中執行: /planner
```

## 📖 Skills 速查表

| 指令 | 說明 |
|------|------|
| `/init-workflow` | 初始化環境 |
| `/planner [需求]` | 需求分析、RFC、任務拆解 |
| `/tdd [任務]` | TDD 開發循環 |
| `/verify` | 6 階段驗證 |
| `/code-review` | 程式碼審查 |
| `/security-review` | 安全審查 |
| `/build-fix` | 修復建置錯誤 |
| `/refactor-clean` | 程式碼清理 |
| `/ops-sre` | 效能監控 |
| `/doc-updater` | 文檔同步 |
| `/learn status` | 查看學習狀態 |
| `/learn evolve` | 進化 instincts 為 skills |
| `/db-optimize` | 資料庫優化 |
| `/diagram [類型]` | 繪製 Mermaid 圖表 |

## 📚 詳細文檔

- [Skills 說明](docs/skills.md)
- [MCP 配置指南](docs/mcp-setup.md)

## 🙏 參考來源

- [everything-claude-code](https://github.com/anthropics/courses) - Verification Loop, Continuous Learning
- [antigravity-awesome-skills](https://github.com/anthropics/awesome-skills) - Code Reviewer, Database Optimizer, Mermaid Expert
- [memU](https://github.com/NevaMind-AI/memU) - Proactive Memory 架構

## 📄 License

MIT
