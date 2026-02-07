---
allowed-tools: Bash(git:*), Read, Grep
description: PR 완료 후 Git Worktree 정리
argument-hint: [브랜치명 - 생략시 현재 워크트리]
---

## Task

### 0단계: 환경 확인

```bash
git rev-parse --git-dir
git worktree list
git branch --show-current
pwd
```

### 1단계: 정리 대상 결정

**$ARGUMENTS 있으면:**
- 해당 브랜치의 워크트리 찾기

**$ARGUMENTS 없으면:**
- 현재 디렉토리가 워크트리인지 확인
- 메인 레포면:
  ```
  ❓ 정리할 워크트리를 지정하세요.
  
  현재 워크트리 목록:
  [git worktree list 결과]
  
  사용법: /worktree-cleanup feature/auth
  ```
  → 중단

### 2단계: PR 상태 확인

```bash
gh pr view --json state,mergedAt 2>/dev/null
```

**PR이 머지됨:**
→ 정리 진행

**PR이 아직 열려있음:**
```
⚠️ PR이 아직 머지되지 않았습니다.

PR 상태: [Open/Draft]
PR URL: [URL]

옵션:
1. "계속" - 강제 정리 (변경사항 유실 주의)
2. "취소" - PR 머지 후 다시 시도
```

**PR 없음 (gh CLI 없거나 PR 미생성):**
```
⚠️ PR 상태를 확인할 수 없습니다.

변경사항이 push 되었는지 확인하세요:
  git log origin/[브랜치]..HEAD

옵션:
1. "계속" - 강제 정리
2. "취소" - 확인 후 다시 시도
```

### 3단계: 워크트리 정리

**현재 워크트리에서 실행 중이면:**
```
⚠️ 현재 워크트리에서는 정리할 수 없습니다.

메인 레포로 이동 후 실행하세요:
  cd [메인 레포 경로]
  /worktree-cleanup [브랜치명]
```
→ 중단

**메인 레포에서 실행:**
```bash
# 워크트리 제거
git worktree remove [워크트리 경로]

# 머지된 브랜치면 삭제
git branch -d [브랜치명]

# 원격 브랜치도 삭제 (머지된 경우)
git push origin --delete [브랜치명] 2>/dev/null || true
```

### 4단계: 완료 안내

```
════════════════════════════════════════
✅ 워크트리 정리 완료
════════════════════════════════════════

🗑️ 삭제된 워크트리: [경로]
🌿 삭제된 브랜치: [브랜치명]

남은 워크트리:
[git worktree list 결과]

다음 작업:
  /worktree-start [새 기능]
  또는
  /next-task

────────────────────────────────────────
💡 Tip: 주기적으로 /suggest-automation 으로
   반복 패턴을 자동화할 기회를 점검하세요.
════════════════════════════════════════
```

### 에러 처리

**워크트리에 커밋되지 않은 변경사항:**
```
❌ 커밋되지 않은 변경사항이 있습니다.

[git status 결과]

옵션:
1. 변경사항 커밋 후 다시 시도
2. 강제 삭제: git worktree remove --force [경로]
```

**브랜치가 머지되지 않음 (삭제 실패):**
```
⚠️ 브랜치가 머지되지 않아 삭제하지 않았습니다.

워크트리만 삭제되었습니다.
브랜치 강제 삭제: git branch -D [브랜치명]
```
