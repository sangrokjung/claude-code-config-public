#!/bin/bash
set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

# Detect platform
detect_platform() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        PLATFORM="macos"
        ARCH="$(uname -m)"
    elif grep -qEi "(Microsoft|WSL)" /proc/version 2>/dev/null || [ -f /proc/sys/fs/binfmt_misc/WSLInterop ]; then
        PLATFORM="wsl"
        ARCH="$(uname -m)"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        PLATFORM="linux"
        ARCH="$(uname -m)"
    else
        PLATFORM="unknown"
        ARCH="$(uname -m)"
    fi
}

detect_platform

echo "Claude Code Config Installer"
echo "============================"
echo "Platform: $PLATFORM ($ARCH)"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Check dependencies
check_deps() {
    echo "Checking dependencies..."
    local missing=()

    command -v node >/dev/null || missing+=("node")
    command -v jq >/dev/null || missing+=("jq")
    command -v git >/dev/null || missing+=("git")

    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${RED}Missing dependencies: ${missing[*]}${NC}"
        echo ""
        case "$PLATFORM" in
            macos)
                echo "Install with: brew install ${missing[*]}"
                ;;
            wsl|linux)
                echo "Install with: sudo apt install ${missing[*]}"
                echo "  or: curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -"
                ;;
            *)
                echo "Install with your package manager"
                ;;
        esac
        exit 1
    fi

    echo -e "${GREEN}All dependencies satisfied${NC}"
}

# 2. Backup existing config
backup() {
    if [ -d "$CLAUDE_DIR" ]; then
        local backup_dir="$CLAUDE_DIR.backup.$(date +%Y%m%d_%H%M%S)"
        echo ""
        echo -e "${YELLOW}Existing ~/.claude found${NC}"
        read -p "Backup to $backup_dir? (y/n) " -n 1 -r
        echo ""
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            mv "$CLAUDE_DIR" "$backup_dir"
            echo -e "${GREEN}Backed up to $backup_dir${NC}"
        else
            echo "Skipping backup. Existing files may be overwritten."
        fi
    fi
}

