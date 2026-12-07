#!/usr/bin/env bash
# Install the skills in skills/ for Claude Code.
#   ./install.sh --global               link into ~/.claude/skills
#   ./install.sh --project <repo-path>  link into <repo-path>/.claude/skills
# Options: --copy (copy instead of symlink), --dry-run (print only), --skip-check
# Existing targets are never overwritten.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
mode=""; target=""; copy=0; dry=0; check=1

usage() { sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --global)  mode=global; target="$HOME/.claude/skills" ;;
    --project) mode=project; shift; [ $# -gt 0 ] || usage 1
               [ -d "$1" ] || { echo "Not a directory: $1" >&2; exit 1; }
               target="$(cd "$1" && pwd)/.claude/skills" ;;
    --copy) copy=1 ;;
    --dry-run) dry=1 ;;
    --skip-check) check=0 ;;
    -h|--help) usage 0 ;;
    *) echo "Unknown option: $1" >&2; usage 1 ;;
  esac
  shift
done
[ -n "$mode" ] || usage 1

if [ "$check" -eq 1 ]; then
  "$here/check-deps.sh" || { echo "Aborting: fix dependencies or use --skip-check." >&2; exit 1; }
  echo
fi

[ "$dry" -eq 1 ] || mkdir -p "$target"
echo "Installing into $target"
for dir in "$here"/skills/*/; do
  name=$(basename "$dir")
  [ -f "$dir/SKILL.md" ] || continue
  dest="$target/$name"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    echo "  skip  $name (already exists)"; continue
  fi
  if [ "$copy" -eq 1 ]; then act="copy"; else act="link"; fi
  echo "  $act  $name"
  [ "$dry" -eq 1 ] && continue
  if [ "$copy" -eq 1 ]; then cp -r "${dir%/}" "$dest"; else ln -s "${dir%/}" "$dest"; fi
done
echo "Done. Start a new Claude Code session to load the skills."
