---
name: database-optimizer
description: 資料庫優化專家 - 效能調校、查詢優化、N+1 解決、快取架構、分區策略
user-invocable: true
metadata: {"moltbot":{"emoji":"🗄️"}}
---

# Database Optimizer Skill

專業的資料庫效能優化，涵蓋查詢分析、索引策略、快取設計。

## 觸發方式

```
/db-optimize [問題描述或查詢]
/db-optimize analyze    # 分析慢查詢
/db-optimize index      # 索引建議
/db-optimize n+1        # N+1 問題偵測
```

## 核心能力

### 🔍 查詢優化

#### Execution Plan 分析

```sql
-- PostgreSQL
EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) 
SELECT * FROM orders WHERE user_id = 123;

-- MySQL
EXPLAIN ANALYZE
SELECT * FROM orders WHERE user_id = 123;
```

**看什麼：**
- `Seq Scan` vs `Index Scan` — 是否用到索引
- `cost` — 預估成本
- `actual time` — 實際執行時間
- `rows` — 預估 vs 實際行數差距

#### 常見優化模式

```sql
-- ❌ 不用索引的查詢
SELECT * FROM users WHERE LOWER(email) = 'test@example.com';

-- ✅ 使用 functional index
CREATE INDEX idx_users_email_lower ON users (LOWER(email));
SELECT * FROM users WHERE LOWER(email) = 'test@example.com';
```

```sql
-- ❌ SELECT * 取太多欄位
SELECT * FROM orders WHERE status = 'pending';

-- ✅ 只取需要的欄位
SELECT id, created_at, total FROM orders WHERE status = 'pending';
```

```sql
-- ❌ 在 WHERE 用函式
SELECT * FROM orders WHERE DATE(created_at) = '2024-01-15';

-- ✅ 用範圍查詢
SELECT * FROM orders 
WHERE created_at >= '2024-01-15' AND created_at < '2024-01-16';
```

### 📊 索引策略

#### 索引類型選擇

| 索引類型 | 適用場景 | PostgreSQL | MySQL |
|----------|----------|------------|-------|
| B-tree | 等值、範圍查詢 | 預設 | 預設 |
| Hash | 純等值查詢 | `USING hash` | N/A |
| GIN | JSONB, Array, 全文搜尋 | `USING gin` | N/A |
| GiST | 地理資料、範圍類型 | `USING gist` | N/A |
| Full-text | 全文搜尋 | tsvector | FULLTEXT |

#### 複合索引設計

```sql
-- 查詢: WHERE user_id = ? AND status = ? ORDER BY created_at DESC

-- ✅ 正確的索引順序: 等值 → 等值 → 排序
CREATE INDEX idx_orders_user_status_created 
ON orders (user_id, status, created_at DESC);
```

**規則：**
1. 等值條件的欄位放前面
2. 範圍條件的欄位放後面
3. ORDER BY 的欄位放最後
4. 高選擇性的欄位優先

#### Partial Index (部分索引)

```sql
-- 只索引 active 的資料
CREATE INDEX idx_users_active_email 
ON users (email) 
WHERE deleted_at IS NULL;
```

#### Covering Index (覆蓋索引)

```sql
-- 索引包含所有需要的欄位，避免 table lookup
CREATE INDEX idx_orders_covering
ON orders (user_id, status) 
INCLUDE (total, created_at);
```

### 🔄 N+1 問題解決

#### 偵測 N+1

```python
# ❌ N+1 問題: 1 + N 次查詢
users = await db.query(User).all()  # 1 次
for user in users:
    print(user.orders)  # N 次！
```

**偵測方法：**
- 開啟 SQL logging
- 使用 APM 工具 (DataDog, New Relic)
- 看到 pattern: 相同查詢重複 N 次

#### 解決方案

**1. Eager Loading (推薦)**
```python
# SQLAlchemy
users = await db.query(User).options(
    selectinload(User.orders)  # 2 次查詢: users + orders
).all()

# Django
users = User.objects.prefetch_related('orders').all()
```

**2. JOIN**
```python
users = await db.query(User).options(
    joinedload(User.orders)  # 1 次 JOIN 查詢
).all()
```

**3. Batch Query**
```python
user_ids = [u.id for u in users]
orders = await db.query(Order).filter(
    Order.user_id.in_(user_ids)
).all()
orders_by_user = groupby(orders, key=lambda o: o.user_id)
```

### 💾 快取架構

#### Multi-Tier Caching

