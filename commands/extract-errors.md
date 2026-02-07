---
allowed-tools: Bash(npm:*), Bash(npx:*), Bash(python:*), Bash(go:*), Bash(cargo:*), Bash(cat:*), Bash(grep:*), Read, Glob
description: 에러 로그 자동 추출, 분류, 분석
argument-hint: [--from 파일] [--type typescript|test|lint|runtime] [--format json] [--history]
---

## Task

### 0단계: 파라미터 파싱
- `--from [파일]`: 특정 로그 파일에서 추출
- `--type [타입]`: 특정 에러 타입만
- `--format json`: JSON 형식 출력
- `--history`: 에러 히스토리 조회

### 1단계: 에러 소스 수집

**기본 (--from 없을 때):**
1. 최근 npm/yarn 출력 캐시 확인
2. 빌드 로그: `.next/build-error`, `dist/build.log`
3. 테스트 결과: jest, vitest 출력
4. TypeScript: `npx tsc --noEmit 2>&1`
5. ESLint: `npx eslint . 2>&1`

**--from 지정 시:**
- 해당 파일 읽기

### 2단계: 에러 파싱 & 추출

각 에러에서 추출:
- 에러 타입 (typescript, test, lint, runtime)
- 에러 코드 (TS2304, no-unused-vars 등)
- 파일 경로 & 라인 번호
- 에러 메시지
- 스택 트레이스 (있으면)
- 관련 코드 스니펫 (±3줄)

### 3단계: 분류

**심각도:**
- 🔴 Critical: 빌드 실패, 런타임 에러
- 🟠 Error: 테스트 실패, 타입 에러
- 🟡 Warning: 린트 경고

**자동 수정 가능 여부:**

| Fixable ✅ | Manual ❌ |
|------------|----------|
| import 누락 (TS2304) | 로직 에러 |
| 린트 포맷 | 테스트 assertion |
| 미사용 변수 | 보안 취약점 |
| 누락된 return | 순환 의존성 |

### 4단계: 출력

**기본 형식:**
```
════════════════════════════════════════════════════════════════
🔍 Error Extraction 결과
════════════════════════════════════════════════════════════════

발견된 에러: N개 (Critical: X, Error: Y, Warning: Z)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔴 [Critical] TypeScript TS2304
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
위치: src/auth/login.ts:15:23
메시지: Cannot find name 'useState'

코드:
  14 | export function LoginForm() {
> 15 |   const [email, setEmail] = useState('');
     |                             ^^^^^^^^
  16 |   const [password, setPassword] = useState('');

원인: React hook import 누락
Fixable: ✅ Yes

수정 명령어:
  import { useState } from 'react';

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[다음 에러...]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

════════════════════════════════════════════════════════════════
요약
════════════════════════════════════════════════════════════════
자동 수정 가능: X개
  /verify-loop으로 자동 수정 가능

수동 수정 필요: Y개
  각 에러의 제안 사항 참고
════════════════════════════════════════════════════════════════
```

**JSON 형식 (--format json):**
```json
{
  "timestamp": "2026-02-01T15:30:00Z",
  "summary": {
    "total": 5,
    "critical": 1,
    "error": 3,
    "warning": 1,
    "fixable": 2,
    "manual": 3
  },
  "errors": [
    {
      "id": "err-001",
      "type": "typescript",
      "code": "TS2304",
      "severity": "critical",
      "file": "src/auth/login.ts",
      "line": 15,
      "column": 23,
      "message": "Cannot find name 'useState'",
      "fixable": true,
      "fix": {
        "type": "import",
        "code": "import { useState } from 'react';"
      }
    }
  ]
}
```

**히스토리 (--history):**
```
════════════════════════════════════════════════════════════════
📊 에러 히스토리 (최근 7일)
════════════════════════════════════════════════════════════════

날짜        TypeScript  Test   Lint   Runtime   Total
─────────────────────────────────────────────────────
02-01       3          2      5      0         10
01-31       5          1      3      1         10
...

가장 빈번한 에러:
  1. TS2304 (import 누락) - 8회
  2. no-unused-vars - 6회

💡 학습 제안:
  - import 자동 추가 설정 권장
════════════════════════════════════════════════════════════════
```
