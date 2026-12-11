#!/usr/bin/env bash
# Installs or uninstalls the dev suite in the user's .copilot folder.
#
# Usage: install-dev-suite.sh [-t <target-base>] [-m "agent=model" ...] [-x <component> ...] [install|uninstall] [full|short]
#   -t         Path to .copilot folder (default: $HOME/.copilot)
#   -m         Model assignment for SDA agents (repeatable). E.g. -m "sda-design=Claude Opus 4"
#   -x         Dev-suite component to skip (repeatable, comma-separated). Supported: commit
#              (skips the commit agent and its prompts); ignored on uninstall
#   install    Install the dev suite (default)
#   uninstall  Remove all dev suite files
#   full       All SDA agents
#   short      All SDA agents (default) — mode reserved for future filtering

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
TARGET_BASE="$HOME/.copilot"
MODELS=()
EXCLUDE=()

# ── Parse options ────────────────────────────────────────────────────────────
while getopts "t:m:x:" opt; do
    case $opt in
        t) TARGET_BASE="$OPTARG" ;;
        m) MODELS+=("$OPTARG") ;;
        x)
            IFS=',' read -ra parts <<< "$OPTARG"
            for part in "${parts[@]}"; do
                case "$part" in
                    commit) EXCLUDE+=("$part") ;;
                    *) echo "Error: unsupported exclude component '$part' (supported: commit)" >&2; exit 1 ;;
                esac
            done
            ;;
        *) echo "Usage: $0 [-t <target-base>] [-m agent=model ...] [-x <component> ...] [install|uninstall] [full|short]" >&2; exit 1 ;;
    esac
done
shift $((OPTIND - 1))

# ── Parse positional: action and mode ────────────────────────────────────────
ACTION="install"
MODE="short"
for arg in "$@"; do
    case "$arg" in
        install|uninstall) ACTION="$arg" ;;
        full|short) MODE="$arg" ;;
        *)
            echo "Usage: $0 [-t <target-base>] [-m agent=model ...] [-x <component> ...] [install|uninstall] [full|short]" >&2
            exit 1
            ;;
    esac
done

# ── Excluded components ──────────────────────────────────────────────────────
should_exclude() {
    local name="$1" c
    for c in "${EXCLUDE[@]+"${EXCLUDE[@]}"}"; do
        [ "$c" = "$name" ] && return 0
    done
    return 1
}

# ── Colors ───────────────────────────────────────────────────────────────────
CYAN='\033[0;36m'
YELLOW='\033[0;33m'
GRAY='\033[0;90m'
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo
echo -e "${CYAN}Target: $TARGET_BASE${NC}"
echo -e "${CYAN}Action: $ACTION${NC}"

# ══════════════════════════════════════════════════════════════════════════════
# UNINSTALL
# ══════════════════════════════════════════════════════════════════════════════
if [ "$ACTION" = "uninstall" ]; then
    echo
    echo -e "${RED}=== Uninstalling dev suite ===${NC}"

    # SDA agents
    for f in "$TARGET_BASE/agents"/sda-*.agent.md; do
        [ -f "$f" ] && rm -f "$f" && echo "  Removed agents/$(basename "$f")"
    done
    # commit agent
    if [ -f "$TARGET_BASE/agents/commit.agent.md" ]; then
        rm -f "$TARGET_BASE/agents/commit.agent.md"
        echo "  Removed agents/commit.agent.md"
    fi

    # SDA prompts
    for f in "$TARGET_BASE/prompts"/sda*.prompt.md; do
        [ -f "$f" ] && rm -f "$f" && echo "  Removed prompts/$(basename "$f")"
    done
    # commit prompts
    for f in "$TARGET_BASE/prompts"/commit*.prompt.md; do
        [ -f "$f" ] && rm -f "$f" && echo "  Removed prompts/$(basename "$f")"
    done

    # Skills
    for skill in sda-setup sda-workflow-guide sda-spec-guide sda-dev sda-create-release-notes cli-tool-scan sda-tool-check standards-compliance software-design-best-practices is-repo-ai-friendly make-repo-ai-friendly test-driven-design design-partner behavioural-tests development-workflow; do
        dir="$TARGET_BASE/skills/$skill"
        if [ -d "$dir" ]; then
            rm -rf "$dir"
            echo "  Removed skills/$skill/"
        fi
    done

    echo
    echo -e "${GREEN}Dev suite uninstalled.${NC}"
    echo
    exit 0
