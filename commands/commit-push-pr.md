---
allowed-tools: Bash(git:*), Bash(gh:*), Bash(npm:*), Bash(python:*), Bash(go:*), Bash(cargo:*), Bash(make:*), Read, Grep
description: 검증 완료 후 커밋 & PR & 머지 (v3)
argument-hint: [커밋 메시지] [--merge|--squash|--rebase] [--draft] [--no-verify]
---

## Task

### 0단계: Context 수집

```bash
git status --short
git branch --show-current
git rev-parse --abbrev-ref origin/HEAD 2>/dev/null | sed 's/origin\///' || echo "main"
git log --oneline -3
git diff --staged --stat 2>/dev/null || git diff --stat
git remote get-url origin 2>/dev/null
gh --version 2>/dev/null | head -1 || echo "not installed"
```

---

### 1단계: 인자 파싱

**$ARGUMENTS에서 옵션 추출:**
- `--merge` → 머지 모드: merge commit
- `--squash` → 머지 모드: squash merge
- `--rebase` → 머지 모드: rebase merge
- `--draft` → Draft PR (머지 옵션과 함께 사용 불가)
- `--no-verify` → 빌드/테스트 스킵
- 나머지 → 커밋 메시지

**`--draft`와 머지 옵션 동시 사용 시:**
```
❌ --draft와 머지 옵션(--merge/--squash/--rebase)은 함께 사용할 수 없습니다.

Draft PR은 머지하지 않고 리뷰용으로 생성됩니다.
```
→ 중단

---

### 2단계: 사전 체크

**변경사항 없으면:**
```
ℹ️ 커밋할 변경사항이 없습니다.

현재 상태:
- 브랜치: [브랜치명]
- 마지막 커밋: [커밋 메시지]
```
→ 중단

**main/master 브랜치면:**
```
⚠️ main 브랜치에서 직접 커밋하려고 합니다.

권장: 브랜치 생성 후 작업
  git checkout -b feature/[기능명]

옵션:
1. "브랜치 생성" - 새 브랜치 만들고 진행
2. "계속" - main에 직접 커밋 (PR 생략)
3. "취소" - 작업 중단
```

---

### 3단계: 빌드/테스트 검증

**`--no-verify` 있으면 스킵.**

프로젝트 타입별 검증:

| 파일 | 타입 | 검증 명령 |
|------|------|----------|
| package.json | Node.js | `npm run build && npm test` |
| pyproject.toml / setup.py | Python | `python -m pytest` |
| go.mod | Go | `go build ./... && go test ./...` |
| Cargo.toml | Rust | `cargo build && cargo test` |
| Makefile | Make | `make test` |

**실패 시:**
```
❌ 검증 실패

[에러 메시지]

해결 후 다시 시도하거나:
  /commit-push-pr --no-verify
```
→ 중단

---

### 4단계: 스테이징 & 커밋

```bash
git add -A
```

**커밋 메시지 결정:**
1. `$ARGUMENTS`에 메시지 있으면 → 그대로 사용
2. 없으면 → 변경 내용 분석해서 Conventional Commits 형식으로 생성

**Conventional Commits:**
| Type | 용도 |
|------|------|
| feat | 새 기능 |
| fix | 버그 수정 |
| refactor | 리팩토링 |
| docs | 문서 |
| test | 테스트 |
| chore | 기타 |
| style | 포맷팅 |
| perf | 성능 개선 |

```bash
git commit -m "[메시지]"
```

---

### 5단계: Push

```bash
git push
```

**원격 브랜치 없으면:**
```bash
git push --set-upstream origin [브랜치명]
```

**Push 실패 시:**
```
❌ Push 실패

원인 분석:
1. 원격과 충돌 → `git pull --rebase` 후 재시도
2. 권한 문제 → `gh auth status` 확인
3. 보호된 브랜치 → PR로 머지 필요

수동 해결 후:
  git push
```
→ 중단

---

### 6단계: PR 생성

**gh CLI 없으면:**
```
✅ 커밋 & Push 완료

📝 PR 생성 (GitHub 웹):
   https://github.com/[owner]/[repo]/pull/new/[브랜치]

💡 gh CLI 설치하면 자동 PR 생성 & 머지:
   brew install gh && gh auth login
```
→ 종료

**main/master 브랜치면:**
```
✅ main 브랜치에 직접 Push 완료 (PR 생략)
```
→ 종료

**기존 PR 확인:**
```bash
gh pr view --json number,url,state 2>/dev/null
```

있으면 → 6-1단계로 (기존 PR 처리)
없으면 → 6-2단계로 (새 PR 생성)

