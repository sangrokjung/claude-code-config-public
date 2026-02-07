---
allowed-tools: Bash(npm:*), Bash(npx:*), Bash(python:*), Bash(go:*), Bash(cargo:*), Bash(make:*), Bash(git:*), Bash(rm:*), Read, Edit, Grep, Glob
description: 새 컨텍스트에서 철저한 검증 (/clear 후 실행)
argument-hint: [의도 설명 - handoff.md 없으면 필수]
---

## Task

### 0단계: 환경 및 컨텍스트 수집
다음을 순서대로 실행:

1. `git status --short` - 변경사항 확인 (없으면 "변경사항 없음" 안내 후 중단)
2. `git diff --name-only` - 변경된 파일 목록
3. `git diff --stat` - 변경 통계
4. Read 도구로 `.claude/handoff.md` 읽기 (없으면 무시)
5. Read 도구로 CLAUDE.md, spec.md, prompt_plan.md 읽기 (있는 것만)

**프로젝트 타입 확인 (Read 도구로 파일 존재 확인):**
- package.json 있으면 → Node.js
- requirements.txt 또는 pyproject.toml 있으면 → Python
- go.mod 있으면 → Go
- Cargo.toml 있으면 → Rust
- Makefile 있으면 → Make

### 1단계: 의도 파악
- handoff.md 있으면 → handoff.md 기반
- handoff.md 없고 $ARGUMENTS 있으면 → $ARGUMENTS 기반
- **둘 다 없으면** → 다음 안내 후 중단:
  ```
  ⚠️ 의도를 알 수 없습니다.
  
  다음 중 하나를 선택하세요:
  1. /verify "변경 의도 설명" - 의도 직접 입력
  2. 이전 세션으로 돌아가서 /handoff 실행
  ```

### 2단계: 코드 리뷰 (think hard)
`git diff` 실행해서 변경 내용 전체 확인 후:
- 의도대로 구현됐는지 확인
- 로직 오류 체크
- 엣지 케이스 처리 확인
- 불필요한 코드 (console.log, print, 주석, dead code)
- 보안 취약점 체크

### 3단계: 자동화 검증 (프로젝트 타입별)

**Node.js (package.json 있을 때):**
```bash
npm run build
npm test
npm run lint
npm run typecheck
```
(scripts에 없는 명령어는 스킵)

**Python (requirements.txt 또는 pyproject.toml 있을 때):**
```bash
python -m pytest
python -m flake8 .
python -m mypy .
```
(설치 안 된 도구는 스킵)

**Go (go.mod 있을 때):**
```bash
go build ./...
go test ./...
```

**Rust (Cargo.toml 있을 때):**
```bash
cargo build
cargo test
```

**Makefile 있을 때:**
```bash
make test
```

### 4단계: 결과 보고

**Critical (커밋 금지):**
- 빌드 실패
- 테스트 실패
- 보안 취약점

**Warning (권장 수정):**
- 린트 에러
- 타입 에러
- 불필요한 코드

**Info:**
- 개선 제안

### 5단계: Critical 있을 때
```
❌ Critical 이슈 발견. 커밋 전 수정 필요:

[이슈 목록]

수정 후 재검증:
1. 이 세션에서 수정 (단순 에러) → /verify "수정 내용"
2. 복잡한 수정 → /handoff → /clear → /verify
```

### 6단계: 통과 시
1. `rm .claude/handoff.md` 실행 (파일 있으면)
2. 안내:
```
✅ 검증 통과

다음 단계:
/commit-push-pr
```
