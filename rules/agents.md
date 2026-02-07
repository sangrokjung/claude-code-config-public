# Agent Orchestration

## Available Agents

Located in `~/.claude/agents/`:

| Agent | Purpose | When to Use |
|-------|---------|-------------|
| planner | Implementation planning | Complex features, refactoring |
| architect | System design | Architectural decisions |
| tdd-guide | Test-driven development | New features, bug fixes |
| code-reviewer | Code review | After writing code |
| security-reviewer | Security analysis | Before commits |
| build-error-resolver | Fix build errors | When build fails |
| e2e-runner | E2E testing | Critical user flows |
| refactor-cleaner | Dead code cleanup | Code maintenance |
| doc-updater | Documentation | Updating docs |

## Immediate Agent Usage

No user prompt needed:
1. Complex feature requests - Use **planner** agent
2. Code just written/modified - Use **code-reviewer** agent
3. Bug fix or new feature - Use **tdd-guide** agent
4. Architectural decision - Use **architect** agent

## Parallel Task Execution

ALWAYS use parallel Task execution for independent operations:

```markdown
# GOOD: Parallel execution
Launch 3 agents in parallel:
1. Agent 1: Security analysis of auth.ts
2. Agent 2: Performance review of cache system
3. Agent 3: Type checking of utils.ts

# BAD: Sequential when unnecessary
First agent 1, then agent 2, then agent 3
```

## Multi-Perspective Analysis

For complex problems, use split role sub-agents:
- Factual reviewer
- Senior engineer
- Security expert
- Consistency reviewer
- Redundancy checker

## Agent Teams (Experimental)

Default team size: **5 teammates**

When creating an agent team, always spawn 5 teammates unless the user explicitly requests a different number.

### Default Team Composition (5명)
1. Lead (자동) - 작업 분해, 할당, 조율
2. Teammate 1 - 핵심 구현 / 주요 조사
3. Teammate 2 - 보조 구현 / 대안 탐색
4. Teammate 3 - 테스트 / 검증
5. Teammate 4 - 보안 / 성능 리뷰
6. Teammate 5 - 문서화 / 통합

### Rules
- Delegate mode 사용 (Lead는 조율만)
- teammate당 5~6개 task 배정
- 같은 파일을 2명이 편집하지 않도록 분리
- 완료 후 반드시 `Clean up the team` 실행
