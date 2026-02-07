# Claude Code 설정 저장소

새 컴퓨터에 Claude Code 환경을 빠르게 구성하기 위한 개인 설정 저장소입니다.
**macOS**, **Windows** (네이티브), **WSL2**, **Linux**를 지원합니다.

---

## 처음 오신 분은 여기부터

Claude Code가 처음이거나, 팀 환경 설정이 처음이라면 아래 순서대로 읽어주세요:

1. **[PREREQUISITES.md](setup/PREREQUISITES.md)** -- 설치에 필요한 사전 준비물 확인
2. **[GLOSSARY.md](setup/GLOSSARY.md)** -- SSH, Tailscale 등 낯선 용어 설명
3. **[SETUP-GUIDE.md](setup/SETUP-GUIDE.md)** -- 단계별 설정 가이드 (Mac 관리자 / Windows 팀원)

### 역할별 바로가기

| 역할 | 시작 문서 |
|------|----------|
| **Mac 관리자** (서버 설정 담당) | [SETUP-GUIDE.md > Part 1](setup/SETUP-GUIDE.md#part-1-mac-관리자가-할-일) |
| **Windows 팀원** (접속 사용자) | [SETUP-GUIDE.md > Part 2](setup/SETUP-GUIDE.md#part-2-windows-팀원이-할-일) |
| **기존 사용자** (개인 설치만) | 아래 [빠른 설치](#빠른-설치) 참고 |

---

## 빠른 설치

### macOS / Linux / WSL2

```bash
# SSH 방식 (GitHub에 SSH 키 등록 필요)
git clone git@github.com:your-username/claude-code-config.git

# 또는 HTTPS 방식 (SSH 키 없이 가능, 초보자 추천)
git clone https://github.com/your-username/claude-code-config.git

cd claude-code-config
git submodule update --init --recursive
./install.sh
```

### Windows (관리자 권한 PowerShell)

```powershell
# SSH 방식 (GitHub에 SSH 키 등록 필요)
git clone git@github.com:your-username/claude-code-config.git

# 또는 HTTPS 방식 (SSH 키 없이 가능, 초보자 추천)
git clone https://github.com/your-username/claude-code-config.git

cd claude-code-config
.\install.ps1
```

> **SSH vs HTTPS 선택 안내:**
> - **HTTPS**: GitHub 계정만 있으면 바로 사용 가능. 처음 설치하는 분에게 추천.
> - **SSH**: GitHub에 SSH 키를 미리 등록해야 함. 매번 인증 없이 push/pull 가능하여 자주 사용하는 분에게 추천.
> - SSH 키 등록 방법은 [GitHub 공식 문서](https://docs.github.com/ko/authentication/connecting-to-github-with-ssh)를 참고하세요.

### 하이브리드 팀 설정 (Windows + Mac)

Windows 팀원과 Mac 서버를 함께 구성하려면 [`setup/SETUP-GUIDE.md`](setup/SETUP-GUIDE.md)를 참고하세요.

---

## 포함된 구성 요소

| 디렉터리 | 개수 | 설명 |
|----------|------|------|
| `agents/` | 17 | 커스텀 에이전트 정의 |
| `rules/` | 9 | 전역 코딩 규칙 |
| `commands/` | 71 | 커스텀 슬래시 명령어 |
| `skills/` | 36 | 스킬 정의 |
| `cc-chips/` | - | 상태 표시줄 테마 (서브모듈) |
| `hooks.json` | - | 이벤트 훅 설정 |
| `settings.json` | - | 권한 설정 |
| `mcp-servers.json` | - | MCP 서버 설정 |
| `install.ps1` | - | Windows 설치 스크립트 (PowerShell) |
| `setup/` | 6 | 하이브리드 팀 설정 스크립트 |

---

## MCP 서버

`./install.sh` 실행 시 설치되는 권장 MCP 서버 목록:

| 서버 | 용도 | 인증 필요 |
|------|------|----------|
| **Context7** | 실시간 라이브러리 문서 (React 19, Next.js 15) | 아니오 |
| **Playwright** | 브라우저 자동화 및 E2E 테스트 | 아니오 |
| **Memory** | 세션 간 지속 컨텍스트 | 아니오 |
| **Sequential Thinking** | 구조화된 문제 해결 | 아니오 |
| **Sentry** | 프로덕션 에러 추적 | OAuth |
| **GitHub** | PR/Issue 관리 | PAT |
| **Supabase** | 데이터베이스 및 Edge Functions | Access Token |

### 수동 MCP 설치

```bash
# 핵심 서버 (인증 불필요)
claude mcp add context7 -- npx -y @upstash/context7-mcp
claude mcp add playwright -- npx @playwright/mcp@latest
claude mcp add memory -- npx -y @modelcontextprotocol/server-memory
claude mcp add sequential-thinking -- npx -y @modelcontextprotocol/server-sequential-thinking

# 선택 사항 (인증 필요)
claude mcp add --transport http sentry https://mcp.sentry.dev/mcp
claude mcp add github -- npx -y @modelcontextprotocol/server-github
claude mcp add supabase -- npx -y @supabase/mcp-server-supabase@latest
```

### 환경 변수

인증이 필요한 서버는 `~/.zshrc`에 환경 변수를 추가하세요:

```bash
export GITHUB_PERSONAL_ACCESS_TOKEN="ghp_..."
export SUPABASE_ACCESS_TOKEN="sbp_..."
```

---

## 의존성

| 도구 | 필수 여부 | 용도 | 설치 방법 |
|------|----------|------|----------|
| node | 필수 | 훅 실행 | `brew install node` |
| jq | 필수 | cc-chips JSON 파싱 | `brew install jq` |
| git | 필수 | 버전 관리 | 기본 설치됨 |
| gh | 선택 | GitHub CLI | `brew install gh` |
| Nerd Font | 선택 | cc-chips 아이콘 | 터미널 설정에서 지정 |

---

## 수동 설치

자동 설치 대신 직접 심볼릭 링크를 생성하려면:

```bash
# 심볼릭 링크 생성
ln -sf /path/to/claude-code-config/agents ~/.claude/agents
ln -sf /path/to/claude-code-config/rules ~/.claude/rules
ln -sf /path/to/claude-code-config/commands ~/.claude/commands
ln -sf /path/to/claude-code-config/skills ~/.claude/skills
ln -sf /path/to/claude-code-config/cc-chips ~/.claude/cc-chips
ln -sf /path/to/claude-code-config/hooks.json ~/.claude/hooks.json
ln -sf /path/to/claude-code-config/settings.json ~/.claude/settings.json
```

---

## 설치 확인

설치 후 아래 순서로 확인하세요:

1. 새 터미널 열기
2. `claude` 실행
3. 상태 표시줄 확인 (cc-chips)
4. 스킬 테스트: `/commit-push-pr`
5. 파일 저장 시 훅 실행 확인

---

## 업데이트

```bash
cd claude-code-config
git pull
git submodule update --remote
```

---

## 설정 변경 및 반영

설정을 수정한 후 GitHub에 반영하는 방법:

```bash
cd ~/claude-code-config

# 1. 변경 확인
git status
git diff

# 2. 커밋
git add -A
git commit -m "feat: add new agent for X"

# 3. 푸시
git push
```

심볼릭 링크로 연결되어 있으므로, `~/.claude/`에서 직접 수정해도 이 저장소에 반영됩니다.

---

## 참고 사항

- 훅은 macOS (`osascript`)와 Linux (`notify-send`) 알림을 모두 지원합니다
- 민감한 파일 (프로젝트, 히스토리, 캐시)은 .gitignore로 제외됩니다
- 설정은 심볼릭 링크를 사용하므로 변경 사항이 자동으로 동기화됩니다
