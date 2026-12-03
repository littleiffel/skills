---
name: plan-change
description: Plan a software change (a new feature, processing step or data product, a fix, a migration) before any code is written. Grill the user until every decision is settled, including how output quality will be measured when the change affects data, keeping GLOSSARY.md and ADRs current, write a staged plan to agent-docs/plans/NN-slug/ (00-overview.md plus numbered stage files, each with a status), then have two reviewer subagents (a skeptic and an engineer) critique it before the user approves. Findings that don't belong in the change (bugs, enhancements, ideas) are parked as side-mission GitHub issues. Use this whenever the user wants to plan, scope, spec, design or write a PRD for a feature or change, says things like "let's plan X", "grill me on this", "plan this before we build it" or "break this into stages", or describes work too big to just start coding, even if they never say "plan". Not for implementing an existing plan: that is implement-change.
---

# Plan a change

Turn an idea into an approved, staged plan that a later session (or another agent) can implement stage by stage without having to ask the user anything again. This skill writes plan files only, never code: implementation happens later, one stage at a time, so the plan has to carry every decision the implementer needs.

This skill says "change" rather than "feature", because in geospatial and Earth-observation work "feature" already means a vector geometry or an ML input variable. Use "change" in the files you write.

## Output layout

```
agent-docs/plans/
└── NN-<slug>/
    ├── 00-overview.md        goal, scope, decisions, quality, stage index, review log
    ├── 01-<stage-slug>.md    status: todo
    ├── 02-<stage-slug>.md    status: todo
    └── ...
```

- `NN` is the next free number after the highest existing folder (start at `01`), zero-padded to two digits. Slugs are short, lowercase, hyphenated.
- Stage files are numbered in the order they should be implemented.
- Statuses live in each file's frontmatter, so anyone (human or agent) can see progress at a glance and `implement-change` can pick the next `todo` stage whose blockers are `done`.

Bugs, enhancements and ideas that come up while planning but aren't part of this change become side-mission GitHub issues. The `side-mission` skill owns that format; this skill only decides, with the user, what to park there.

## Process

### 1. Gather context

