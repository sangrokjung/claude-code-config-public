---
allowed-tools: Bash(npm:*), Bash(npx:*), Bash(grep:*), Bash(git:*), Read, Glob
description: OWASP 기반 보안 검토
argument-hint: [파일/디렉토리] [--quick] [--owasp] [--deps] [--report markdown|json]
---

## Task

### 0단계: 파라미터 파싱
- `[경로]`: 특정 파일/디렉토리
- `--quick`: 변경 파일만 빠른 스캔
- `--owasp`: OWASP Top 10 상세 검토
- `--deps`: 의존성 취약점 검사
- `--report [형식]`: 리포트 생성

### 1단계: 스캔 대상 식별

**전체 스캔:**
- 모든 소스 파일

**--quick (변경 파일만):**
```bash
git diff --name-only | grep -E '\.(ts|tsx|js|jsx|py|go)$'
```

### 2단계: 정적 분석

**패턴 기반 취약점 탐지:**

| 카테고리 | 패턴 | 심각도 |
|----------|------|--------|
| SQL Injection | `query(` + 문자열 연결 | 🔴 Critical |
| XSS | `innerHTML`, `dangerouslySetInnerHTML` | 🔴 Critical |
| Command Injection | `exec(`, `spawn(` + 사용자 입력 | 🔴 Critical |
| Hardcoded Secret | `apiKey = "`, `secret = "`, `password = "` | 🔴 Critical |
| 평문 비밀번호 | `password:` without hash | 🔴 Critical |
| 약한 해시 | `md5(`, `sha1(` | 🟠 High |
| 인증 없는 API | route without auth middleware | 🟠 High |
| IDOR | `params.id` 직접 사용 | 🟠 High |
| 민감 데이터 로깅 | `console.log` + password/token | 🟡 Medium |

### 3단계: OWASP Top 10 체크 (--owasp)

| # | 카테고리 | 체크 항목 |
|---|----------|-----------|
| A01 | Broken Access Control | 인증/권한 검사 |
| A02 | Cryptographic Failures | 암호화/해시 |
| A03 | Injection | SQL, XSS, Command |
| A04 | Insecure Design | 보안 설계 패턴 |
| A05 | Security Misconfiguration | DEBUG, CORS |
| A06 | Vulnerable Components | 취약 패키지 |
| A07 | Auth Failures | 비밀번호, 세션 |
| A08 | Data Integrity | 서명 검증 |
| A09 | Logging Failures | 민감 데이터 로깅 |
| A10 | SSRF | URL 검증 |

### 4단계: 의존성 취약점 (--deps)

**Node.js:**
```bash
npm audit --json
```

**Python:**
```bash
pip-audit --format json
```

### 5단계: 출력

**기본 출력:**
```
════════════════════════════════════════════════════════════════
🔒 Security Review Report
════════════════════════════════════════════════════════════════

스캔 대상: N개 파일
발견된 이슈: N개 (Critical: X, High: Y, Medium: Z)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔴 [Critical] SQL Injection (A03)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
위치: src/api/users.ts:34

코드:
> 34 |   const result = await db.query(`SELECT * FROM users WHERE id = '${id}'`);

위험: 사용자 입력이 SQL 쿼리에 직접 삽입됨
공격 예시: id = "'; DROP TABLE users; --"

수정 방법:
```typescript
const result = await db.query('SELECT * FROM users WHERE id = $1', [id]);
```

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔴 [Critical] Hardcoded Secret (A02)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
위치: src/config/auth.ts:12

코드:
> 12 |   jwtSecret: 'my-super-secret-key-12345',

위험: 비밀 키가 소스 코드에 노출됨

수정 방법:
```typescript
jwtSecret: process.env.JWT_SECRET,
```

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

════════════════════════════════════════════════════════════════
의존성 취약점 (npm audit)
════════════════════════════════════════════════════════════════

┌──────────────────────────────────────────────────────────────┐
│  심각도   패키지              버전      취약점   권장 버전    │
├──────────────────────────────────────────────────────────────┤
│  🔴 Crit lodash              4.17.19   CVE-2021  4.17.21    │
│  🟠 High  minimist           1.2.5     CVE-2022  1.2.6      │
└──────────────────────────────────────────────────────────────┘

수정 명령어:
  npm audit fix

════════════════════════════════════════════════════════════════
요약
════════════════════════════════════════════════════════════════
🔴 Critical: N개 - 커밋 전 반드시 수정
🟠 High: N개 - 수정 권장
🟡 Medium: N개 - 검토 필요

커밋 권고: ❌ BLOCKED (Critical 이슈 존재)
════════════════════════════════════════════════════════════════
```

**OWASP 상세 (--owasp):**
```
════════════════════════════════════════════════════════════════
🛡️ OWASP Top 10 Security Assessment
════════════════════════════════════════════════════════════════

┌──────────────────────────────────────────────────────────────┐
│  #   카테고리                        상태    이슈           │
├──────────────────────────────────────────────────────────────┤
│ A01  Broken Access Control          🟡      2              │
│ A02  Cryptographic Failures         🔴      1              │
│ A03  Injection                      🔴      2              │
│ A04  Insecure Design                ✅      0              │
│ A05  Security Misconfiguration      🟡      1              │
│ A06  Vulnerable Components          🟠      3              │
│ A07  Auth Failures                  ✅      0              │
│ A08  Data Integrity Failures        ✅      0              │
│ A09  Logging Failures               🟡      1              │
│ A10  SSRF                           ✅      0              │
└──────────────────────────────────────────────────────────────┘

전체 점수: 65/100 (개선 필요)
════════════════════════════════════════════════════════════════
```
