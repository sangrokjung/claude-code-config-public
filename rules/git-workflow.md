# Git Workflow

## Commit Message Format

```
<type>: <description>

<optional body>
```

Types: feat, fix, refactor, docs, test, chore, perf, ci

Note: Attribution disabled globally via ~/.claude/settings.json.

## Pull Request Workflow

When creating PRs:
1. Analyze full commit history (not just latest commit)
2. Use `git diff [base-branch]...HEAD` to see all changes
3. Draft comprehensive PR summary
4. Include test plan with TODOs
5. Push with `-u` flag if new branch

## Feature Implementation Workflow

1. **Plan First**
   - Use **planner** agent to create implementation plan
   - Identify dependencies and risks
   - Break down into phases

2. **TDD Approach**
   - Use **tdd-guide** agent
   - Write tests first (RED)
   - Implement to pass tests (GREEN)
   - Refactor (IMPROVE)
   - Verify 80%+ coverage

3. **Code Review**
   - Use **code-reviewer** agent immediately after writing code
   - Address CRITICAL and HIGH issues
   - Fix MEDIUM issues when possible

4. **Commit & Push**
   - Detailed commit messages
   - Follow conventional commits format

## Post-Dev Workflow (v4)

### 개발 완료 후 표준 워크플로우
```
/orchestrate (선택) → /worktree-start → 개발 → /handoff
→ /clear → /verify-loop → /commit-push-pr --merge
→ /web-checklist → /sync-docs → /worktree-cleanup
```

### 단계별 설명

1. **`/handoff`** - 개발 의도 문서화
   - 다음 검증 세션을 위한 컨텍스트 기록
   - 테스트 필요 사항, 주의점 명시

2. **`/clear`** - Context Bias 제거
   - 새 세션 시작으로 선입견 없는 검증

3. **`/verify-loop`** - 자동 재검증 (3회)
   - 빌드, 타입, 린트, 테스트 검증
   - 실패 시 자동 수정 후 재시도
   - 3회 실패 시 `/learn --from-error` 제안

4. **`/commit-push-pr --merge`** - 커밋 & PR & 머지
   - 자동 체크포인트 생성
   - PR 생성 및 머지

5. **`/web-checklist`** - 웹 테스트 체크리스트
   - 변경 영역 기반 수동 테스트 항목 생성
   - 환경별 확인 (localhost, staging, prod)

6. **`/sync-docs`** - 문서 동기화
   - prompt_plan.md, spec.md, CLAUDE.md 업데이트

### 병렬 개발 (워크트리)

```bash
# 병렬 계획 확인
/orchestrate --dry-run

# 워크트리 생성
/worktree-start [name]

# PR 머지 후 정리
/worktree-cleanup [name]
```

### 학습 시스템

```bash
# 에러에서 패턴 추출
/learn --from-error

# 세션에서 패턴 추출
/learn --from-session

# 학습 기록 조회
/learn --list
```

### 체크포인트 관리

```bash
# 상태 저장
/checkpoint save "기능완료"

# 복원
/checkpoint restore "기능완료"

# 목록
/checkpoint list
```
