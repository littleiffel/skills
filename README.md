# Agent workflow skills

Skills for Claude Code that take a piece of work from idea, to plan, to implementation. Plans live in files (`agent-docs/plans/`), side missions live in GitHub issues. See `GLOSSARY.md` for the vocabulary.

| Skill | Use it to |
| --- | --- |
| `plan-change` | Plan a change into stages before any code is written |
| `implement-change` | Build one stage of an approved plan, test-first |
| `review-diff` | Review the diff against main on code standards and plan fit |
| `side-mission` | Park a bug, enhancement or idea as a GitHub issue |
| `domain-docs` | Keep `GLOSSARY.md` and ADRs in `docs/adr/` current |

## Dependencies

Run `./check-deps.sh` to check them. It never logs in and never prints credentials.

Required:
- **git**
- **gh** (GitHub CLI), logged in with `gh auth login` (done by you, not by the scripts). Side missions and plan links are GitHub issues.
- **Claude Code**, with the Agent tool available (reviewer subagents).
- A project hosted on GitHub.

Recommended:
- `gh` 2.94 or newer for native sub-issues and `--blocked-by`. Older versions use the `gh api` fallbacks in `docs/agents/issue-tracker.md`.

## Install

Clone this repo, then:

```bash
# Globally: available in every repo (links into ~/.claude/skills)
./install.sh --global

# Per repo: available only in that repo (links into <repo>/.claude/skills)
./install.sh --project /path/to/other-repo

# Per repo, committed with that repo (copies instead of linking)
./install.sh --project /path/to/other-repo --copy
```

Options: `--dry-run` prints what would happen, `--skip-check` skips the dependency check. Existing skills are never overwritten, they are reported as skipped. To update a linked install, `git pull` here. A copied install must be re-copied after removing the old folders. Start a new Claude Code session afterwards to load the skills.

Without the script, the manual equivalent is `ln -s <this-repo>/skills/<name> ~/.claude/skills/<name>` for each skill.

## Setting up a project that uses the skills

Each project keeps its own `GLOSSARY.md`, `docs/adr/`, `docs/agents/issue-tracker.md` and `docs/agents/domain.md`, and a `CLAUDE.md` section pointing to them (see this repo's `CLAUDE.md`). The first `side-mission` creates the `side-mission` label with `gh label`.
