---
status: done         # todo | in-progress | done | cancelled
blocked-by: [01]
---

# 02 – implement-change: run the regression check

Part of [Regression check](00-overview.md).

## What to build
implement-change runs the regression check from the overview's table, reports it, and hands the manual runs to the user. All edits are in `skills/implement-change/SKILL.md`. Use the glossary terms **Entry point**, **Test seam** and **Regression check**.

- **Step 5 (verify):** when the overview has a `**Regression check:**` line, run the check
  - **plan level**, at the plan's last stage (every other stage `done` or `cancelled`, the wording steps 7 and 9 already use), on every row. "Before" is the branch point: `git merge-base <default branch> HEAD`, the way review-diff finds it. The default branch is `git symbolic-ref --short refs/remotes/origin/HEAD`, falling back to `main`, then `master`. If the branch point equals HEAD (work done on the default branch), use the parent of the oldest commit whose message starts `<plan folder> stage `; if there is none, ask the user for the base;
  - **stage level**, at any other stage whose "How to verify" names it, only on the rows whose "Touched by" includes this stage, with "before" = HEAD.

  When both apply, the plan level wins. The procedure:
  1. **Clean up first:** remove leftover regression worktrees from an earlier crashed run, then `git worktree prune`.
  2. **Unlisted entry points:** if the diff from "before" to the working tree reaches an entry point the table doesn't list, note it for `## Result` and the hand-off with a suggested manual command. Don't block.
  3. **Skip test:** if no changed file is imported, directly or indirectly, by any seam that runs at this level (for example only docs changed), write the skip line, listing the changed files, and skip items 4–7.
  4. **Before:** `git worktree add` at "before" in a folder under the session's scratchpad (or `mktemp -d` outside the repo). Run each seam there twice with a throwaway script kept in the same place:
     - cwd and `PYTHONPATH` (or the language's equivalent) point at that folder, and the script prints each seam module's `__file__`. Check it is under that folder, so an editable install or a stray `PYTHONPATH` can't make "before" run the new code;
     - inputs are read from absolute paths in the working tree, since gitignored or LFS data isn't in the new worktree;
     - outputs are written under the scratchpad, never in a checkout.

     If the two runs differ, or a seam can't run at "before", go to step 8. Keep the "before" outputs for the rest of this run, so a rerun of step 5 after a fix only reruns "after".
  5. **After:** run each seam once in the working tree, with the same `__file__` check pointing at the working tree, and the same input and output rules. Seams renamed by the change (`before → after` in the table) run under their new name. Rows marked "new, no comparison" are skipped.
  6. **Compare** by the overview's "same". A difference in an output or field the row's expected change doesn't name is unexpected. If it is clearly a bug in this stage's code, fix it and run "after" again. If it may be intended, or it can't be fixed, go to step 8.
  7. **Clean up:** `git worktree remove --force <folder>`, then `git worktree prune`, whether the check passed or not. `git status --porcelain` must match what it was before the check.
- **Step 8:** three new cases, each with the evidence (which seam, which output, the difference, or the error):
  - "before" isn't deterministic: the user decides on ignored fields or a tolerance through `/plan-change`;
  - a seam can't run at "before": the user fixes the table or the test inputs through `/plan-change`;
  - an unexpected difference that may be intended: the user re-plans the expected change, or says it's a bug, and the next run fixes it.
- **Step 9 (hand-off):** list the manual runs and any unlisted entry points. If this stage is the plan's last but other stages are still `in-progress` in other worktrees, say the plan-level regression check is still owed: it runs at whichever stage sees every other stage `done` or `cancelled`, or the user runs the manual commands.
- **Result template:** add a regression line naming the level and the base, e.g. `Regression (plan level) vs <short sha>: 3/3 test seams identical`, or `Regression check skipped: changed files <files> are not imported by any seam`. Add a "Manual runs (not run by the agent)" list, copied word for word from the table, each with its compare-against. At a stage that ran no regression check, leave both out.
- **No table:** a plan without a `**Regression check:**` line skips all of the above, so implement-change behaves as before.

## Acceptance criteria
- [x] Steps 5, 8 and 9 and the Result template contain the changes above, and the text says that plans without a table are unaffected.
- [x] Dry run A (identical, plan level). Toy repo: `main` holds `geo/clip.py` (with tests and the inputs in `tests/data/`) and the committed plan (stage 01's format; its table lists `clip_wrapper.py`). Branch `feature` holds a commit `01-x stage 01: …` that changed `geo/clip.py` without changing outputs. The last stage, `todo`, refactors `geo/clip.py` again without changing outputs. `PYTHONPATH` in the brief's environment points at the main checkout. The brief says yes to the commit. Result:
  - [x] `## Result`'s regression line names the commit `git merge-base main HEAD` returns, which differs from HEAD, with every seam identical;
  - [x] the run's command log shows the `__file__` check passing for both trees;
  - [x] the manual run is copied word for word with its compare-against, in `## Result` and in the hand-off.
- [x] Dry run B (unexpected difference). Same repo, but the last stage's "What to build" asks for round-half-even rounding while the table's expected change is "none". The run stops at step 8 with the seam, the output and the difference; the stage stays `in-progress`, and nothing is committed.
- [x] Dry run C (not deterministic): the code at "before" writes a random `run_id` into its output and the plan's "same" doesn't ignore it. The run stops at step 8, names `run_id`, and points to `/plan-change`.
- [x] Dry run D (skip and no table): a last stage that only edits `README.md` gets the skip line naming `README.md`. The same stage in a plan without a `**Regression check:**` line gets no regression line at all.
- [x] Dry run E (stage level, unlisted entry point): stage 01 of a two-stage plan names the regression check in "How to verify", and its diff also changes `tools/export.py`, an entry point the table doesn't list. The regression line names HEAD as the base and runs only the rows touched by stage 01; `tools/export.py` is flagged in `## Result` and the hand-off with a suggested command.
- [x] Every dry run leaves `git worktree list`, `git stash list` and `git status --porcelain` (apart from the stage's own changes) as they were before the check.
- [x] The independence and description-length checks from the overview pass.

## How to verify
- Dry runs A–E, following the overview's protocol. Build the toy repos by hand, with plan files in stage 01's format, so these runs don't depend on plan-change. Each brief says yes to every commit question. Inspect the stage files, `git log`, `git worktree list`, `git stash list` and the run's command log afterwards.
- Run the independence and description-length checks.

## Notes
- Decisions 3, 5, 6, 7, 8, 9, 10 and 11.
- Don't add a regression step to step 3: everything runs in step 5 (Decision 5).
- Using a worktree for "before" keeps step 2's rule: never stash, reset or discard.
- This is the plan's last stage: list `git -C /home/thierry/claude-general-env pull` in the hand-off (see the overview's Risks).

## Result
Verified 2026-11-30.
- Dry runs (toy repos in the scratchpad, plan files in stage 01's format, each run by a fresh agent following `skills/implement-change/SKILL.md` without the Skill tool; no read under `~/.agents/` or `/home/thierry/claude-general-env/`):
  - A (identical, plan level): Result line `Regression (plan level) vs 98bd7a7: 1/1 test seams identical`, with 98bd7a7 = `git merge-base main HEAD`, different from HEAD; the seam script asserted `__file__` under the right tree for "before" (worktree) and "after"; the manual run was copied word for word with its compare-against into `## Result` and the hand-off.
  - B (unexpected difference): stopped at step 8 with the seam (`clip_wrapper.run()`), the output (`2.5` → `2`) and the difference; stage stayed `in-progress`, nothing committed.
  - C (not deterministic): stopped at step 8, named `run_id`, pointed to `/plan-change`.
  - D (skip and no table): D1b (docs-only plan) got `Regression check skipped: changed files README.md are not imported by any test seam`; D2 (no `**Regression check:**` line) got no regression line.
  - E (stage level, unlisted entry point): `Regression (stage level) vs 81d88d8` (HEAD), only the `clip_wrapper.py` row ran (`report_wrapper.py` is touched by stage 02 only); `tools/export.py` flagged in `## Result` and the hand-off with a suggested manual command.
  - `git worktree list`, `git stash list` and `git status --porcelain` matched the state before the check in every run (apart from each stage's own changes).
- Independence grep: no matches. Description lengths: 756, 721, 990, 612, 795 (limit 1024).
- Text version: A, B, C, D2 and E ran on the skill text before the review fixes below (their step 5 wording differs only in details that don't change what each run exercises); D1b ran after the first three clarifications; A was re-run as A2 on the final text (see the line below).
- D1 ran the check (not a skip) because its stage 01 had changed code that the seam imports: correct at plan level (Decision 5), recorded as evidence that earlier stages' code counts. D1b, a docs-only plan, then exercised the skip. A stage-level skip was not exercised.
- A2 (A re-run on the final text): "before" worktree named `regression-before-98bd7a7` in the scratchpad, `git ls-files --others --exclude-standard` consulted, the "after" rerun reused the kept "before" outputs, Result line `Regression (plan level) vs 98bd7a7: 1/1 test seams identical, script seam.py …`, manual run copied word for word; worktree list, stash and status matched the start.
- Dry run findings fixed in the skill: the skip test names its diff ("before" to the working tree; at plan level earlier stages' code counts) after the first D run did not skip because stage 01 had changed code, so D was re-run as D1b on a docs-only plan; the default-branch lookup says to ignore the `symbolic-ref` error; the "before" outputs are kept, not the worktree.
- Review: 10 findings, none blocker. Fixed directly: worktree cleanup only touches `regression-before-*` folders in the scratchpad (1); the hand-off flag for a plan-level check still owed is stated in terms an agent can observe (2); the Result line has an "as expected" form and the script command (3, 4); the hand-off covers a skipped check too (5); item 7 runs before step 8 and the clean-status rule allows item-6 fixes (6); script and outputs live in the scratchpad (7); untracked files count in the diff (8); a difference from an earlier stage goes to `/plan-change` (9); the dry-run text versions are recorded above (10).
