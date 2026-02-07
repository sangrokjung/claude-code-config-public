---
allowed-tools: Read, Edit, Grep, Glob, Bash(git:*), Bash(mkdir:*)
description: /clear 전 핸드오프 문서 생성
argument-hint:
---

## Task

### 0단계: 환경 체크
1. `git status --short` 실행해서 변경사항 확인
2. git 레포가 아니면: "git init 필요" 안내 후 중단
3. 변경사항 없으면: "커밋할 내용 없음" 안내 후 중단
4. `.claude/handoff.md` 파일 있는지 Read 도구로 확인, 있으면 내용 보여주고 덮어쓸지 확인

### 1단계: 핸드오프 문서 작성
1. `.claude/` 디렉토리 없으면 `mkdir -p .claude` 실행
2. Edit 도구로 `.claude/handoff.md` 파일 생성

**handoff.md 내용:**
```markdown
# Handoff Document
생성일시: [현재 시간]

## 1. 완료한 작업
- 구현/수정한 기능
- 왜 이렇게 구현했는지 (의도)

## 2. 변경 파일 요약
| 파일 | 변경 내용 |
|------|-----------|
| [git diff --name-only 결과 기반] | [각 파일 변경 내용] |

## 3. 테스트 필요 사항
- 확인해야 할 시나리오
- 엣지 케이스

## 4. 알려진 이슈 / TODO
- 미완성 부분
- 임시 처리한 부분

## 5. 주의사항
- 검증 시 특별히 봐야 할 것
```

### 2단계: 안내
```
✅ 핸드오프 문서 생성 완료: .claude/handoff.md

다음 단계:
/clear
/verify
```
