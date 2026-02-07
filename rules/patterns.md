# Common Patterns

## API Response Format

```typescript
interface ApiResponse<T> {
  success: boolean
  data?: T
  error?: string
  meta?: {
    total: number
    page: number
    limit: number
  }
}
```

## Custom Hooks Pattern

```typescript
export function useDebounce<T>(value: T, delay: number): T {
  const [debouncedValue, setDebouncedValue] = useState<T>(value)

  useEffect(() => {
    const handler = setTimeout(() => setDebouncedValue(value), delay)
    return () => clearTimeout(handler)
  }, [value, delay])

  return debouncedValue
}
```

## Repository Pattern

```typescript
interface Repository<T> {
  findAll(filters?: Filters): Promise<T[]>
  findById(id: string): Promise<T | null>
  create(data: CreateDto): Promise<T>
  update(id: string, data: UpdateDto): Promise<T>
  delete(id: string): Promise<void>
}
```

## Static Files & Middleware (Next.js i18n)

`/public/` 폴더에 새 파일 형식 추가 시 미들웨어 matcher 업데이트 필요:

```typescript
// src/middleware.ts
export const config = {
  matcher: [
    // 정적 파일 확장자 제외 (mp4, webm 등 새 형식 추가 시 여기에 추가)
    '/((?!_next/static|_next/image|favicon.ico|api|.*\\.(?:svg|png|jpg|jpeg|gif|webp|mp4|webm)$).*)',
  ],
}
```

**증상**: `/public/videos/xxx.mp4` 접근 시 404 또는 i18n 리다이렉트
**원인**: next-intl 미들웨어가 해당 경로를 라우트로 처리
**해결**: matcher에서 해당 확장자 제외

## Next.js 15 Layout Structure (CRITICAL)

Next.js App Router에서 `<html>`/`<body>` 태그는 **하나의 레이아웃에만** 존재해야 함:

```
✅ 올바른 구조:
src/app/layout.tsx        → <html><body>{children}</body></html>
src/app/[locale]/layout.tsx → <div>{children}</div>  (html/body 없음!)

❌ 잘못된 구조:
src/app/layout.tsx        → <html><body>{children}</body></html>
src/app/[locale]/layout.tsx → <html><body>{children}</body></html>  (중복!)
```

**증상**: React Hydration Error #418, 빈 화면
**원인**: 중첩된 html/body 태그로 인한 서버/클라이언트 HTML 불일치
**해결**: 루트 레이아웃에만 html/body 유지, nested 레이아웃은 div 사용

## React 19 Hydration & suppressHydrationWarning

React 19는 hydration 검사가 더 엄격해짐. 브라우저 확장 프로그램 등으로 인한 예상치 못한 불일치 방지:

```typescript
// src/app/layout.tsx
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html suppressHydrationWarning>
      <body suppressHydrationWarning>{children}</body>
    </html>
  )
}
```

**주의**: suppressHydrationWarning은 직접 children에만 적용됨 (하위 컴포넌트 전파 안됨)

## Skeleton Projects

When implementing new functionality:
1. Search for battle-tested skeleton projects
2. Use parallel agents to evaluate options:
   - Security assessment
   - Extensibility analysis
   - Relevance scoring
   - Implementation planning
3. Clone best match as foundation
4. Iterate within proven structure
