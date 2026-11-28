#!/usr/bin/env bash
set -euo pipefail

# Installs skills from this repository into local AI coding tools on macOS/Linux.
# Usage:
#   ./install.sh [--mode symlink|copy] [--tools claude,copilot,codex] [--skills a,b] [--replace] [--uninstall] [--dry-run]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${SCRIPT_DIR}/skills"

MODE="symlink"
TOOLS="claude,copilot,codex"
SKILLS_FILTER=""
REPLACE=0
UNINSTALL=0
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --mode symlink|copy     Install via symlinks (default) or copy
  --tools LIST            Comma-separated tools: claude,cursor,copilot,codex (default: claude,copilot,codex)
                          Note: Cursor auto-discovers ~/.claude/skills; use --tools cursor only if not using Claude.
  --skills LIST           Comma-separated subset of skill names (default: all)
  --replace               Overwrite existing unmanaged folders
  --uninstall             Remove skills installed from this repo
  --dry-run               Print planned actions without making changes
  -h, --help              Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode)      MODE="$2"; shift 2 ;;
    --tools)     TOOLS="$2"; shift 2 ;;
    --skills)    SKILLS_FILTER="$2"; shift 2 ;;
    --replace)   REPLACE=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --dry-run)   DRY_RUN=1; shift ;;
    -h|--help)   usage; exit 0 ;;
    *)           echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ "$MODE" != "symlink" && "$MODE" != "copy" ]]; then
  echo "Invalid --mode '$MODE'. Expected 'symlink' or 'copy'." >&2
  exit 1
fi

tool_dir_for() {
  case "$1" in
    claude)  echo "${HOME}/.claude/skills" ;;
    cursor)  echo "${HOME}/.cursor/skills" ;;
    copilot) echo "${HOME}/.copilot/skills" ;;
    codex)   echo "${HOME}/.codex/skills" ;;
    *)       echo "Unknown tool: $1" >&2; exit 1 ;;
  esac
}

# Collect skills
ALL_SKILLS=()
for d in "${SKILLS_DIR}"/*; do
  [[ -d "$d" && -f "${d}/SKILL.md" ]] || continue
  ALL_SKILLS+=("$(basename "$d")")
done

SELECTED_SKILLS=()
if [[ -n "$SKILLS_FILTER" ]]; then
  IFS=',' read -r -a REQ <<< "$SKILLS_FILTER"
  for r in "${REQ[@]}"; do
    if [[ ! -f "${SKILLS_DIR}/${r}/SKILL.md" ]]; then
      echo "Unknown skill '$r'. Available: ${ALL_SKILLS[*]}" >&2
      exit 1
    fi
    SELECTED_SKILLS+=("$r")
  done
else
  SELECTED_SKILLS=("${ALL_SKILLS[@]}")
fi

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

IFS=',' read -r -a TOOL_LIST <<< "$TOOLS"
for tool in "${TOOL_LIST[@]}"; do
  target_root="$(tool_dir_for "$tool")"
  if [[ "$UNINSTALL" -eq 0 && ! -d "$target_root" ]]; then
    run_cmd mkdir -p "$target_root"
  fi

  for skill in "${SELECTED_SKILLS[@]}"; do
    src="${SKILLS_DIR}/${skill}"
    dst="${target_root}/${skill}"

    if [[ "$UNINSTALL" -eq 1 ]]; then
      if [[ -L "$dst" ]]; then
        link_target="$(readlink "$dst")"
        if [[ "$link_target" == "${SCRIPT_DIR}/"* || "$REPLACE" -eq 1 ]]; then
          run_cmd rm "$dst"
          echo "[$tool] Removed $skill"
        else
          echo "[$tool] Skipping $skill (symlink points elsewhere; pass --replace to force)"
        fi
      elif [[ -d "$dst" ]]; then
        if [[ "$REPLACE" -eq 1 ]]; then
          run_cmd rm -rf "$dst"
          echo "[$tool] Removed $skill"
        else
          echo "[$tool] Skipping $skill (not a symlink; pass --replace to force)"
        fi
      fi
      continue
    fi

    if [[ -L "$dst" ]]; then
      link_target="$(readlink "$dst")"
      if [[ "$MODE" == "symlink" && "$link_target" == "$src" ]]; then
        echo "[$tool] OK (already linked): $skill"
        continue
      fi
      if [[ "$link_target" == "${SCRIPT_DIR}/"* || "$REPLACE" -eq 1 ]]; then
        run_cmd rm "$dst"
      else
        echo "[$tool] Skipping $skill (symlink points elsewhere; pass --replace to overwrite)"
        continue
      fi
    elif [[ -e "$dst" ]]; then
      if [[ "$REPLACE" -eq 1 ]]; then
        run_cmd rm -rf "$dst"
      else
        echo "[$tool] Skipping $skill (already exists; pass --replace to overwrite)"
        continue
      fi
    fi

    if [[ "$MODE" == "symlink" ]]; then
      run_cmd ln -s "$src" "$dst"
      echo "[$tool] Linked: $skill"
    else
      run_cmd cp -R "$src" "$dst"
      echo "[$tool] Copied: $skill"
    fi
  done
done
