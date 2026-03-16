#!/usr/bin/env sh
# setup-backlog.sh — interactive Guild Backlog.md backend setup
# Usage: sh setup-backlog.sh <repo-root> [-y]
#   repo-root   absolute path to the repository root (required)
# With -y: reads GUILD_SKILLS_DIR from env; skips backlog init prompt

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
ASSETS_DIR="$SKILL_DIR/assets/skills"

# Repo root must be passed explicitly
REPO_ROOT="$1"
if [ -z "$REPO_ROOT" ]; then
  echo "Error: repo root is required." >&2
  echo "Usage: sh setup-backlog.sh <repo-root> [-y]" >&2
  exit 1
fi
shift

NON_INTERACTIVE=0
[ "$1" = "-y" ] && NON_INTERACTIVE=1

# ── Prereq check ─────────────────────────────────────────────────────────────

if ! command -v backlog > /dev/null 2>&1; then
  echo "Error: backlog CLI is required." >&2
  echo "  Install: npm i -g backlog.md" >&2
  echo "       or: bun add -g backlog.md" >&2
  echo "       or: brew install backlog-md" >&2
  exit 1
fi

# ── Skills directory ─────────────────────────────────────────────────────────

if [ "$NON_INTERACTIVE" = "1" ]; then
  SKILLS_DIR="${GUILD_SKILLS_DIR:-.github/skills}"
else
  echo ""
  echo "Guild Backlog.md Setup"
  echo "──────────────────────────────────"
  echo ""
  printf "Skills directory [.github/skills]: "
  read -r input_dir
  SKILLS_DIR="${input_dir:-.github/skills}"
fi

SKILLS_ABS="$REPO_ROOT/$SKILLS_DIR"

# ── Check / offer init ───────────────────────────────────────────────────────

BACKLOG_FOUND=0
if [ -d "$REPO_ROOT/backlog" ] || [ -d "$REPO_ROOT/.backlog" ] || [ -f "$REPO_ROOT/backlog.config.yml" ]; then
  BACKLOG_FOUND=1
fi

if [ "$NON_INTERACTIVE" = "0" ] && [ "$BACKLOG_FOUND" = "0" ]; then
  echo ""
  printf "No backlog/ directory found. Run 'backlog init' now? [Y/n]: "
  read -r do_init
  case "$do_init" in
    [Nn]*) echo "  Skipped. Run 'backlog init' manually before using the skill." ;;
    *)
      echo ""
      printf "  Project name [$(basename "$REPO_ROOT")]: "
      read -r proj_name
      proj_name="${proj_name:-$(basename "$REPO_ROOT")}"
      echo ""
      (cd "$REPO_ROOT" && backlog init "$proj_name")
      ;;
  esac
fi

# ── Install skill ─────────────────────────────────────────────────────────────

echo ""
echo "Installing backlog-md skill..."
DEST="$SKILLS_ABS/backlog-md/SKILL.md"
mkdir -p "$SKILLS_ABS/backlog-md"
if [ -f "$DEST" ]; then
  cp "$ASSETS_DIR/backlog-md/SKILL.md" "$DEST"
  echo "  replaced $SKILLS_DIR/backlog-md/SKILL.md"
else
  cp "$ASSETS_DIR/backlog-md/SKILL.md" "$DEST"
  echo "  copied   $SKILLS_DIR/backlog-md/SKILL.md"
fi

# ── Done ─────────────────────────────────────────────────────────────────────

echo ""
echo "Done. Add the installed skill to your AGENTS.md:"
echo ""
echo "  \"skills\": [\"$SKILLS_DIR/backlog-md\"]"
echo ""
echo "For memory and inbox, run: sh setup-markdown.sh <repo-root>"
echo ""
echo "Backlog.md quick reference:"
echo "  backlog task list --plain        # see all tasks"
echo "  backlog task create \"Title\"      # create a task"
echo "  backlog board                    # Kanban board"
echo "  backlog browser                  # browser UI (port 6420)"
echo ""
