---
allowed-tools: Bash(grep:*), Bash(find:*), Bash(git:*), Read, Glob
description: 반복 정제 코드베이스 탐색 (Explore 에이전트 강화)
argument-hint: "검색어" [--auto] [--interactive] [--depth N] [--scope 경로]
---

## Task

### 0단계: 파라미터 파싱
- `"검색어"`: 탐색 키워드
- `--auto`: 자동 모드 (피드백 없이 최선 추론)
- `--interactive`: 대화형 모드
- `--depth N`: 반복 정제 횟수 (기본: 2)
- `--scope 경로`: 특정 디렉토리 한정

### 1단계: 키워드 확장

입력 키워드에서 관련 키워드 자동 확장:

| 입력 | 확장 |
|------|------|
| auth | login, logout, session, jwt, token, authenticate |
| payment | checkout, order, cart, invoice, billing |
| database | query, model, schema, migration, connection |
| user | profile, account, member, customer |
| api | endpoint, route, handler, controller |

```
🔍 키워드 확장:
  입력: "인증 로직"
  확장: auth, login, authenticate, session, jwt, token
```

### 2단계: 넓은 검색 (Breadth)

**파일명 검색:**
```bash
find . -type f -name "*auth*" -o -name "*login*" -o -name "*session*"
```

**내용 검색:**
```bash
grep -rl "auth\|login\|session" --include="*.ts" --include="*.tsx"
```

**관련도 점수 계산:**
- 파일명 매칭: +30점
- 내용 매칭 (키워드 수): +10점/키워드
- 디렉토리 매칭: +20점
- import/export 빈도: +5점/건

### 3단계: 1차 필터링 & 요약

상위 15개 파일 선정:
1. 각 파일 첫 50줄 읽기
2. 구조 분석 (함수, 클래스, export)
3. 카테고리 분류

**카테고리:**
- core: 핵심 로직
- api: API 핸들러
- ui: 컴포넌트
- types: 타입 정의
- utils: 유틸리티
- test: 테스트

### 4단계: 관련도 평가

**자동 모드 (--auto):**
1. 파일 간 import 관계 분석
2. 함수 호출 그래프 생성
3. 핵심 파일 5개 자동 선정

**대화형 모드 (--interactive):**
```
상위 15개 파일 발견:

카테고리별 분포:
  - core: 4개
  - api: 3개
  - ui: 3개
  - types: 2개
  - test: 3개

선택:
  1. 전체 상세 로드
  2. 특정 카테고리만 (core, api, ...)
  3. 키워드 추가/제외
  4. 자동 최선 선택

입력:
```

### 5단계: 상세 로드 (Depth)

선정된 파일:
1. 전체 내용 로드
2. 연관 타입/인터페이스 로드
3. 테스트 파일 참조

### 6단계: 컨텍스트 구성

**파일 관계도:**
```
┌─────────────────────────────────────────────────────────────┐
│                    src/auth/index.ts                        │
│                          │                                  │
│         ┌────────────────┼────────────────┐                │
│         ▼                ▼                ▼                │
│   login.ts         session.ts        jwt.ts                │
│         │                │                │                │
│         └────────────────┼────────────────┘                │
│                          ▼                                  │
│              src/middleware/authGuard.ts                    │
└─────────────────────────────────────────────────────────────┘
```

**핵심 함수/클래스:**
```
┌──────────────────────────────────────────────────────────────┐
│ src/auth/index.ts                                            │
├──────────────────────────────────────────────────────────────┤
│ export class AuthService                                     │
│   - login(email, password): Promise<Session>                │
│   - logout(): void                                          │
│   - refreshSession(): Promise<Session>                      │
│                                                              │
│ 호출: src/api/auth.ts, src/hooks/useAuth.ts                 │
│ 의존: src/lib/supabase/auth.ts                              │
└──────────────────────────────────────────────────────────────┘
```

### 7단계: 출력

```
════════════════════════════════════════════════════════════════
🔍 Explore: "인증 로직"
════════════════════════════════════════════════════════════════

키워드 확장: auth, login, session, jwt, token

검색 결과: 45개 파일
필터링 후: 8개 핵심 파일

파일 관계도:
[관계도 출력]

핵심 파일:
┌──────────────────────────────────────────────────────────────┐
│ 1. src/auth/index.ts (core)                                  │
│    AuthService 클래스 - 인증 핵심 로직                        │
│    
│ 2. src/auth/login.ts (core)                                  │
│    authenticateUser() - 로그인 처리                          │
│    
│ 3. src/middleware/authGuard.ts (middleware)                  │
│    requireAuth() - 인증 미들웨어                             │
│    
│ 4. src/api/auth.ts (api)                                     │
│    POST /api/auth/login - API 엔드포인트                     │
│    
│ 5. src/types/auth.d.ts (types)                               │
│    User, Session, Token 타입                                 │
└──────────────────────────────────────────────────────────────┘

수정 영향 분석:
  src/auth/index.ts 수정 시:
    - 영향 파일: 8개
    - 테스트 재실행: 12개

════════════════════════════════════════════════════════════════
✅ 컨텍스트 준비 완료

이 컨텍스트로 작업 시작:
  "로그인 시 remember me 옵션 추가해줘"
════════════════════════════════════════════════════════════════
```

**자동 모드 (--auto) 출력:**
```
════════════════════════════════════════════════════════════════
🔍 Explore (Auto): "결제 시스템"
════════════════════════════════════════════════════════════════

[Phase 1-4 자동 실행...]

탐색 요약:
  검색 파일: 32개
  필터링 후: 8개
  로드됨: 5개

핵심 발견:
  1. 결제 처리 중앙화: src/payment/service.ts
  2. TossPayments 연동: src/payment/toss/client.ts
  3. 웹훅 처리: src/payment/webhook.ts

✅ 컨텍스트 로드됨

추가 탐색 필요하면:
  /explore "결제 시스템" --interactive
════════════════════════════════════════════════════════════════
```
