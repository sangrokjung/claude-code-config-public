---
allowed-tools: Bash(git:*), Read, Grep
description: 간단한 수정용 빠른 커밋 (한 줄 수정, 오타 등)
argument-hint: [커밋 메시지 - 필수]
---

## Task

### 0단계: 변경 규모 확인
1. `git diff --name-only` - 변경 파일 목록
2. `git diff --stat` - 변경 통계

**체크:**
- 변경 파일 3개 초과 또는 20줄 초과:
  ```
  ⚠️ 변경이 큽니다. 전체 워크플로우 권장:
  /handoff → /clear → /verify → /commit-push-pr
  
  그래도 빠른 커밋하려면 "계속"이라고 입력하세요.
  ```

### 1단계: 빠른 검증
`git diff`로 변경 내용 확인:
- 명백한 오류만 체크
- 문제 있으면 안내 후 중단

### 2단계: 커밋
**$ARGUMENTS 없으면:**
```
❌ 커밋 메시지가 필요합니다.

사용법: /quick-commit "fix: 오타 수정"
```
→ 중단

**$ARGUMENTS 있으면:**
```bash
git add -A
git commit -m "$ARGUMENTS"
git push
```

### 완료
```
✅ 빠른 커밋 완료: $ARGUMENTS
```