```
┌─────────────────┐
│  L1: App Memory │  ← 最快, 容量小
│  (in-process)   │
├─────────────────┤
│  L2: Redis      │  ← 快, 共享
│  (distributed)  │
├─────────────────┤
│  L3: Database   │  ← 慢, 持久化
│  (buffer pool)  │
└─────────────────┘
```

#### 快取策略

| 策略 | 說明 | 適用場景 |
|------|------|----------|
| Cache-Aside | 讀取時檢查 cache | 通用 |
| Write-Through | 寫入同時更新 cache | 需要強一致性 |
| Write-Behind | 寫入後異步更新 | 寫入頻繁 |
| Refresh-Ahead | 過期前預先更新 | 熱門資料 |

```python
# Cache-Aside Pattern
async def get_user(user_id: int) -> User:
    # 1. 檢查 cache
    cached = await redis.get(f"user:{user_id}")
    if cached:
        return User.parse_raw(cached)
    
    # 2. 查詢資料庫
    user = await db.query(User).filter(User.id == user_id).first()
    
    # 3. 寫入 cache
    await redis.set(f"user:{user_id}", user.json(), ex=300)
    
    return user
```

#### Cache Invalidation

```python
# 更新時清除 cache
async def update_user(user_id: int, data: dict):
    await db.query(User).filter(User.id == user_id).update(data)
    await redis.delete(f"user:{user_id}")
    # 也清除相關的 cache
    await redis.delete(f"user:{user_id}:orders")
```

### 📈 分區策略

#### 時間分區 (最常用)

```sql
-- PostgreSQL 原生分區
CREATE TABLE orders (
    id SERIAL,
    created_at TIMESTAMP NOT NULL,
    user_id INT,
    total DECIMAL
) PARTITION BY RANGE (created_at);

-- 建立分區
CREATE TABLE orders_2024_01 PARTITION OF orders
    FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');
CREATE TABLE orders_2024_02 PARTITION OF orders
    FOR VALUES FROM ('2024-02-01') TO ('2024-03-01');
```

#### 分區策略選擇

| 策略 | 適用場景 |
|------|----------|
| Range | 時間序列、連續值 |
| List | 固定類別、地區 |
| Hash | 均勻分佈、無明顯分區鍵 |

### 📊 效能監控

#### PostgreSQL

```sql
-- 啟用 pg_stat_statements
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- 查看最慢的查詢
SELECT 
    query,
    calls,
    total_time / calls as avg_time_ms,
    rows / calls as avg_rows
FROM pg_stat_statements
ORDER BY total_time DESC
LIMIT 10;
```

#### 關鍵指標

| 指標 | 健康值 | 說明 |
|------|--------|------|
| Cache hit ratio | > 99% | `pg_stat_database.blks_hit / (blks_hit + blks_read)` |
| Index usage | > 95% | 避免 Sequential Scan |
| Connection usage | < 80% | 連線池別滿 |
| Lock waits | 接近 0 | 避免 blocking |

### 🔧 常見問題診斷

#### 慢查詢診斷流程

```
1. 找出慢查詢
   └── pg_stat_statements / slow_query_log

2. 分析執行計畫
   └── EXPLAIN ANALYZE

3. 檢查是否用到索引
   └── 看 Seq Scan vs Index Scan

4. 檢查統計資訊
   └── ANALYZE table_name

5. 設計/調整索引
   └── 根據查詢模式設計

6. 驗證改善
   └── 再次 EXPLAIN ANALYZE
```

## 輸出格式

```markdown
## Database Optimization Report

### 🔍 Analysis Summary
- Queries analyzed: 15
- Slow queries found: 3
- Missing indexes: 2
- N+1 patterns: 1

### 🔴 Critical Issues

#### 1. Slow Query (avg 2.5s)
**Query:** `SELECT * FROM orders WHERE user_id = ?`
**Issue:** Sequential scan on 1M rows
**Solution:** 
```sql
CREATE INDEX idx_orders_user_id ON orders (user_id);
```
**Expected improvement:** 2.5s → 5ms

### 🟡 Recommendations

#### 2. N+1 in UserService
**Location:** `app/services/user_service.py:45`
**Pattern:** Loading orders in loop
**Solution:** Use selectinload

### 📊 Performance Metrics
- Cache hit ratio: 98.5% (good)
- Index usage: 89% (⚠️ below target)
- Avg query time: 45ms
```

## 相關 Skills

- `/ops-sre` - 整體效能監控
- `/code-review` - 查詢程式碼審查
- `/backend-patterns` - ORM 最佳實踐
