---
name: backend-patterns
description: Python/FastAPI 後端開發最佳實踐 - Clean Architecture, async patterns, testing
user-invocable: false
metadata: {"moltbot":{"emoji":"🐍"}}
---

# Backend Patterns (Python/FastAPI)

這是一個 Context Skill，由 `/tdd` 自動載入。

## 技術棧

- **Python**: 3.11+
- **Framework**: FastAPI
- **ORM**: SQLAlchemy 2.0 (async)
- **Validation**: Pydantic v2
- **Testing**: pytest + pytest-asyncio
- **Package Manager**: uv

## 專案結構 (Clean Architecture)

```
backend/
├── app/
│   ├── __init__.py
│   ├── main.py              # FastAPI app entry
│   ├── config.py            # Settings (pydantic-settings)
│   ├── api/
│   │   ├── __init__.py
│   │   ├── deps.py          # Dependencies (DB session, auth)
│   │   └── v1/
│   │       ├── __init__.py
│   │       ├── router.py    # API router aggregation
│   │       └── endpoints/
│   │           ├── auth.py
│   │           └── users.py
│   ├── core/
│   │   ├── security.py      # JWT, password hashing
│   │   └── exceptions.py    # Custom exceptions
│   ├── models/              # SQLAlchemy models
│   │   ├── __init__.py
│   │   ├── base.py          # Base model with common fields
│   │   └── user.py
│   ├── schemas/             # Pydantic schemas
│   │   ├── __init__.py
│   │   └── user.py
│   ├── services/            # Business logic
│   │   ├── __init__.py
│   │   └── user_service.py
│   └── db/
│       ├── __init__.py
│       ├── session.py       # Async session factory
│       └── migrations/      # Alembic
├── tests/
│   ├── conftest.py          # Fixtures
│   ├── test_api/
│   └── test_services/
├── pyproject.toml
└── alembic.ini
```

## Coding Standards

### 1. Async Everywhere

```python
# ✅ Good
async def get_user(db: AsyncSession, user_id: UUID) -> User | None:
    result = await db.execute(select(User).where(User.id == user_id))
    return result.scalar_one_or_none()

# ❌ Bad - blocking call
def get_user(db: Session, user_id: UUID) -> User | None:
    return db.query(User).filter(User.id == user_id).first()
```

### 2. Dependency Injection

```python
# deps.py
async def get_db() -> AsyncGenerator[AsyncSession, None]:
    async with async_session() as session:
        yield session

async def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: AsyncSession = Depends(get_db)
) -> User:
    # Validate token and return user
    ...

# endpoint
@router.get("/me")
async def get_me(user: User = Depends(get_current_user)):
    return user
```

### 3. Pydantic Schemas

```python
# schemas/user.py
from pydantic import BaseModel, EmailStr, Field
from datetime import datetime
from uuid import UUID

class UserBase(BaseModel):
    email: EmailStr
    name: str = Field(..., min_length=1, max_length=100)

class UserCreate(UserBase):
    password: str = Field(..., min_length=8)

class UserResponse(UserBase):
    id: UUID
    created_at: datetime
    
    model_config = {"from_attributes": True}
```

### 4. Error Handling

```python
# core/exceptions.py
from fastapi import HTTPException, status

class NotFoundError(HTTPException):
    def __init__(self, resource: str, id: str):
        super().__init__(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"{resource} with id {id} not found"
        )

class UnauthorizedError(HTTPException):
    def __init__(self, detail: str = "Not authenticated"):
        super().__init__(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=detail,
            headers={"WWW-Authenticate": "Bearer"}
        )
```

### 5. Service Layer

```python
# services/user_service.py
class UserService:
    def __init__(self, db: AsyncSession):
        self.db = db
    
    async def create_user(self, data: UserCreate) -> User:
        # Check existing
        existing = await self.get_by_email(data.email)
        if existing:
            raise ConflictError("User", data.email)
        
        # Create user
        user = User(
            email=data.email,
            name=data.name,
            hashed_password=hash_password(data.password)
        )
        self.db.add(user)
        await self.db.commit()
        await self.db.refresh(user)
        return user
```

## Testing Patterns

### Fixtures

```python
# conftest.py
import pytest
from httpx import AsyncClient
from app.main import app
from app.db.session import get_db

@pytest.fixture
async def client():
    async with AsyncClient(app=app, base_url="http://test") as ac:
        yield ac

@pytest.fixture
async def db_session():
    # Use test database
    async with async_test_session() as session:
        yield session
```

### Test Structure

```python
# tests/test_api/test_users.py
import pytest
from httpx import AsyncClient

@pytest.mark.asyncio
class TestUserAPI:
    async def test_create_user_success(self, client: AsyncClient):
        """建立使用者 - 成功"""
        response = await client.post("/api/v1/users", json={
            "email": "test@example.com",
            "name": "Test User",
            "password": "securepassword123"
        })
        assert response.status_code == 201
        data = response.json()
        assert data["email"] == "test@example.com"
        assert "id" in data
        assert "password" not in data  # Should not expose password
    
    async def test_create_user_duplicate_email(self, client: AsyncClient):
        """建立使用者 - Email 重複"""
        # First creation
        await client.post("/api/v1/users", json={...})
        # Duplicate
        response = await client.post("/api/v1/users", json={...})
        assert response.status_code == 409
```

## Database Patterns

### Migrations with Alembic

```bash
# 建立 migration
alembic revision --autogenerate -m "add users table"

# 執行 migration
alembic upgrade head

# Rollback
alembic downgrade -1
```

### Indexes

```python
# models/user.py
class User(Base):
    __tablename__ = "users"
    
    id = Column(UUID, primary_key=True, default=uuid4)
    email = Column(String(255), unique=True, nullable=False, index=True)
    created_at = Column(DateTime, default=func.now(), index=True)
```

## Commands

```bash
# 開發
uv run uvicorn app.main:app --reload

# 測試
uv run pytest -v --cov=app

# Lint
uv run ruff check app/
uv run mypy app/

# Format
uv run ruff format app/
```