---

#### 6-1단계: 기존 PR 처리

**머지 옵션 없으면:**
```
✅ 기존 PR에 Push 완료

🔗 PR #[번호]: [URL]
```
→ 종료

**머지 옵션 있으면:**
→ 7단계로 (머지 실행)

---

#### 6-2단계: 새 PR 생성

PR 본문 생성:
```markdown
## 변경 사항

[커밋 메시지]

## 커밋 목록

[git log origin/베이스..HEAD --oneline 결과]

## 변경 파일

[git diff origin/베이스..HEAD --stat 결과]

## 체크리스트

- [x] 빌드 통과
- [x] 테스트 통과
```

**Draft PR (`--draft`):**
```bash
gh pr create --draft --title "[커밋 메시지]" --body "[본문]"
```
→ Draft 완료 출력 후 종료

**일반 PR:**
```bash
gh pr create --title "[커밋 메시지]" --body "[본문]"
```

---

### 7단계: 머지 (옵션 있을 때만)

**머지 옵션 없으면 이 단계 스킵 → 8단계로**

**CI 체크 대기:**
```bash
gh pr checks --watch
```

**CI 실패 시:**
```
❌ CI 체크 실패

[실패한 체크 목록]

수정 후 다시 시도하세요.
```
→ 중단

**머지 실행:**

| 옵션 | 명령어 |
|------|--------|
| `--merge` | `gh pr merge --merge --delete-branch` |
| `--squash` | `gh pr merge --squash --delete-branch` |
| `--rebase` | `gh pr merge --rebase --delete-branch` |

**머지 실패 (충돌 등):**
```
❌ 머지 실패

[에러 메시지]

수동 해결:
1. 충돌 해결: git fetch && git rebase origin/main
2. 재시도: /commit-push-pr --merge
```
→ 중단

**머지 성공 후 로컬 정리:**
```bash
git checkout main
git pull
```

---

### 8단계: 완료 출력

**PR만 생성 (머지 옵션 없음):**
```
════════════════════════════════════════
✅ 커밋 & PR 완료
════════════════════════════════════════

📌 커밋: [해시] [메시지]
🌿 브랜치: [브랜치] → [베이스]
🔗 PR #[번호]: [URL]

다음 단계:
  • /sync-docs - 문서 동기화
  • PR 리뷰 후: /commit-push-pr --merge

머지 후 정리:
  /worktree-cleanup
════════════════════════════════════════
```

**PR 생성 + 머지 완료:**
```
════════════════════════════════════════
✅ 커밋 & PR & 머지 완료
════════════════════════════════════════

📌 커밋: [해시] [메시지]
🔀 머지: [브랜치] → [베이스] ([merge/squash/rebase])
🗑️ 브랜치 삭제됨: [브랜치]

다음 단계:
  /sync-docs
  /worktree-cleanup
════════════════════════════════════════
```

**Draft PR:**
```
════════════════════════════════════════
✅ Draft PR 생성 완료
════════════════════════════════════════

📌 커밋: [해시] [메시지]
🌿 브랜치: [브랜치]
📝 Draft PR #[번호]: [URL]

Ready 전환:
  gh pr ready

계속 작업:
  [코드 수정] → /commit-push-pr --draft
════════════════════════════════════════
```

---

## 인자 설명

| 인자 | 설명 |
|------|------|
| `[메시지]` | 커밋 메시지 (없으면 자동 생성) |
| `--merge` | PR 생성 + merge commit으로 머지 |
| `--squash` | PR 생성 + squash merge |
| `--rebase` | PR 생성 + rebase merge |
| `--draft` | Draft PR 생성 (머지 안 함) |
| `--no-verify` | 빌드/테스트 스킵 |

## 사용 예시

```bash
# PR만 생성 (리뷰 필요할 때)
/commit-push-pr

# PR 생성 + 즉시 머지 (혼자 작업, CI 통과 후)
/commit-push-pr --merge

# Squash 머지 (커밋 정리)
/commit-push-pr --squash

# Rebase 머지 (히스토리 유지)
/commit-push-pr feat: 로그인 기능 --rebase

# Draft PR (WIP)
/commit-push-pr --draft

# 긴급 수정 + 즉시 머지
/commit-push-pr fix: hotfix --merge --no-verify
```

## 에러 복구

**Push 충돌:**
```bash
git pull --rebase
git rebase --continue
git push
```

**머지 충돌:**
```bash
git fetch origin
git rebase origin/main
# 충돌 해결
git push --force-with-lease
/commit-push-pr --merge
```

**gh 인증 문제:**
```bash
gh auth status
gh auth login
```
