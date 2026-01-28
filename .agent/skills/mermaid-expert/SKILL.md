---
name: mermaid-expert
description: Mermaid 圖表專家 - 流程圖、序列圖、ERD、架構圖、甘特圖
user-invocable: true
metadata: {"moltbot":{"emoji":"📊","model":"haiku"}}
---

# Mermaid Expert Skill

用 Mermaid 語法產生專業的視覺化圖表。

## 觸發方式

```
/diagram [圖表類型] [描述]
/diagram flowchart 使用者登入流程
/diagram sequence API 呼叫流程
/diagram erd 訂單系統資料模型
```

## 支援的圖表類型

| 類型 | 語法 | 用途 |
|------|------|------|
| Flowchart | `graph TD/LR` | 流程圖、決策樹 |
| Sequence | `sequenceDiagram` | API 互動、時序 |
| Class | `classDiagram` | 類別關係、UML |
| State | `stateDiagram-v2` | 狀態機 |
| ERD | `erDiagram` | 資料庫模型 |
| Gantt | `gantt` | 專案時程 |
| Git | `gitGraph` | Git 分支 |
| Journey | `journey` | 使用者旅程 |
| Pie | `pie` | 圓餅圖 |
| Timeline | `timeline` | 時間軸 |

## 圖表範例

### 1. Flowchart (流程圖)

```mermaid
graph TD
    A[開始] --> B{使用者已登入?}
    B -->|是| C[顯示 Dashboard]
    B -->|否| D[顯示登入頁面]
    D --> E[輸入帳號密碼]
    E --> F{驗證成功?}
    F -->|是| G[建立 Session]
    G --> C
    F -->|否| H[顯示錯誤訊息]
    H --> D
```

**節點形狀：**
- `[方形]` — 動作
- `{菱形}` — 決策
- `([圓角])` — 開始/結束
- `((圓形))` — 連接點
- `[[子程序]]` — 子流程

### 2. Sequence Diagram (序列圖)

```mermaid
sequenceDiagram
    autonumber
    participant C as Client
    participant A as API Gateway
    participant S as Auth Service
    participant D as Database

    C->>A: POST /auth/login
    A->>S: Validate credentials
    S->>D: Query user
    D-->>S: User data
    
    alt Valid credentials
        S->>S: Generate JWT
        S-->>A: JWT token
        A-->>C: 200 OK + token
    else Invalid credentials
        S-->>A: Authentication failed
        A-->>C: 401 Unauthorized
    end
```

**箭頭類型：**
- `->>` 實線箭頭 (同步請求)
- `-->>` 虛線箭頭 (回應)
- `--)` 異步消息
- `--x` 失敗/取消

### 3. ERD (實體關係圖)

```mermaid
erDiagram
    USER ||--o{ ORDER : places
    USER {
        uuid id PK
        string email UK
        string name
        timestamp created_at
    }
    ORDER ||--|{ ORDER_ITEM : contains
    ORDER {
        uuid id PK
        uuid user_id FK
        decimal total
        string status
        timestamp created_at
    }
    ORDER_ITEM }|--|| PRODUCT : references
    ORDER_ITEM {
        uuid id PK
        uuid order_id FK
        uuid product_id FK
        int quantity
        decimal price
    }
    PRODUCT {
        uuid id PK
        string name
        decimal price
        int stock
    }
```

**關係符號：**
- `||--||` 一對一
- `||--o{` 一對多
- `}o--o{` 多對多
- `o` 可選 (0 或多)
- `|` 必須 (1 或多)

### 4. State Diagram (狀態圖)

```mermaid
stateDiagram-v2
    [*] --> Draft
    
    Draft --> Pending: Submit
    Pending --> Approved: Approve
    Pending --> Rejected: Reject
    
    Rejected --> Draft: Revise
    
    Approved --> Published: Publish
    Published --> Archived: Archive
    
    Archived --> [*]
    
    state Pending {
        [*] --> Review
        Review --> SecondReview: Need more review
        SecondReview --> [*]
    }
```

### 5. Architecture Diagram (架構圖)

```mermaid
graph TB
    subgraph Client
        Web[Web App]
        Mobile[Mobile App]
    end
    
    subgraph Gateway
        LB[Load Balancer]
        API[API Gateway]
    end
    
    subgraph Services
        Auth[Auth Service]
        User[User Service]
        Order[Order Service]
    end
    
    subgraph Data
        PG[(PostgreSQL)]
        Redis[(Redis)]
        S3[(S3)]
    end
    
    Web --> LB
    Mobile --> LB
    LB --> API
    
    API --> Auth
    API --> User
    API --> Order
    
    Auth --> Redis
    User --> PG
    Order --> PG
    Order --> S3
```

### 6. Gantt Chart (甘特圖)

```mermaid
gantt
    title 專案開發時程
    dateFormat YYYY-MM-DD
    
    section 規劃
    需求分析     :done,    req, 2024-01-01, 7d
    系統設計     :done,    des, after req, 5d
    
    section 開發
    Backend API  :active,  api, after des, 14d
    Frontend UI  :         ui,  after des, 14d
    
    section 測試
    整合測試     :         test, after api, 7d
    UAT          :         uat,  after test, 5d
    
    section 部署
    Production   :milestone, prod, after uat, 0d
```

### 7. User Journey (使用者旅程)

```mermaid
journey
    title 使用者購物旅程
    section 瀏覽
      打開網站: 5: 使用者
      搜尋商品: 4: 使用者
      查看商品: 5: 使用者
    section 購買
      加入購物車: 5: 使用者
      結帳: 3: 使用者, 系統
      付款: 4: 使用者, 金流
    section 收貨
      等待出貨: 2: 使用者
      收到商品: 5: 使用者
```

## 樣式設定

### 主題

```mermaid
%%{init: {'theme': 'dark'}}%%
graph LR
    A --> B
```

可用主題: `default`, `dark`, `forest`, `neutral`

### 自訂顏色

```mermaid
graph LR
    A[Start]:::green --> B[Process]:::blue --> C[End]:::red
    
    classDef green fill:#9f6,stroke:#333
    classDef blue fill:#69f,stroke:#333
    classDef red fill:#f66,stroke:#333
```

## 最佳實踐

1. **保持簡潔** — 一張圖說明一件事
2. **適當分組** — 使用 `subgraph` 組織相關元素
3. **一致的方向** — TD (上到下) 或 LR (左到右)
4. **清楚的標籤** — 節點和連線都要有意義
5. **控制大小** — 太大的圖拆成多張

## 輸出格式

提供圖表時會包含：

1. **Mermaid 程式碼** — 可複製貼上
2. **說明** — 圖表解釋
3. **替代方案** — 如果有其他呈現方式
4. **樣式建議** — 顏色和主題選項

## 哪裡可以渲染

- GitHub Markdown (原生支援)
- GitLab Markdown (原生支援)
- Notion (原生支援)
- VS Code (Markdown Preview Mermaid 擴充)
- [Mermaid Live Editor](https://mermaid.live)
- Confluence (需安裝插件)

## 相關 Skills

- `/planner` - RFC 中使用架構圖
- `/doc-updater` - 文檔中嵌入圖表
