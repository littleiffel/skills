---
status: done         # todo | in-progress | done | cancelled
blocked-by: []
---

# 01 – plan-change: regression table

Part of [Regression check](00-overview.md).

## What to build
plan-change settles a regression check for every plan that touches data and writes it into the overview. All edits are in `skills/plan-change/SKILL.md`. Use the glossary terms **Entry point**, **Test seam** and **Regression check**.

- **Step 1 (gather context):** when the code being changed produces data, trace which entry points (scripts such as `*_wrapper.py`, command-line tools, DAGs) reach it, and which don't.
- **Step 2, "yes" branch:** next to metrics and thresholds, settle the regression check (see the list below). Each row's expected change names the outputs or fields that may differ; everything else must be the same.
- **Step 2, "no, outputs unchanged" branch:** replace "ask one question only: how will we prove the outputs are unchanged?" with settling the regression check, with every expected change "none".
- **Step 2, test-seam paragraph ("Settle the test seams before the stages"):** reconcile it with the regression seams. A regression seam is the highest point below the entry point that the change reaches and that runs on local test inputs, so the agent never runs a whole entry point unless there is nothing smaller. Regression seams also go on the `**Test seams:**` line, so there is one list of seams.
- **What settling the regression check covers**, as questions with recommended answers:
  - the affected entry points and the `Not affected:` list, from step 1's tracing;
  - for each entry point, the regression seam (see above). If it is renamed or moved by the change, write `before → after`. If there is no seam smaller than the entry point, use the entry point itself, run on the test inputs;
  - an entry point that the change creates has no "before": its row says "new, no comparison";
  - the test inputs at each seam, frozen locally. A deep seam may need inputs saved once from an existing run; if they don't exist yet, saving them is a stage;
  - the manual command for each entry point, and the existing run to compare it against. When no run exists, the compare-against is "none: run the manual command on the default branch first";
  - what "same" means. Offer Decision 7's default; a tolerance needs a reason.
- **Step 3 (how to cut stages):** a stage's "How to verify" names the regression check only when a mid-plan run helps, for example a risky stage early in a long plan. The plan-level run at the last stage needs no mention: implement-change does it.
- **Step 4 (review):** the skeptic flags a plan that touches data but has no regression table, an empty or vague "same", an expected change that doesn't name outputs or fields, or a manual run without a compare-against. The engineer checks the entry points against the code: callers the table missed, `Not affected:` reasons that don't hold, and seams that don't exist.
- **Overview template, under Quality:** for "yes" and "unchanged" plans, a `**Regression check:**` line saying what "same" means, then the table and the `Not affected:` line. The `**Regression check:**` line is the marker implement-change looks for:

  ```markdown
  **Regression check:** same = identical values; for rasters also CRS, transform, nodata and dtype; time fields ignored

  | Entry point | Touched by | Test seam (agent runs) | Manual run | Compare against | Expected change |
  |---|---|---|---|---|---|
  | `sharpen_wrapper.py` | 01, 02 | `sharpen.sharpen_band()` on `tests/data/s2_tile/` | `python sharpen_wrapper.py --scene S2A_20261120_T31UFS --out /data/tmp/sharpen-check` | `s3://weo-runs/sharpen/2026-11-20/` | none |

  Not affected: `ingest_wrapper.py` (imports none of the changed modules).
  ```

  The "If outputs should be unchanged" line points at this table. For "yes" plans, say that `**Compared against:**` is for the metrics and the table's column is for manual runs.
- **Stage template:** "How to verify" may name the regression check.
- **EO checklist, Regression row:** its typical check points at the regression check in the overview.
- **Re-running on an existing plan:** one sentence: a re-plan that touches data settles or updates the regression table (for example ignored fields after a non-deterministic "before"), and adds one to an older plan only if the user wants it.

## Acceptance criteria
- [x] Steps 1, 2 (both branches and the test-seam paragraph), 3 and 4, the overview and stage templates, the EO checklist's Regression row and the re-plan section contain the changes above.
- [x] Dry run A (unchanged). Toy repo: `geo/clip.py`; `clip_wrapper.py` with a `run(input_path, out_dir)` function apart from its `main()`; `stats_wrapper.py`, which doesn't import `geo`; `dags/daily.py`, which imports `geo.clip` directly; earlier `clip_wrapper.py` outputs in `runs/2026-11-20/`; no earlier DAG runs. The brief: refactor `geo/clip.py` without changing outputs. Run through step 3. Result:
  - [x] the overview says "no, outputs unchanged" and has a `**Regression check:**` line saying what "same" means, then a table listing `clip_wrapper.py` and `dags/daily.py`, each with expected change "none";
  - [x] `stats_wrapper.py` is on the `Not affected:` line with a reason;
  - [x] each row's test seam is a function (in `geo/clip.py`, or `clip_wrapper.run`), not a whole script, and the seams are also on the `**Test seams:**` line;
  - [x] the manual run for `clip_wrapper.py` is a runnable command whose compare-against names `runs/2026-11-20/`; the DAG row's compare-against is the "none: run … first" fallback.
- [x] Dry run B (affects data): same repo; the brief says the change makes `clip_wrapper.py` add a field `area_m2` to its JSON output. The `clip_wrapper.py` row's expected change names `area_m2`, and the overview also has metrics as before.
- [x] Dry run C (reviewers): the skeptic and engineer briefs, as step 4 now words them, run on a hand-written plan for dry run A's repo whose table leaves out `dags/daily.py` and whose `**Regression check:**` line leaves "same" empty. The engineer reports the missing DAG; the skeptic reports the empty "same".
- [x] The independence and description-length checks from the overview pass.

## How to verify
- Dry runs A, B and C, following the overview's protocol. The briefs give the repo facts and the user's wishes, not the expected table. Inspect `agent-docs/plans/` in each throwaway repo afterwards.
- Run the independence and description-length checks.

## Notes
- Decisions 3, 4, 7, 8 and 12.
- The glossary terms were written during planning and are committed with the plan, not in this stage.
- Keep the description as it is if possible (990 characters).
- The EO checklist is inline at the end of `skills/plan-change/SKILL.md`; there is no `references/` folder any more.
- In the skill text, call `*_wrapper.py` files entry points, not wrappers (GLOSSARY.md avoids "wrapper").

## Result
Verified 2026-11-30.
- Dry run A (unchanged): overview has "no, outputs unchanged", a `**Regression check:**` line (parsed JSON, types kept, trailing newline ignored), a table with `clip_wrapper.py` and `dags/daily.py` (both "none"), `stats_wrapper.py` under `Not affected:` with a reason, seams `clip_wrapper.run()` and `dags.daily.daily()` also on the `**Test seams:**` line, a runnable manual command compared against `runs/2026-11-20/clipped.json`, and the "none: run … first" fallback for the DAG. Reads were only the worktree's skills and the toy repo.
- Dry run B (affects data): `clip_wrapper.py` row's expected change names `area_m2` ("`clipped` identical"); overview also has the metrics table, test set and `**Compared against:**`.
- Dry run C (reviewers): on the hand-written plan, the engineer reported the missing `dags/daily.py` (major) and the skeptic reported the empty `same =` (blocker).
- Independence grep: no matches. Description lengths: plan-change 990, implement-change 721, others lower (limit 1024).
- Review: 5 findings, all minor (fixed: "below" → "above" in the overview template; dry-run A sub-criteria ticked; `**Test seams:**` placeholder mentions regression seams; "ideally one" qualified with one regression seam per entry point; the template's "same" line now says "time fields and time metadata ignored"). Independence grep and description lengths re-run after the fixes: clean.
