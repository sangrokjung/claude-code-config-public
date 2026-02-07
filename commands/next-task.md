---
allowed-tools: Read, Grep, Glob, Bash(git:*)
description: 다음 Task 시작 준비
argument-hint: [특정 Task 번호나 설명]
---

## Task

### 0단계: 현재 상태 확인
1. `git branch --show-current` - 현재 브랜치
2. `git log --oneline -3` - 최근 커밋

Read 도구로 다음 파일들 확인:
- prompt_plan.md (있으면 읽기)
- spec.md (있으면 읽기)
- CLAUDE.md (있으면 읽기)

### prompt_plan.md 있을 때
1. 체크리스트에서 `[ ]` (미완료) Task 찾기
2. 다음 Task 내용 보여주기
3. Grep/Glob으로 관련 파일 목록 제시
4. 안내:
   ```
   📋 다음 작업: [Task 이름]
   
   관련 파일:
   - [파일 목록]
   
   시작하려면 작업 내용을 설명해주세요.
   ```

### prompt_plan.md 없을 때
**spec.md 있으면:**
- 구현할 기능 목록에서 다음 작업 찾기
- 위와 동일하게 안내

**spec.md도 없으면:**
```
📝 다음에 할 작업을 알려주세요.

Spec-Driven 개발을 권장합니다:
- /init - CLAUDE.md 생성
- spec.md 작성 - 요구사항 정의
- prompt_plan.md 작성 - Task 체크리스트
```

### $ARGUMENTS 있을 때
- 해당 Task 또는 키워드로 검색
- 찾으면 해당 Task로 시작
- 못 찾으면 새 Task로 간주

### 브랜치 안내
현재 main/master 브랜치면:
```
💡 새 브랜치 생성을 권장합니다:
git checkout -b feature/[기능명]
```
