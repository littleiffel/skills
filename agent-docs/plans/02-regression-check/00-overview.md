---
change: Regression check
status: in-progress         # draft | todo | in-progress | done | cancelled
created: 2026-11-30
---

# Regression check

## Goal
Metric checks show whether an output is good, but not whether a change left it untouched: a refactor can shift every pixel slightly and still pass every threshold. This change makes plans that touch data prove it the direct way. The plan lists the entry points the change reaches. The implementer runs the same inputs through the smallest test seams behind them, before and after the change, and compares the outputs. The user gets the full entry-point commands to run by hand against runs that already exist.

## Scope
**In:**
- `skills/plan-change/SKILL.md`: trace entry points, settle the regression check while grilling, the regression table in the overview template, reviewer checks, and the EO checklist's Regression row
- `skills/implement-change/SKILL.md`: run the regression check in step 5, two new step-8 cases, the hand-off, and the Result template
- `GLOSSARY.md`: **Entry point**, **Test seam** and **Regression check**, written during planning and committed with the plan

**Out (non-goals):**
- `review-diff`: unchanged.
- Existing plans in this or other repos: not edited. They have no regression table, so nothing changes for them (Decision 11).
- Testing a new Docker image or other environment changes: both runs use the same machine and image.
- Running full entry points or DAGs as the agent: that is the user's manual run.
- Permanent regression tooling in the repos that use these skills.

## Decisions
1. No data impact: only skill instructions and docs change. Each stage is verified by a dry run plus text searches, as in plan 01 (see Quality). (why: skills are prose; running them is the only end-to-end check)
2. Scope is plan-change and implement-change only. (why: review-diff reviews code, not outputs)
3. The regression check runs once per plan, at the plan's last stage. A stage also runs it when its "How to verify" names it. It is skipped when the diff reaches no code behind the listed test seams. Environment changes such as a newer Docker image are not tested. (why: one proof per plan is enough; per-stage runs only where they help)
4. For "affects data: yes" and "no, outputs unchanged" plans, the overview's Quality section has a regression table: entry point, stages that touch it, the test seam the agent runs, the manual command, what to compare the manual run against, and the expected change ("none" for unchanged plans). A `Not affected:` line below it names the entry points left out and why. plan-change traces the entry points while exploring, the grilling confirms them, and the engineer reviewer checks the list against the code. (why: a skip must be visible and reviewable)
5. Plan level: "before" is `git merge-base <default branch> HEAD`, or the parent of the plan's first stage commit when that equals HEAD; "after" is the working tree; every row runs. Stage level: "before" is HEAD, and only rows touched by that stage run. "Before" always runs from a temporary git worktree outside the repo, removed afterwards, with imports pinned to that worktree, inputs read from the working tree and outputs written outside both checkouts. Everything happens in implement-change step 5. (why: the branch point is the code users run today; HEAD isolates one stage)
6. "Before" runs twice. If the two runs differ, the stage stops at step 8 and the user decides on ignored fields or a tolerance through a re-plan. (why: a before/after diff on non-deterministic output is noise)
7. "Same" defaults to identical values or arrays, plus identical CRS, transform, nodata and dtype for rasters, with time fields and time metadata ignored; non-raster outputs (JSON, CSV) are compared after parsing. The plan can override it; a tolerance needs a stated reason. Each row's expected change names the outputs or fields that may differ. (why: exact unless someone justifies otherwise)
8. An entry point that the diff reaches but the plan doesn't list is flagged in `## Result` and the hand-off with a suggested manual command. It doesn't block the stage. (why: the user decides whether a missed entry point matters)
9. The before/after comparison script is throwaway and lives in the session's scratchpad. `## Result` records the command and a line such as `Regression vs <sha>: 3/3 identical`, or the skip line. (why: one test can't run two commits, and the repos shouldn't grow tooling for it)
10. The plan's manual commands go word for word into `## Result` and the hand-off under "Manual runs (not run by the agent)", each with what to compare against. Nothing waits for them. (why: the user often has existing runs to compare with)
11. A plan without a regression table makes implement-change behave exactly as today. (why: existing plans keep working)
12. Two stages: 01 plan-change, 02 implement-change, blocked by 01. No ADR: every choice here is easy to reverse. (why: 02 reads the table format that 01 defines)

## Quality
Affects data: no data involved. Only skill instructions and docs change.

