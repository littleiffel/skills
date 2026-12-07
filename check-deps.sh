#!/usr/bin/env bash
# Check the tools these skills need. Exit 1 if a required one is missing.
# Never logs in and never prints credentials.
set -u

fail=0
ok()   { printf '  ok       %s\n' "$1"; }
bad()  { printf '  MISSING  %s\n           -> %s\n' "$1" "$2"; fail=1; }
warn() { printf '  warning  %s\n           -> %s\n' "$1" "$2"; }

echo "Required:"
command -v git >/dev/null && ok "git" || bad "git" "sudo apt install git"

if command -v gh >/dev/null; then
  ok "gh"
  if gh auth status >/dev/null 2>&1; then
    ok "gh is logged in"
  else
    bad "gh is not logged in" "run 'gh auth login' yourself (this script never does)"
  fi
else
  bad "gh" "https://cli.github.com (Debian/Ubuntu: sudo apt install gh)"
fi

echo "Optional:"
if command -v gh >/dev/null; then
  v=$(gh --version 2>/dev/null | head -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
  if [ -n "$v" ] && [ "$(printf '%s\n2.94.0\n' "$v" | sort -V | head -1)" = "2.94.0" ]; then
    ok "gh $v supports sub-issues and --blocked-by"
  else
    warn "gh ${v:-unknown} is older than 2.94" "skills fall back to 'gh api' calls; upgrading is easier"
  fi
fi
command -v claude >/dev/null && ok "claude (Claude Code CLI)" \
  || warn "claude not on PATH" "skills need Claude Code, with the Agent tool for reviewer subagents"

echo
[ "$fail" -eq 0 ] && echo "All required dependencies found." || echo "Fix the missing items above."
exit "$fail"
