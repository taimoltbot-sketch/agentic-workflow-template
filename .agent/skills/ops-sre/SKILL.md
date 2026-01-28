---
name: ops-sre
description: 維運監控 - 讀取 SigNoz/監控系統，分析效能問題，建議優化
user-invocable: true
metadata: {"moltbot":{"emoji":"📊","requires":{"env":["SIGNOZ_ENDPOINT"]}}}
---

# Ops SRE Skill

Day 2 維運能力 - 監控、分析、優化。

## 觸發方式

```
/ops-sre [分析類型]
```

分析類型：
- `performance` - 效能分析
- `errors` - 錯誤分析
- `slow-queries` - 慢查詢分析
- `health` - 健康檢查

## 功能

### 1. 效能分析

從 SigNoz 或其他 APM 讀取：
- Request latency (P50, P95, P99)
- Throughput (requests/sec)
- Error rate
- CPU/Memory usage

```
📊 Performance Summary (Last 24h)

Endpoint            | P50   | P95   | P99   | RPS   | Errors
--------------------|-------|-------|-------|-------|--------
GET /api/users      | 45ms  | 120ms | 350ms | 150   | 0.1%
POST /api/orders    | 200ms | 800ms | 2.5s  | 50    | 0.5%  ⚠️
GET /api/products   | 30ms  | 80ms  | 150ms | 300   | 0.0%

⚠️ POST /api/orders P99 > 2s - 需要調查
```

### 2. 慢查詢分析

```sql
-- Top 5 Slow Queries

| Query                                    | Avg Time | Calls |
|------------------------------------------|----------|-------|
| SELECT * FROM orders WHERE user_id = ... | 850ms    | 1200  |
| SELECT * FROM products WHERE ...         | 320ms    | 5000  |

建議:
1. orders.user_id 加上索引
2. products query 考慮加 LIMIT
```

### 3. 錯誤分析

```
🔴 Error Summary (Last 24h)

Error Type                  | Count | First Seen | Last Seen
----------------------------|-------|------------|----------
ConnectionRefusedError      | 45    | 2h ago     | 5m ago
ValidationError             | 120   | 12h ago    | 1m ago
TimeoutError                | 8     | 6h ago     | 2h ago

Top Error: ConnectionRefusedError
- Most common in: app/services/external_api.py:34
- Likely cause: External service unavailable
- Suggested action: Add retry logic with backoff
```

### 4. 健康檢查

```
🏥 System Health

Component        | Status | Details
-----------------|--------|--------------------
API Server       | ✅     | 3 replicas running
PostgreSQL       | ✅     | 2.3GB / 10GB used
Redis            | ✅     | 128MB / 1GB used
External API     | ⚠️     | 95% availability
Background Jobs  | ✅     | Queue depth: 12
```

## 優化建議

### 資料庫優化

```sql
-- 建議新增的索引
CREATE INDEX CONCURRENTLY idx_orders_user_id 
ON orders(user_id);

CREATE INDEX CONCURRENTLY idx_orders_created_at 
ON orders(created_at DESC);
```

### 快取策略

```python
# 建議快取的查詢
@cache(ttl=300)  # 5 分鐘
async def get_product_list():
    ...

# 建議的 cache key pattern
cache_key = f"user:{user_id}:orders:page:{page}"
```

### 架構建議

- 考慮讀寫分離
- 熱門資料預載入
- 非同步處理長時間操作

## 整合

### SigNoz Query
```bash
# 查詢最近 1 小時的 P99 latency
curl "$SIGNOZ_ENDPOINT/api/v3/query" \
  -H "Authorization: Bearer $SIGNOZ_TOKEN" \
  -d '{"query": "percentile(duration, 99)"}'
```

### Plane 整合

發現效能問題時：
- 自動在 Plane 建立 Issue
- 標記為 `performance`, `tech-debt`
- 設定適當優先級

## 相關 Skills

- `/doc-updater` - 更新效能相關文件
- `/build-fix` - 修復發現的問題