**Test seams:** each skill's `SKILL.md`, exercised by a dry run, plus text searches over `skills/`. A dry run works like this (same as plan 01):
- A fresh subagent follows the skill from its path in this worktree, in a throwaway git repo under the session's scratchpad directory (`git init` then `git symbolic-ref HEAD refs/heads/main`, since this machine's git has no `-b`).
- It never uses the Skill tool: the installed skills link to the main checkout at `/home/thierry/claude-general-env/`, which doesn't have this change yet. When a skill says "invoke X", it reads `<worktree>/skills/X/SKILL.md` and follows that.
- It gets a user brief: the facts of the toy scenario, plus "accept recommendations unless they contradict these facts; when a question isn't covered, answer as a careful user would". It never gets the stage's acceptance criteria.
- It reports every file it read and wrote, and every command it ran, in order. The implementer checks that no read path is under `~/.agents/` or `/home/thierry/claude-general-env/`, then judges the produced files against the criteria.
- Toy pipelines write plain text or JSON outputs, so the dry run needs no raster libraries.

**Independence check (every stage):** this search finds nothing.

```sh
grep -rnE '`/?(grilling|grill-with-docs|grill-me|domain-modeling|code-review|to-spec|to-tickets|setup-matt-pocock-skills|tdd|implement|implement-spec|codebase-design|diagnosing-bugs|improve-codebase-architecture|orchestration|writing-for-agents|wayfinder|triage|to-questionnaire|prototype|research|wizard|wait-what|retro|pr)`|\.agents/skills' skills/
```

**Description length (every stage):** each `description:` in `skills/*/SKILL.md` stays at or below 1024 characters: `for f in skills/*/SKILL.md; do sed -n 's/^description: //p' $f | wc -c; done`. plan-change's is at 990, so leave it alone unless a stage must change it.

## Risks
- The installed skills link to the main checkout, so this change is live only after merge and a pull there. (mitigation: the last stage's hand-off lists `git -C /home/thierry/claude-general-env pull`)
- Real repos may have no test seam smaller than the entry point, for example a wrapper with all its logic in `main()`. (mitigation: plan-change then uses the entry point itself, run on the test inputs, as the seam, and says so in the table)
- A test seam deep in a pipeline needs inputs that earlier steps produce. (mitigation: plan-change settles where those inputs live, for example saved once from an existing run; if they don't exist yet, saving them is a stage of its own)
- A temporary worktree adds an entry to the shared repo's worktree list, and a crashed run can leave it behind. (mitigation: step 5 removes it with `git worktree remove --force`, then `git worktree prune`; the dry run checks `git worktree list` before and after)
- Running "before" twice costs time. (mitigation: test seams are small by design; the plan picks them)
- Non-determinism that the change itself introduces shows up as an unexpected difference, not as "not deterministic". (mitigation: accepted; the step-8 evidence shows the field, so the user can tell)
- "Before" can silently run the new code through an editable install or `PYTHONPATH`. (mitigation: Decision 5's import pinning and the `__file__` check in stage 02)
- A scripted dry run misses problems that only show in real use. (mitigation: the first real plan after merge is the final test; findings become side missions)

## Stages
Statuses live only in each stage file's frontmatter. They are not repeated here, so branches working on different stages in parallel don't conflict on this file.

| # | Stage | Blocked by |
|---|-------|------------|
| 01 | [plan-change: regression table](01-plan-change-regression.md) | – |
| 02 | [implement-change: run the regression check](02-implement-change-regression.md) | 01 |

## Review log
- 2026-11-30 skeptic: 22 findings (applied: unlisted-entry-point check before the skip; base when the branch point equals HEAD, `master` fallback, base in the Result line; inputs from the working tree, outputs in the scratchpad, step-8 case for a seam that can't run at "before"; `before → after` seams and "new, no comparison" rows; expected change names outputs or fields; "none: run … first" fallback compare-against; fix-in-step-5 vs step-8 split; concrete dry-run setups with a feature branch; dry runs for the stage-level path, the unlisted entry point and the step-4 reviewers; one list of seams; "Touched by" decides stage-level rows; skip only when no changed file is imported by a seam; "same" for time fields and non-raster outputs; concrete example command; leftover worktree cleanup; "after" non-determinism noted as a risk; re-plan sentence; glossary wording; toy repo described. Parallel last stages: accepted as a gap, flagged in the hand-off)
- 2026-11-30 engineer: 15 findings (applied: import pinning with a `__file__` check, gitignored inputs, outputs out of the commit, test-seam paragraph reconciled, branch-point dry run, plan-folder commit fallback, `--short` ref and review-diff's merge-base pattern, plan level wins when both apply, fix loop stays in step 5, "before" outputs kept for reruns, `mktemp -d` fallback, unlisted entry point exercised, worktree criterion reworded, `**Compared against:**` vs table column, `**Regression check:**` line as the marker, re-plan sentence. Dropped: none)
- 2026-11-30 user: parallel last stages accepted as a gap with a hand-off flag. Plan approved.