# 3. Create symlinks (or copies on WSL cross-filesystem)
link_files() {
    echo ""

    # WSL: if repo is on Windows filesystem (/mnt/c/...), use copies instead of symlinks
    local use_copy=false
    if [[ "$PLATFORM" == "wsl" ]] && [[ "$REPO_DIR" == /mnt/* ]]; then
        echo -e "${YELLOW}WSL detected with Windows filesystem path. Using copies instead of symlinks.${NC}"
        echo "  Tip: Clone repo to ~/claude-code-config for symlink support."
        use_copy=true
    fi

    if [ "$use_copy" = true ]; then
        echo "Copying configuration files..."
    else
        echo "Creating symlinks..."
    fi

    mkdir -p "$CLAUDE_DIR"

    # Directories
    for dir in agents rules commands skills cc-chips; do
        if [ -d "$REPO_DIR/$dir" ]; then
            rm -rf "$CLAUDE_DIR/$dir" 2>/dev/null || true
            if [ "$use_copy" = true ]; then
                cp -r "$REPO_DIR/$dir" "$CLAUDE_DIR/$dir"
                echo "  Copied: $dir/"
            else
                ln -sf "$REPO_DIR/$dir" "$CLAUDE_DIR/$dir"
                echo "  Linked: $dir/"
            fi
        fi
    done

    # Files
    for file in hooks.json settings.json; do
        if [ -f "$REPO_DIR/$file" ]; then
            rm -f "$CLAUDE_DIR/$file" 2>/dev/null || true
            if [ "$use_copy" = true ]; then
                cp "$REPO_DIR/$file" "$CLAUDE_DIR/$file"
                echo "  Copied: $file"
            else
                ln -sf "$REPO_DIR/$file" "$CLAUDE_DIR/$file"
                echo "  Linked: $file"
            fi
        fi
    done
}

# 4. Install MCP servers
install_mcp_servers() {
    echo ""
    echo "Installing MCP servers..."

    # Check if claude CLI is available
    if ! command -v claude >/dev/null; then
        echo -e "${YELLOW}Claude CLI not found. Skipping MCP server installation.${NC}"
        echo "Install Claude CLI first, then run: ./install-mcp.sh"
        return 0
    fi

    read -p "Install recommended MCP servers? (y/n) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping MCP server installation."
        return 0
    fi

    # Core servers (no API key required)
    echo "  Installing Context7 (library docs)..."
    claude mcp add context7 -- npx -y @upstash/context7-mcp 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} context7" || echo -e "  ${YELLOW}!${NC} context7 (already installed or failed)"

    echo "  Installing Playwright (E2E testing)..."
    claude mcp add playwright -- npx @playwright/mcp@latest 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} playwright" || echo -e "  ${YELLOW}!${NC} playwright (already installed or failed)"

    echo "  Installing Memory (persistent context)..."
    claude mcp add memory -- npx -y @modelcontextprotocol/server-memory 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} memory" || echo -e "  ${YELLOW}!${NC} memory (already installed or failed)"

    echo "  Installing Sequential Thinking (structured analysis)..."
    claude mcp add sequential-thinking -- npx -y @modelcontextprotocol/server-sequential-thinking 2>/dev/null && \
        echo -e "  ${GREEN}✓${NC} sequential-thinking" || echo -e "  ${YELLOW}!${NC} sequential-thinking (already installed or failed)"

    # Servers requiring authentication
    echo ""
    echo -e "${YELLOW}Optional servers (require authentication):${NC}"

    read -p "  Install Sentry MCP? (OAuth required) (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        claude mcp add --transport http sentry https://mcp.sentry.dev/mcp 2>/dev/null && \
            echo -e "  ${GREEN}✓${NC} sentry" || echo -e "  ${YELLOW}!${NC} sentry (already installed or failed)"
    fi

    read -p "  Install GitHub MCP? (PAT required) (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        claude mcp add github -- npx -y @modelcontextprotocol/server-github 2>/dev/null && \
            echo -e "  ${GREEN}✓${NC} github" || echo -e "  ${YELLOW}!${NC} github (already installed or failed)"
        echo -e "  ${YELLOW}Note: Set GITHUB_PERSONAL_ACCESS_TOKEN in your shell profile${NC}"
    fi

    read -p "  Install Supabase MCP? (Access token required) (y/n) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        claude mcp add supabase -- npx -y @supabase/mcp-server-supabase@latest 2>/dev/null && \
            echo -e "  ${GREEN}✓${NC} supabase" || echo -e "  ${YELLOW}!${NC} supabase (already installed or failed)"
        echo -e "  ${YELLOW}Note: Set SUPABASE_ACCESS_TOKEN in your shell profile${NC}"
    fi

    echo ""
    echo -e "${GREEN}MCP server installation complete!${NC}"
    echo "Run 'claude mcp list' to verify installed servers."
}

# 5. Verify installation
verify() {
    echo ""
    echo "Verifying installation..."

    local errors=0

    for item in agents rules commands skills cc-chips hooks.json settings.json; do
        if [ -L "$CLAUDE_DIR/$item" ] && [ ! -e "$CLAUDE_DIR/$item" ]; then
            echo -e "  ${RED}✗${NC} $item (broken symlink)"
            ((errors++))
        elif [ -L "$CLAUDE_DIR/$item" ] || [ -e "$CLAUDE_DIR/$item" ]; then
            echo -e "  ${GREEN}✓${NC} $item"
        else
            echo -e "  ${RED}✗${NC} $item (not found)"
            ((errors++))
        fi
    done

    return $errors
}

# Main
main() {
    check_deps
    backup
    link_files

    if verify; then
        echo ""
        echo -e "${GREEN}Symlinks created successfully!${NC}"

        # Install MCP servers
        install_mcp_servers

        echo ""
        echo -e "${GREEN}Installation complete!${NC}"
        echo ""
        echo "Next steps:"
        echo "  1. Open a new terminal"
        echo "  2. Run 'claude' to start"
        echo "  3. Verify status line displays correctly"
        echo "  4. Run 'claude mcp list' to verify MCP servers"
    else
        echo ""
        echo -e "${RED}Installation completed with errors${NC}"
        exit 1
    fi
}

main "$@"
