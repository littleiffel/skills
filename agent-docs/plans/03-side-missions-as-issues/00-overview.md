---
change: Side missions as GitHub issues
status: in-progress         # draft | todo | in-progress | done | cancelled
created: 2026-12-01
issue: littleiffel/skills#4
---

# Side missions as GitHub issues

## Goal
Side missions move out of `agent-docs/side-missions/` files into GitHub issues in the repo the skills run in, so they show up in GitHub and Orca Tasks, get collision-free numbers and can be picked up from anywhere. Plans stay in files but can be linked to an issue, so the issue shows when a plan was approved and when each stage was committed. Built from littleiffel/skills#4.

## Scope
**In:**
- `side-mission` skill rewritten for GitHub issues: capture, resume, list, close, label setup.
- plan-change, implement-change, review-diff and domain-docs: parking and referring to side missions as issues, three kinds, and what to do when the repo has no GitHub.
- plan-change and implement-change: plans linked to an issue (`issue:` frontmatter, comments, `Closes` reminder).
- ADR 0004 replacing ADR 0002; the `CLAUDE.md` line.

**Out (non-goals):**
- Migrating or syncing the existing side-mission files, here or in other repos: they stay as they are, untouched, and the skills no longer read them (hard break, user's choice). Links to them (ADR 0001, plan `01-own-skill-workflow`) stay.
- Whole plans and stages in issues (parent issue, stage sub-issues, claim by assignee): parked as side mission [littleiffel/skills#5](https://github.com/littleiffel/skills/issues/5).
- `docs/agents/` (Matt's setup): removed by hand, outside this plan.
- A file fallback for repos without GitHub.
- A comment on the issue when a re-plan is approved.

## Decisions
1. No data impact: only skill text, docs and GitHub issues change. (why: nothing produces data here)
2. Side missions are GitHub issues in the repo of `origin`, a hard break: the skills no longer read or write `agent-docs/side-missions/`; nothing is synced or migrated. (why: one source of truth; user accepts the break) (ADR: [0004](../../../docs/adr/0004-side-missions-are-github-issues.md), written in stage 01)
3. A side-mission issue carries the label `side-mission` plus one kind label. Kinds become three, each the same word as its label: `bug`, `enhancement`, `idea` (`feature` and `improvement` both become `enhancement`). In issues and comments it is referred to as `#N`; in committed files always as `owner/repo#N` or the issue URL, because GitHub doesn't link `#N` inside files. (why: reuse GitHub's default labels; issues filed by hand stay out of the side-mission list)
4. The issue body holds the template's sections (Summary, Why it matters, What we know, Options considered, Open questions, Resume here) plus a `## Plans` section; History is issue comments. Status: `open` = open issue; `done` closes it as completed with a comment naming the commit; `rejected` closes it as not planned with a comment giving the reason; `planned` closes it as completed with a comment naming the plan(s), only when plans linked to *other* issues (or to none) cover all of it. A side mission that is itself a plan's issue stays open, and the PR's `Closes` line closes it. (why: GitHub already records created, updated and closed state; closing the plan's own issue at approval would show the work as done before any stage is built)
5. No setup step or config. The repo comes from `gh repo view "$(git remote get-url origin)"`. Before the first `gh issue create` of a session the skill creates the labels (`gh label create` without `--force`; "already exists" is fine) and names the repo and whether it is public. If the repo is public and the finding looks security-sensitive (a credential, an exploitable bug), it asks first, even when another skill invoked it. When there's no GitHub `origin`, `gh` isn't logged in, or issues are off, it stops with the reason and hands the drafted body back to the caller, so nothing is lost. (why: the cost ADR 0002 rejected was setup per repo; this makes it zero)
6. Plans stay in files and may be linked to an issue: `/plan-change from issue #N` starts from any issue; the overview frontmatter gets `issue: owner/repo#N` or `issue: none` (a missing key counts as `none`); plan-change comments on the issue once, when the user first approves the plan; implement-change comments after each stage commit; both say "(local until pushed)" and use the repo named in `issue:`. The skills never close a plan's issue; the last stage's hand-off says to put `Closes owner/repo#N` in the PR body. (why: progress visible in GitHub, and the issue only gets comments, so it can't drift from the files)
7. "Issue" is the word, with no glossary entry; "ticket" stays avoided. (why: GitHub's own word, and a plan's issue may or may not be a side mission)
8. ADR 0004 replaces ADR 0002, which gets a "Replaced by" line; the `CLAUDE.md` line is rewritten. `GLOSSARY.md` (kinds, header) was updated while planning. (why: ADR 0002's decision no longer holds)
9. Dry runs use 2–3 `[dry run] …` issues in `littleiffel/skills`, never #4. At the end of each dry run every such issue loses the `side-mission` label and is closed as not planned (reopened first if it was closed as completed). (why: user's choice, no sandbox repo; keeps later side-mission lists clean)

## Quality
Affects data: no data involved. Only skill instructions, docs and GitHub issues change.

**Test seams:** each skill's `SKILL.md`, exercised by a dry run, plus text searches over `skills/` for what a dry run can't cover. A dry run works like this:
- A fresh subagent follows the skill from its path in this worktree, in a throwaway git repo (`git init -b main`, one initial commit) under the session's scratchpad directory, with `git remote add origin git@github.com:littleiffel/skills.git`, so `gh` resolves `littleiffel/skills`. Nothing is pushed.
- Its shell starts in this worktree, whose `origin` is also `littleiffel/skills`, so every command it runs starts with `cd <throwaway repo> &&`. Afterwards the implementer checks that `git log` and `git status` of this worktree didn't change.
- It never uses the Skill tool: the new skills aren't installed until merge, and the installed ones would run instead. When a skill says "invoke X", it reads `<worktree>/skills/X/SKILL.md` and follows that.
- It gets a user brief: the facts of the toy scenario, plus "accept recommendations unless they contradict these facts; when a question isn't covered, answer as a careful user would". It never gets the stage's acceptance criteria.
- Every issue it creates has a title starting `[dry run]`. It cleans up as in Decision 9.
- It reports every file it read and wrote, and every `gh` command it ran with its directory, in order. The implementer checks the issues with `gh issue view <n> --repo littleiffel/skills --json title,body,labels,state,stateReason,comments` (plain `--comments` leaves out the body when not on a terminal), then makes sure no `[dry run]` issue is still open: `gh issue list --repo littleiffel/skills --state open --search "dry run in:title"`.

**Text checks (every stage):** each of these finds nothing:
- `grep -rn 'agent-docs/side-missions' skills/`
- `grep -rnwiE 'improvements?' skills/` (the old kind word; today it appears in `skills/` only as a kind)
- the independence check:

```sh
grep -rnE '`/?(grilling|grill-with-docs|grill-me|domain-modeling|code-review|to-spec|to-tickets|setup-matt-pocock-skills|tdd|implement|implement-spec|codebase-design|diagnosing-bugs|improve-codebase-architecture|orchestration|writing-for-agents|wayfinder|triage|to-questionnaire|prototype|research|wizard|wait-what|retro|pr)`|\.agents/skills' skills/
```

**Description length (every stage):** each `description:` in `skills/*/SKILL.md` stays at or below 1024 bytes: `for f in skills/*/SKILL.md; do sed -n 's/^description: //p' $f | wc -c; done`. plan-change's is at 990 bytes before this plan, so its rewording has to stay short.

## Risks
- The links in `~/.claude/skills/` point at the main checkout, so the new skills are active only after merge; until then the installed `side-mission` still writes files. (mitigation: from stage 01 on, park ideas while building this plan by following `<worktree>/skills/side-mission/SKILL.md`, and log it as a deviation)
- A `gh` failure while parking (network, auth, or the issue created but its History comment not) loses or splits the finding. (mitigation: the skill shows the full body and what did and didn't land, and the caller repeats it in its hand-off)
- In a fork, `gh` can default to the upstream repo. (mitigation: every `gh` call passes `--repo` with the repo from Decision 5 or from `issue:`)
- `gh` lists stop at 30 items by default. (mitigation: every `gh issue list` passes `--limit 1000`; labels are created without listing them first)
- An issue is public as soon as it is created in a public repo, before any branch is pushed. (mitigation: Decision 5's notice and its question for sensitive findings)
- Comments name a plan folder, branch and commit that may exist only locally, or be rebased away. (mitigation: "(local until pushed)" in the comment)
- Repos with old side-mission or concept files lose them from planning. (accepted: hard break, Decision 2)
- Matt's skills still installed may triage issues labelled `bug` or `enhancement`, including side missions. (accepted: they are being removed by hand)

## Stages
Statuses live only in each stage file's frontmatter. They are not repeated here, so branches working on different stages in parallel don't conflict on this file.

| # | Stage | Blocked by |
|---|-------|------------|
| 01 | [Side missions as issues](01-side-missions-as-issues.md) | – |
| 02 | [Plans linked to issues](02-plans-linked-to-issues.md) | 01 |

## Review log
- 2026-12-01 skeptic: 17 findings (applied: plan's own issue stays open (Q17); close moved to approval; no-GitHub behaviour for callers; notice before create and question for sensitive findings (Q18); duplicate search includes closed issues; glossary updated; one-stage toy plan; dry-run cleanup (Q19); missing `issue:` = none, this plan links #4; repo from `issue:`; comment content named; side-mission skill's "plan from" phrase; wider kind grep; `## Plans` entry format; re-read body before edit; partial failures; untested paths listed. Re-plan comment dropped (Q20). Not adopted: label colours, GitHub's defaults are enough)
- 2026-12-01 engineer: 16 findings (applied: `--json` instead of `--comments`; `cd` into the throwaway repo and check the worktree after; glossary; close moved to approval; dry run C criterion; no-GitHub in plan-change step 1; `--limit 1000` and create-labels-without-listing; wider kind grep; side-mission skill phrase; `gh repo view "$(git remote get-url origin)"`; `--title` from the summary; `owner/repo#N` in files; typo; description-length note; dry-run setup; "(local until pushed)")
- 2026-12-02 user: plan approved.
