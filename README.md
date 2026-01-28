# 🚀 Agentic Workflow Template

一套完整的 AI Agent 驅動開發工作流模板，整合 Plane 專案管理 + GitHub Actions + MCP。

## 🎯 設計理念

將開發流程從「手工業」變成「流水線工廠」：

1. **隊長** `/planner` - PM + Architect，負責想
2. **工兵** `/tdd` - Backend/Frontend Skills，負責做
3. **品管** `GitHub Actions AI Reviewer` - Code/Security Review，負責擋
4. **後勤** `/init`, `/build-fix`, `/refactor-clean` - 負責修
5. **維運** `/ops-sre` - 負責看

## 📁 目錄結構

```
.agent/
├── skills/           # Agent Skills (SKILL.md 格式)
│   ├── init-workflow/
│   ├── planner/
│   ├── tdd/
│   ├── code-review/
│   ├── security-review/
│   ├── build-fix/
│   ├── refactor-clean/
│   ├── ops-sre/
│   └── doc-updater/
├── prompts/          # Agent 角色定義
│   ├── planner.md
│   ├── architect.md
│   ├── code-reviewer.md
│   └── security-reviewer.md
├── templates/        # 文件模板
│   ├── rfc-template.md
│   └── task-template.md
└── hooks/            # Git hooks 配置

docs/
├── rfc/              # RFC 文件存放處
└── api/              # API 文檔

.github/
└── workflows/
    ├── ai-review.yml
    └── deploy.yml

scripts/
├── init-agent.sh
└── setup-mcp.sh
```

## 🔧 MCP 整合

本模板使用以下 MCP servers：

| MCP | 用途 |
|-----|------|
| `plane-mcp` | 專案管理同步 |
| `github-mcp` | GitHub PR/Issue 操作 |
| `filesystem-mcp` | 檔案系統存取 |

## 🚦 工作流程

```
Phase 1: 初始化
  └── /init-workflow-template → 環境檢測、MCP 安裝、容器啟動

Phase 2: 規劃
  └── /planner → 需求分析 → RFC → Atomic Breakdown → Plane Sync

Phase 3: 開發
  └── /tdd → Pick Task → Red → Green → Refactor → Commit → PR

Phase 4: 審查
  └── GitHub Actions → AI Review → Plane 狀態同步

Phase 5: 維運
  └── /ops-sre → 效能分析
  └── /doc-updater → 文檔同步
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

## 📖 詳細文檔

- [Skills 說明](docs/skills.md)
- [MCP 配置指南](docs/mcp-setup.md)
- [GitHub Actions 配置](docs/ci-setup.md)

## 📄 License

MIT
