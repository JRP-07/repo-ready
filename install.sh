#!/usr/bin/env bash
set -euo pipefail

name=repo-ready
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills/$name"

usage() {
    cat <<EOF
Install the $name skill for one or more AI coding tools.

Usage: ./install.sh [--project DIR] TOOL...

Tools:
  claude    Claude Code       ~/.claude/skills    (project: .claude/skills)
  cursor    Cursor            ~/.cursor/skills    (project: .cursor/skills)
  copilot   GitHub Copilot    ~/.copilot/skills   (project: .github/skills)
  codex     OpenAI Codex      ~/.agents/skills    (project: .agents/skills)
  gemini    Gemini CLI        ~/.gemini/skills    (project: .gemini/skills)
  all       every tool above

Without --project the skill is installed for your user, in every project.
With --project DIR it is installed only in that project.
EOF
}

dest_for() {
    local tool=$1 project=$2
    if [ -n "$project" ]; then
        case $tool in
            claude) echo "$project/.claude/skills" ;;
            cursor) echo "$project/.cursor/skills" ;;
            copilot) echo "$project/.github/skills" ;;
            codex) echo "$project/.agents/skills" ;;
            gemini) echo "$project/.gemini/skills" ;;
        esac
    else
        case $tool in
            claude) echo "$HOME/.claude/skills" ;;
            cursor) echo "$HOME/.cursor/skills" ;;
            copilot) echo "$HOME/.copilot/skills" ;;
            codex) echo "$HOME/.agents/skills" ;;
            gemini) echo "$HOME/.gemini/skills" ;;
        esac
    fi
}

project=""
tools=()
while [ $# -gt 0 ]; do
    case $1 in
        -h|--help) usage; exit 0 ;;
        --project) [ $# -ge 2 ] || { echo "--project needs a directory" >&2; exit 2; }; project=$(cd "$2" && pwd); shift 2 ;;
        all) tools+=(claude cursor copilot codex gemini); shift ;;
        claude|cursor|copilot|codex|gemini) tools+=("$1"); shift ;;
        *) echo "Unknown option or tool: $1" >&2; usage >&2; exit 2 ;;
    esac
done

[ ${#tools[@]} -gt 0 ] || { usage >&2; exit 2; }
[ -f "$src/SKILL.md" ] || { echo "Skill not found at $src" >&2; exit 1; }

for tool in $(printf '%s\n' "${tools[@]}" | awk '!seen[$0]++'); do
    dir=$(dest_for "$tool" "$project")
    target="$dir/$name"
    mkdir -p "$dir"
    if [ -e "$target" ]; then
        old="$target.old-$$"
        mv "$target" "$old"
        cp -R "$src" "$target"
        rm -r -- "$old"
    else
        cp -R "$src" "$target"
    fi
    chmod +x "$target/scripts/scan.sh"
    printf '%-8s %s\n' "$tool" "$target"
done
