---
name: frontend-patterns
description: React/Next.js 前端開發最佳實踐 - Component patterns, state management, testing
user-invocable: false
metadata: {"moltbot":{"emoji":"⚛️"}}
---

# Frontend Patterns (React/Next.js)

這是一個 Context Skill，由 `/tdd` 自動載入。

## 技術棧

- **Framework**: Next.js 14+ (App Router)
- **Styling**: Tailwind CSS
- **State**: Zustand (簡單) / TanStack Query (server state)
- **Forms**: React Hook Form + Zod
- **Testing**: Vitest + Testing Library
- **Package Manager**: pnpm

## 專案結構

```
frontend/
├── src/
│   ├── app/                    # Next.js App Router
│   │   ├── layout.tsx
│   │   ├── page.tsx
│   │   ├── (auth)/             # Route groups
│   │   │   ├── login/
│   │   │   └── register/
│   │   └── dashboard/
│   ├── components/
│   │   ├── ui/                 # Primitive components
│   │   │   ├── Button.tsx
│   │   │   ├── Input.tsx
│   │   │   └── Modal.tsx
│   │   ├── forms/              # Form components
│   │   │   └── LoginForm.tsx
│   │   └── layouts/            # Layout components
│   │       └── Sidebar.tsx
│   ├── hooks/                  # Custom hooks
│   │   ├── useAuth.ts
│   │   └── useUser.ts
│   ├── lib/                    # Utilities
│   │   ├── api.ts              # API client
│   │   ├── utils.ts
│   │   └── validators.ts       # Zod schemas
│   ├── stores/                 # Zustand stores
│   │   └── authStore.ts
│   └── types/                  # TypeScript types
│       └── api.ts
├── tests/
│   ├── components/
│   └── e2e/
├── package.json
├── tailwind.config.ts
└── tsconfig.json
```

## Component Patterns

### 1. Server vs Client Components

```tsx
// ✅ Server Component (default) - 資料獲取
// app/users/page.tsx
async function UsersPage() {
  const users = await fetchUsers(); // Server-side fetch
  return <UserList users={users} />;
}

// ✅ Client Component - 互動性
// components/ui/Button.tsx
'use client';

import { useState } from 'react';

export function Button({ onClick, children }) {
  const [loading, setLoading] = useState(false);
  // ...
}
```

### 2. Component Structure

```tsx
// components/forms/LoginForm.tsx
'use client';

import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';

const loginSchema = z.object({
  email: z.string().email('請輸入有效的 Email'),
  password: z.string().min(8, '密碼至少 8 個字元'),
});

type LoginFormData = z.infer<typeof loginSchema>;

interface LoginFormProps {
  onSuccess?: () => void;
}

export function LoginForm({ onSuccess }: LoginFormProps) {
  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm<LoginFormData>({
    resolver: zodResolver(loginSchema),
  });

  const onSubmit = async (data: LoginFormData) => {
    try {
      await login(data);
      onSuccess?.();
    } catch (error) {
      // Handle error
    }
  };

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
      <Input
        {...register('email')}
        type="email"
        placeholder="Email"
        error={errors.email?.message}
      />
      <Input
        {...register('password')}
        type="password"
        placeholder="密碼"
        error={errors.password?.message}
      />
      <Button type="submit" loading={isSubmitting}>
        登入
      </Button>
    </form>
  );
}
```

### 3. Primitive UI Components

```tsx
// components/ui/Input.tsx
import { forwardRef } from 'react';
import { cn } from '@/lib/utils';

interface InputProps extends React.InputHTMLAttributes<HTMLInputElement> {
  error?: string;
  label?: string;
}

export const Input = forwardRef<HTMLInputElement, InputProps>(
  ({ className, error, label, ...props }, ref) => {
    return (
      <div className="space-y-1">
        {label && (
          <label className="text-sm font-medium text-gray-700">
            {label}
          </label>
        )}
        <input
          ref={ref}
          className={cn(
            'w-full rounded-md border px-3 py-2',
            'focus:outline-none focus:ring-2 focus:ring-blue-500',
            error && 'border-red-500',
            className
          )}
          {...props}
        />
        {error && (
          <p className="text-sm text-red-500">{error}</p>
        )}
      </div>
    );
  }
);

Input.displayName = 'Input';
```

## State Management

### Zustand (Client State)

```tsx
// stores/authStore.ts
import { create } from 'zustand';
import { persist } from 'zustand/middleware';

interface AuthState {
  user: User | null;
  token: string | null;
  setAuth: (user: User, token: string) => void;
  logout: () => void;
}

export const useAuthStore = create<AuthState>()(
  persist(
    (set) => ({
      user: null,
      token: null,
      setAuth: (user, token) => set({ user, token }),
      logout: () => set({ user: null, token: null }),
    }),
    { name: 'auth-storage' }
  )
);
```

### TanStack Query (Server State)

```tsx
// hooks/useUsers.ts
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '@/lib/api';

export function useUsers() {
  return useQuery({
    queryKey: ['users'],
    queryFn: () => api.get('/users').then(res => res.data),
  });
}

export function useCreateUser() {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (data: CreateUserDto) => api.post('/users', data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['users'] });
    },
  });
}
```

## Testing Patterns

### Component Tests

```tsx
// tests/components/LoginForm.test.tsx
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { LoginForm } from '@/components/forms/LoginForm';

describe('LoginForm', () => {
  it('顯示驗證錯誤當輸入無效', async () => {
    render(<LoginForm />);
    
    await userEvent.click(screen.getByRole('button', { name: '登入' }));
    
    await waitFor(() => {
      expect(screen.getByText('請輸入有效的 Email')).toBeInTheDocument();
    });
  });

  it('提交表單當輸入有效', async () => {
    const onSuccess = vi.fn();
    render(<LoginForm onSuccess={onSuccess} />);
    
    await userEvent.type(screen.getByPlaceholderText('Email'), 'test@example.com');
    await userEvent.type(screen.getByPlaceholderText('密碼'), 'password123');
    await userEvent.click(screen.getByRole('button', { name: '登入' }));
    
    await waitFor(() => {
      expect(onSuccess).toHaveBeenCalled();
    });
  });
});
```

## UX Best Practices

### Loading States

```tsx
// 每個非同步操作都要有 loading 狀態
<Button loading={isSubmitting} disabled={isSubmitting}>
  {isSubmitting ? '處理中...' : '送出'}
</Button>
```

### Error Handling

```tsx
// 優雅的錯誤處理
{error && (
  <div className="rounded-md bg-red-50 p-4">
    <p className="text-sm text-red-800">{error.message}</p>
    <button onClick={retry} className="text-sm text-red-600 underline">
      重試
    </button>
  </div>
)}
```

### Optimistic Updates

```tsx
// 樂觀更新提升使用者體驗
const mutation = useMutation({
  mutationFn: updateTodo,
  onMutate: async (newTodo) => {
    await queryClient.cancelQueries({ queryKey: ['todos'] });
    const previous = queryClient.getQueryData(['todos']);
    queryClient.setQueryData(['todos'], (old) => [...old, newTodo]);
    return { previous };
  },
  onError: (err, newTodo, context) => {
    queryClient.setQueryData(['todos'], context.previous);
  },
});
```

## Commands

```bash
# 開發
pnpm dev

# 測試
pnpm test
pnpm test:e2e

# Lint
pnpm lint

# Build
pnpm build
```