fi

# ══════════════════════════════════════════════════════════════════════════════
# INSTALL
# ══════════════════════════════════════════════════════════════════════════════
echo -e "${CYAN}Mode:   $MODE${NC}"
if [ ${#EXCLUDE[@]} -gt 0 ]; then
    echo -e "${CYAN}Exclude: ${EXCLUDE[*]}${NC}"
fi

echo
echo -e "${CYAN}=== Installing SDA tool ===${NC}"
"$SCRIPT_DIR/install-tool.sh" -t "$TARGET_BASE" -n "sda"

# Retired skills
for retired in sda-tool-check; do
    dir="$TARGET_BASE/skills/$retired"
    if [ -d "$dir" ]; then
        rm -rf "$dir"
        echo "  Removed skills/$retired/"
    fi
done

echo
echo -e "${YELLOW}== Installing sda-setup skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "sda-setup" -s "tools/sda/skills/sda-setup"

echo
echo -e "${YELLOW}== Installing sda-workflow-guide skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "sda-workflow-guide" -s "tools/sda/skills/sda-workflow-guide"

echo
echo -e "${YELLOW}== Installing sda-spec-guide skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "sda-spec-guide" -s "tools/sda/skills/sda-spec-guide"

echo
echo -e "${YELLOW}== Installing sda-dev skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "sda-dev" -s "tools/sda/skills/sda-dev"

echo
echo -e "${YELLOW}== Installing sda-create-release-notes skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "sda-create-release-notes" -s "tools/sda/skills/sda-create-release-notes"

echo
echo -e "${YELLOW}== Installing cli-tool-scan skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "cli-tool-scan"

echo
if should_exclude commit; then
    echo -e "${GRAY}== Skipping commit agent (excluded) ==${NC}"
else
    echo -e "${YELLOW}== Installing commit agent ==${NC}"
    COMMIT_SRC="$REPO_ROOT/agents/commit/commit.agent.md"
    COMMIT_DST="$TARGET_BASE/agents"
    mkdir -p "$COMMIT_DST"
    cp "$COMMIT_SRC" "$COMMIT_DST/commit.agent.md"
    echo "  commit.agent.md"
fi

# ── Patch agent models ───────────────────────────────────────────────────────
if [ ${#MODELS[@]} -gt 0 ]; then
    echo
    echo -e "${YELLOW}== Patching agent models ==${NC}"
    "$SCRIPT_DIR/set-agent-models.sh" "$TARGET_BASE" "${MODELS[@]}"
fi

echo
if should_exclude commit; then
    echo -e "${GRAY}== Skipping commit prompts (excluded) ==${NC}"
else
    echo -e "${YELLOW}== Installing commit prompts ==${NC}"
    PROMPTS_SRC="$REPO_ROOT/prompts/commit"
    PROMPTS_DST="$TARGET_BASE/prompts"
    mkdir -p "$PROMPTS_DST"
    for f in "$PROMPTS_SRC"/*.prompt.md; do
        cp "$f" "$PROMPTS_DST/"
        echo "  $(basename "$f")"
    done
fi

echo
echo -e "${YELLOW}== Installing standards-compliance skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "standards-compliance"

echo
echo -e "${YELLOW}== Installing software-design-best-practices skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "software-design-best-practices"

echo
echo -e "${YELLOW}== Installing is-repo-ai-friendly skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "is-repo-ai-friendly"

echo
echo -e "${YELLOW}== Installing make-repo-ai-friendly skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "make-repo-ai-friendly"

echo
echo -e "${YELLOW}== Installing test-driven-design skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "test-driven-design"

echo
echo -e "${YELLOW}== Installing design-partner skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "design-partner"

echo
echo -e "${YELLOW}== Installing behavioural-tests skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "behavioural-tests"

echo
echo -e "${YELLOW}== Installing development-workflow skill ==${NC}"
"$SCRIPT_DIR/install-skill.sh" -t "$TARGET_BASE" -n "development-workflow"

echo