- Read the user's idea. List `agent-docs/plans/` to find the next number and to check whether this change already has a plan. If it does, this is a re-plan: see "Re-running on an existing plan".
- List the open side-mission issues (the `side-mission` skill's List, keeping only open ones; its Repo check gives `<r>`). If the repo check fails, note "no side missions: <reason>" and keep planning. If one relates to this idea, read it (`gh issue view <n> --repo <r> --json title,body,labels,state,stateReason,comments`) and tell the user, so earlier analysis gets reused instead of redone. If the user asks to plan from an issue (`/plan-change from issue #4`, or `owner/repo#4`, or an issue URL), that issue, side mission or not, is the starting point: read it as above, using the `owner/repo` of `owner/repo#4` or of the URL (a bare `#4` is in the repo of `origin`), and use its body and comments to seed the grilling. For a side-mission issue, its "What we know", "Options considered" and "Open questions" do this, and its rejected options stay rejected unless the user reopens them. When the user names no issue, the plan has none: don't ask for one.
- Read the parts of `GLOSSARY.md` and `docs/adr/` that touch the change, if they exist, and use the glossary's terms in your questions and in the plan.
- Explore the codebase enough to ground your questions: the modules the change touches, existing patterns it should follow, how tests are run, and what data the affected code reads and writes. For a broad sweep, use an Explore subagent so file dumps stay out of your context.
- When the code being changed produces data, trace which entry points (scripts such as `*_wrapper.py`, command-line tools, DAGs) reach it, and which don't. Step 2 settles them into a regression check.
- Finding facts is your job. Never ask the user something you could look up in the code.

### 2. Grill the user

Interview the user until you share an understanding of the change. Think of it as a decision tree: each decision unlocks the ones that depend on it.

Before the first round, invoke the `domain-docs` skill. Its rules hold for the whole grilling: it checks the terms used against the glossary, updates `GLOSSARY.md` as soon as a term is settled, and offers an ADR for a decision that passes its test. Its questions go into your rounds, in the same format. When a plan decision gets an ADR, the decision in the overview links to it.

Work in rounds. Each round, ask every question whose prerequisites are already settled. A question that depends on an answer still open this round waits for a later round. Number the questions and give your recommended answer for each, worded so that "yes" accepts it:

```
❓ **Q1 – <title>**: <question, with options if there are several>

➡️ <your recommended answer>

---

❓ **Q2 – <title>**: ...
```

Ground the questions in what you found in the code ("auth lives in `src/auth/`; reuse its session middleware?"). Areas worth covering, where they apply: user-visible behavior, scope and non-goals, data and interfaces, edge cases and errors, how each part gets tested (see test seams below), migration or rollout, and risks. Skip areas that don't apply. This is a conversation, not a form.

**Always ask, in the first round, whether the change affects data.** Does it change what the pipeline or system produces: values, geometry, coverage, format or metadata? Give your recommended answer based on what you found in the code, but let the user decide, because only they know whether, say, a "small refactor" is expected to shift outputs. The answer decides the quality branch:

- **Yes, it affects data.** Quality becomes part of the grilling. Settle which metrics show the output is right, which reference data they are measured against, what threshold is good enough, which small fixed test set (for example a few AOIs and dates covering the hard cases) every stage is checked on, and how results are compared with the current version. Also settle the regression check (below). Each row's expected change names the outputs or fields that may differ; everything else must be the same. For Earth-observation or other geospatial data, use the "Earth-observation quality checklist" at the end of this file for what to cover. If no reference or baseline exists yet, recommend that the first stage measures the baseline before anything changes; without one, no later stage can show it made things better or kept them the same.
- **No, outputs should stay the same** (a refactor, a dependency upgrade, a performance change). Settle the regression check (below) with every expected change "none". That is how the plan proves the outputs are unchanged.
- **No data involved** (CI, tooling, docs, UI that doesn't touch data). Record "no data impact" as a decision and move on.

**Settle the test seams before the stages.** A test seam is the place where tests hook into the code to check the change: a function, a CLI command, a pipeline step's inputs and outputs. Once the scope is settled, and before you draft any stage, propose the seams in a question: seams that already exist come first, then the highest point in the code that still sees the behaviour, and as few as possible, ideally one for the change itself (plus one regression seam per entry point). The user confirms them. They go on the overview's `**Test seams:**` line, and each stage's "How to verify" names the seam it uses. A regression seam (below) is the highest point below the entry point that the change reaches and that runs on local test inputs, so the agent never runs a whole entry point unless nothing smaller exists. Regression seams go on the same `**Test seams:**` line, so there is one list of seams.

**Settle the regression check.** For a plan that affects data, or whose outputs should stay the same, ask these questions, each with a recommended answer, using step 1's tracing. The agent runs the seams; the user runs the manual commands.
- *Entry points.* Which entry points does the change reach, and which are left out, each with a reason (they go on the `Not affected:` line)?
- *Seam per entry point.* The regression seam, as defined above. If the change renames or moves it, write `before → after`. If nothing is smaller than the entry point, use the entry point itself, run on the test inputs, and say so. An entry point that the change creates has no "before": its row says "new, no comparison".
- *Test inputs.* Where are the inputs at each seam, frozen locally? A deep seam may need inputs saved once from an existing run; if they don't exist yet, saving them is a stage of its own.
- *Manual command.* The full command for each entry point, and the existing run to compare it against. When no run exists, the compare-against is "none: run the manual command on the default branch first".
- *What "same" means.* Offer the default: identical values or arrays, plus identical CRS, transform, nodata and dtype for rasters, with time fields and time metadata ignored; non-raster outputs (JSON, CSV) are compared after parsing. A tolerance needs a stated reason.

**Park what doesn't belong in this change.** When a bug, enhancement or idea comes up that is out of scope, or a question needs more analysis than this session can give, don't squeeze it into the plan and don't let it disappear when the session ends. Ask whether to park it as a side mission, with your recommendation and a recommended `kind` (bug, enhancement or idea), in the same Q/➡️ format. Parking keeps the plan small and the idea findable later. Only part of an idea may fit this change: plan that part and park the rest.

Stop when no open questions are left. Summarize the decisions in a short numbered list, followed by the glossary terms added or changed and any ADRs written, then the items to park as side missions, and ask the user to confirm before you write any plan files. Writing first and asking later would bake guesses into the plan.

### 3. Draft the plan

Write `00-overview.md` and the stage files using the templates below. The overview starts with `status: draft` until the user approves it.

Set the overview's `issue:` to the issue the plan starts from as `owner/repo#N` (resolve `#N` or a URL to that form), or to `none`.

Then handle side missions by invoking the `side-mission` skill, which owns their format:
- For each item the user agreed to park, have it create a side-mission issue from what was discussed, with the agreed `kind`, and link it from the overview's "Out (non-goals)" list as `owner/repo#N`. If parking stopped, write the item there as plain text with the reason, and repeat the drafted body in the hand-off.

How to cut stages:
- Each stage is a vertical slice that leaves the system working and testable, rather than a horizontal layer ("all the database work"). A stage that can't be verified on its own will hide bugs until the end.
- Size each stage so one focused agent session can finish it. 2–6 stages is typical. If you need more than about 8, the work is probably several changes, so suggest splitting it.
- **Wide refactors.** Use this cut only when a mechanical change, such as renaming or retyping something used all over the code, is too big for one stage to finish in a single commit with the tests passing, or when some callers live in code that can't change in the same commit. A smaller rename stays one ordinary stage. The cut has three kinds of stage. One stage adds the new form while the old one keeps working. Migrate stages, each blocked by that first stage, then move the callers over a batch at a time (for example one package or folder each, as much as one stage can handle); batches that can't keep the tests passing on their own merge with their neighbours into one stage. A last stage, blocked by every migrate stage, deletes the old form. When that last stage has to wait for code outside the repo, `blocked-by` can't express it: start its "What to build" with the condition, and tell the implementer to set the stage back to `todo` and stop if it isn't met yet.
- Use `blocked-by` for the stages that really must come first, not as an automatic chain. Stages without blockers on each other can be built in parallel.
- Name the existing files and modules the implementer should start from; the engineer reviewer checks they exist. Include code only when it encodes a decision prose can't, such as a schema or a function signature.
- For a change that affects data, each stage's "How to verify" names the quality checks from the overview that prove the stage works, and the test data they run on. It names the regression check only when a mid-plan run helps, for example a risky stage early in a long plan. The plan-level run at the last stage needs no mention: `implement-change` does it.

### 4. Review with two subagents

Launch two reviewer subagents in parallel, each with a fresh context. Give them the plan folder path, the repo root and their role, but not your own opinion of the plan, so their read is independent. Tell them to report findings and not to edit any files.

- **Skeptic**: finds gaps. Missing requirements, unhandled edge cases and error paths, acceptance criteria or quality thresholds that are vague or can't be measured, a change that affects data but has a missing or hand-wavy Quality section (including no regression table, an empty or vague "same", an expected change that doesn't name outputs or fields, or a manual run without a compare-against), contradictions between the overview and the stages, test seams that are missing or that the stages' "How to verify" don't use, and scope creep beyond the agreed decisions.
- **Engineer**: checks the plan against the actual code. Do the referenced files and modules exist and work the way the plan assumes? Is the stage order right? Can each stage be built and tested on its own? Do the reference and test data the plan relies on exist, and can the code reach them? Are there hidden migrations, breaking changes or callers the plan missed? Do the test seams exist in the code, or does a stage create them? Check the regression table's entry points against the code: callers the table missed, `Not affected:` reasons that don't hold, and seams that don't exist. Does the codebase already have something that makes a step simpler?

Ask each reviewer to return a list of findings, each with: severity (blocker / major / minor), the file it concerns, the problem, and a suggested fix.

If you can't launch subagents, do both reviews yourself one after the other, re-reading the files with each lens in turn.

### 5. Resolve findings with the user

- Check each finding against the code and drop the ones that are wrong. Say briefly which ones you dropped and why.
- Apply obvious minor fixes directly and list them.
- Put the rest to the user as one more grilling round, in the same Q/➡️ format, with your recommended fix for each.
- Update the files with the outcome and add an entry to the overview's review log. If a decision that has an ADR, or a term already in `GLOSSARY.md`, changes, update those too, through `domain-docs`.

When the user approves, set the overview to `status: todo`. If this approval moves the overview from `draft` to `todo` and `issue:` isn't `none`, comment once on the plan's issue. Here `<r>` and `<n>` are the `owner/repo` and `N` of `issue:`, not the repo from `origin`: `gh issue comment <n> --repo <r> --body-file - <<'EOF'`, with the plan folder, the current branch (`git branch --show-current`, or "detached HEAD" if it is empty), "(local until pushed)" and the stage list. If that issue is a side mission (label `side-mission`), also have `side-mission` record the plan on it (its "Record a plan" section, passing `owner/repo#N`); it stays open, because the PR's `Closes` line closes it. Any other side mission this plan covers, fully or in part, goes through the `side-mission` skill's Planned rule. Approving a plan that is already `todo` or later (a re-plan) posts no comment on the plan's issue. If `gh` fails, the plan files are not affected: say so in the hand-off, with the comment text.

### 6. Hand off

End with the plan folder path, the stage list with each stage's status and blockers, any side-mission issues created or updated, the glossary terms and ADRs written during planning, the linked issue, any parking, comment or side-mission close that stopped, with its drafted text, and how to start implementing with the `implement-change` skill, one stage per run: `/implement-change 03-cloud-mask-v2` picks the next eligible stage, and `/implement-change 03-cloud-mask-v2 stage 02` builds a specific one.

Offer to commit the plan folder and the glossary and ADR changes before implementation starts. Uncommitted files exist only in the current checkout, so other worktrees, branches and sessions would not see the plan. Later, each stage's status change belongs in the same commit as that stage's code, so `status: done` and the code that made it true land together.

## Templates

### 00-overview.md

```markdown
---
change: <Change name>
status: draft        # draft | todo | in-progress | done | cancelled
created: YYYY-MM-DD
issue: owner/repo#N   # or none; a missing key counts as none (older plans)
---

# <Change name>

## Goal
Why this change exists and what it changes for its users. 2–4 sentences.
If it comes from an issue: Built from owner/repo#N.

## Scope
**In:** ...
**Out (non-goals):** ... (parked items link to their side mission, e.g. owner/repo#5)

## Decisions
1. <decision> (why: <one line>)
2. <decision> (why: <one line>) (ADR: [NNNN](../../../docs/adr/NNNN-slug.md), when the decision has one)

## Quality
Affects data: yes | no, outputs unchanged | no data involved

**Test seams:** <where the tests hook into the code to check this change, e.g. `process_scene()`, or the CLI run on the test set; include each regression seam>

If yes:

| Metric | Threshold | Reference data | How it is measured |
|--------|-----------|----------------|--------------------|
| <e.g. cloud-mask F1> | <e.g. ≥ 0.90, and not below current version> | <e.g. 200 labelled scenes> | <script, test or notebook> |

**Test set:** <the fixed AOIs/dates/inputs every stage is checked on, and where they live>
**Compared against:** <current version, a reference product, in-situ data> (for the metrics; the regression table's column is for manual runs)

For "yes" and "no, outputs unchanged" plans, add the regression check. The `**Regression check:**` line is the marker `implement-change` looks for:

**Regression check:** same = identical values; for rasters also CRS, transform, nodata and dtype; time fields and time metadata ignored

| Entry point | Touched by | Test seam (agent runs) | Manual run | Compare against | Expected change |
|---|---|---|---|---|---|
| `sharpen_wrapper.py` | 01, 02 | `sharpen.sharpen_band()` on `tests/data/s2_tile/` | `python sharpen_wrapper.py --scene S2A_20261120_T31UFS --out /data/tmp/sharpen-check` | `s3://weo-runs/sharpen/2026-11-20/` | none |

Not affected: `ingest_wrapper.py` (imports none of the changed modules).

If outputs should be unchanged: the regression check above proves it, with every expected change "none".
If no data is involved: one line saying why.

## Risks
- <risk> (mitigation: ...)

## Stages
Statuses live only in each stage file's frontmatter. They are not repeated here, so branches working on different stages in parallel don't conflict on this file.

| # | Stage | Blocked by |
|---|-------|------------|
| 01 | [<title>](01-<slug>.md) | – |
| 02 | [<title>](02-<slug>.md) | 01 |

## Review log
- YYYY-MM-DD skeptic: N findings (applied: ..., rejected: ... because ...)
- YYYY-MM-DD engineer: N findings (applied: ..., rejected: ... because ...)
```

### NN-<stage-slug>.md

```markdown
---
status: todo         # todo | in-progress | done | cancelled
blocked-by: []       # stage numbers, e.g. [01, 02]
---

# NN – <Stage title>

Part of [<Change name>](00-overview.md).

## What to build
The end-to-end behavior this slice adds. Name the files and modules to start from.

## Acceptance criteria
- [ ] <observable, testable outcome>
- [ ] ...

## How to verify
The tests to run or write, at which test seam from the overview, and any manual check that proves this stage works. For a change that affects data: which quality checks from the overview, on which test data, with which threshold, and the regression check only when a mid-plan run helps.

## Notes
Decisions from the overview that apply here (e.g. "Decision 3"), and gotchas found while exploring.
```

## Re-running on an existing plan

When the plan folder already exists, update it rather than starting over. Humans or agents may already be implementing it, so the status record is what you must protect:

- Keep every stage's `status`. Leave `done` and `cancelled` stages untouched.
- Update `todo` and `in-progress` stages to match the new decisions.
- Never delete a stage file. If a stage is no longer needed, set it to `cancelled` and add a one-line reason under Notes. Then update the `blocked-by` of every stage that lists it: `implement-change` treats a cancelled blocker as never done.
- Give new stages the next free number and express ordering through `blocked-by` instead of renumbering, because other files and commits may already refer to the existing numbers.
- Grill only on what changed (including whether the change now affects data differently; a re-plan that touches data settles or updates the regression table, for example ignored fields after a non-deterministic "before", and adds one to an older plan only if the user wants it), with `domain-docs` invoked as in step 2, so ADRs and glossary terms that the change touches stay true. Run the two reviewers again, and add the outcome to the review log.

## Earth-observation quality checklist

Use this while grilling when a change affects Earth-observation or geospatial data. Not every area applies to every change: pick the ones where the change could make the output wrong, and turn each into a question with a recommended answer. The aim is to leave the grilling with metrics, thresholds, reference data and a test set that the implementer can run without asking anyone.

### Areas to cover

| Area | What can go wrong | Typical checks |
|------|-------------------|----------------|
| Correctness against a reference | Classes, masks or retrieved values are wrong | Accuracy, F1, IoU against labelled samples; RMSE, bias or R² against in-situ or a trusted reference product |
| Geometry | Output is shifted, resampled wrongly or clipped | CRS, resolution, extent and pixel-grid alignment match the spec; co-registration shift under a set number of pixels |
| Values | Wrong units, scaling or nodata handling | Value ranges, dtype, scale/offset, units, consistent nodata value, no NaN where nodata is expected |
| Completeness | Missing tiles, dates or areas | % coverage of the AOI, % nodata or cloud, no missing dates in the requested range |
| Temporal consistency | Jumps between dates caused by processing, not reality | Time series on stable targets stay flat; no step change at sensor or processing-version boundaries |
| Regression | Unintended change compared with the current version | The regression check in the overview: the same inputs through the test seams before and after, expected changes only where intended |
| Format and metadata | Downstream tools can't read the output | Valid COG or other target format, STAC or metadata fields present and correct, file naming convention |
| Operations | The pipeline becomes too slow, expensive or flaky | Runtime, memory and cost per scene or tile; reruns are idempotent (no duplicates, same result) |

### Questions that usually need settling

- **Reference data.** What do we compare against: labelled samples, in-situ measurements, another product, or the current version? Does it exist and can the pipeline reach it? If not, getting it is a stage of its own.
- **Thresholds.** What number counts as good enough? If nobody knows an absolute number, "no worse than the current version" is a valid threshold, but it needs a measured baseline first.
- **Test set.** A small, fixed set of inputs that every stage runs on. Pick a few AOIs and dates that cover the hard cases (heavy cloud, coastline or water edge, orbit or tile boundary, seasonal extremes) and say where they are stored. Small enough to run in minutes, so it gets run.
- **Baseline.** If the current output has never been measured, make "measure the baseline" the first stage. Without it no later stage can show that it improved things or kept them the same.
- **Where the checks live.** Cheap invariants (CRS, dtype, ranges, nodata) go in unit or integration tests. Metrics on the test set go in a validation script or report that a stage can run. Say which, so "How to verify" in each stage can point at it.
