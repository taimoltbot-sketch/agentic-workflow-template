---
name: security-review
description: 安全審查 - OWASP Top 10, Secrets 掃描, 依賴漏洞檢測
user-invocable: true
metadata: {"moltbot":{"emoji":"🛡️"}}
---

# Security Review Skill

深度安全審查，專注於發現潛在的安全漏洞。

## 觸發方式

```
/security-review [檔案或目錄]
```

## 審查範圍

### 1. OWASP Top 10 (2021)

#### A01: Broken Access Control
```python
# ❌ IDOR 漏洞
@router.get("/users/{user_id}")
async def get_user(user_id: int):
    return await db.get_user(user_id)  # 沒驗證權限！

# ✅ 正確
@router.get("/users/{user_id}")
async def get_user(user_id: int, current_user: User = Depends(get_current_user)):
    if user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(403, "Not authorized")
    return await db.get_user(user_id)
```

#### A02: Cryptographic Failures
```python
# ❌ 弱雜湊
password_hash = hashlib.md5(password.encode()).hexdigest()

# ✅ 使用 bcrypt
from passlib.hash import bcrypt
password_hash = bcrypt.hash(password)
```

#### A03: Injection
```python
# ❌ SQL Injection
query = f"SELECT * FROM users WHERE name = '{name}'"

# ✅ Parameterized Query
query = "SELECT * FROM users WHERE name = :name"
db.execute(text(query), {"name": name})
```

#### A04: Insecure Design
- 是否有適當的 rate limiting？
- 是否有 CAPTCHA 防機器人？
- 是否有密碼嘗試次數限制？

#### A05: Security Misconfiguration
```python
# ❌ Debug mode in production
app = FastAPI(debug=True)

# ❌ CORS 全開
app.add_middleware(CORSMiddleware, allow_origins=["*"])

# ✅ 限制 CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://myapp.com"],
    allow_methods=["GET", "POST"],
)
```

#### A06: Vulnerable Components
- 檢查 `requirements.txt` / `package.json` 的依賴
- 使用 `pip-audit` / `npm audit`

#### A07: Authentication Failures
```python
# ❌ 洩漏使用者是否存在
if not user:
    raise HTTPException(404, "User not found")
if not verify_password(password, user.password):
    raise HTTPException(401, "Wrong password")

# ✅ 統一錯誤訊息
if not user or not verify_password(password, user.password):
    raise HTTPException(401, "Invalid credentials")
```

#### A08: Software and Data Integrity
- 驗證外部輸入的完整性
- 使用 Content-Security-Policy

#### A09: Logging and Monitoring
```python
# ✅ 記錄安全相關事件
logger.warning(f"Failed login attempt for {email} from {ip}")
logger.info(f"User {user_id} accessed sensitive data")
```

#### A10: SSRF (Server-Side Request Forgery)
```python
# ❌ 直接使用使用者輸入的 URL
response = requests.get(user_provided_url)

# ✅ 驗證 URL
from urllib.parse import urlparse

def is_safe_url(url: str) -> bool:
    parsed = urlparse(url)
    return parsed.scheme in ("http", "https") and \
           parsed.netloc not in ("localhost", "127.0.0.1", "0.0.0.0")
```

### 2. Secrets 掃描

檢查是否有硬編碼的敏感資訊：

```python
# ❌ 硬編碼的 secrets
API_KEY = "sk-1234567890abcdef"
DATABASE_URL = "postgresql://user:password@localhost/db"

# ✅ 使用環境變數
API_KEY = os.getenv("API_KEY")
DATABASE_URL = os.getenv("DATABASE_URL")
```

**掃描模式：**
- API Keys: `sk-`, `api_key`, `apikey`
- AWS: `AKIA`, `aws_secret`
- JWT: `eyJ`
- Private Keys: `-----BEGIN`
- Passwords: `password=`, `passwd=`

### 3. 依賴漏洞

```bash
# Python
pip-audit
safety check

# Node.js
npm audit
pnpm audit
```

### 4. 安全 Headers

```python
# ✅ 建議的 security headers
from starlette.middleware import Middleware
from starlette.middleware.httpsredirect import HTTPSRedirectMiddleware

app = FastAPI(middleware=[
    Middleware(HTTPSRedirectMiddleware)
])

@app.middleware("http")
async def add_security_headers(request, call_next):
    response = await call_next(request)
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["X-XSS-Protection"] = "1; mode=block"
    response.headers["Strict-Transport-Security"] = "max-age=31536000"
    return response
```

## 輸出格式

```markdown
## Security Review Report

### 🔴 Critical (需立即修復)
1. **SQL Injection** in `app/api/search.py:34`
2. **Hardcoded API Key** in `app/config.py:12`

### 🟠 High (應儘快修復)
1. **Missing Rate Limiting** on `/auth/login`
2. **CORS Misconfiguration** allows all origins

### 🟡 Medium (計畫修復)
1. **Missing Security Headers**
2. **Outdated Dependency** - lodash 4.17.20 (CVE-2021-23337)

### 🟢 Low (建議改善)
1. **Missing CAPTCHA** on registration form

### ✅ Passed Checks
- No hardcoded passwords found
- HTTPS enforced
- Proper authentication on sensitive endpoints
```

## Plane 整合

發現 Critical/High 問題時：
1. Block PR
2. 在 Plane 建立 Security Issue
3. 設定為 High Priority

## 相關 Skills

- `/code-review` - 一般程式碼審查
- `/build-fix` - 修復發現的問題
