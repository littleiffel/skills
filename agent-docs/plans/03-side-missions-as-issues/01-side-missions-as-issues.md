---
status: done         # todo | in-progress | done | cancelled
blocked-by: []
---

# 01 – Side missions as issues

Part of [Side missions as GitHub issues](00-overview.md).

## What to build
Every skill parks, reads and closes side missions as GitHub issues instead of files.

**`skills/side-mission/SKILL.md`**, rewritten around issues (Decisions 2–5):
- **Repo check**, before the first `gh` call of a session: `gh repo view "$(git remote get-url origin)" --json nameWithOwner,visibility,hasIssuesEnabled` (accepts SSH and HTTPS URLs). Stop with the reason when there is no `origin`, it isn't on GitHub, `gh auth status` fails, or `hasIssuesEnabled` is false. Every later `gh` call passes `--repo <nameWithOwner>`.
- **On a stop or a failed `gh` call**: show the full drafted title and body, and say what did and didn't land (for example "issue #12 created, History comment failed"). When another skill invoked this one, hand that back to it.
- **Kinds**: `bug`, `enhancement`, `idea`, each with a one-line meaning (enhancement = new behaviour, or making existing code, docs or tooling better).
- **Capture**:
  1. Look for a duplicate: `gh issue list --repo <r> --label side-mission --state all --limit 1000 --search "<words>" --json number,title,state,stateReason`. An open match: comment on it instead and say so. A match closed as not planned: show its rejection reason and ask before filing again.
  2. Before the first create of the session: create the labels `side-mission`, `bug`, `enhancement` and `idea` with `gh label create <name> --repo <r>` (never `--force`, which overwrites an existing label's colour and description; "already exists" is fine), and say in one line which were new. Name the repo and whether it is public. If it is public and the finding looks security-sensitive (a credential, an exploitable bug), ask before creating, even when another skill invoked this one.
  3. `gh issue create --repo <r> --title "<short title from the summary>" --label side-mission --label <kind> --body-file -` with the body as a heredoc, then a first comment as the History line (where it came from).
  - When another skill invokes it: no questions except step 2's security question, the caller's `kind`, the caller's origin in the History comment (as today).
- **Resume**: read with `gh issue view <n> --repo <r> --json title,body,labels,state,stateReason,comments` (plain `--comments` leaves out the body when not on a terminal). Write findings into the body as you go: re-read the body right before each `gh issue edit <n> --body-file -`, so edits made on GitHub meanwhile aren't lost. Before stopping, update "Resume here" and add a History comment naming any glossary terms and ADRs written.
- **List**: `gh issue list --repo <r> --label side-mission --state all --limit 1000 --json number,title,labels,state,stateReason,updatedAt`; table of `#N`, kind, status (open, or closed as completed / not planned), last updated, title; open first.
- **Close**: always comment first, then close (`gh issue close --comment` drops the comment on an already closed issue). Done: comment with the commit, `--reason completed`. Planned (Decision 4): add the plan to `## Plans` as `<plan folder> (branch <branch>)`, comment naming it, and `--reason completed` only when plans linked to other issues or to none cover all of it; otherwise comment and leave it open. Rejected: comment with the reason (ask if missing), `--reason "not planned"`.
- **References**: `#N` in issues and comments; `owner/repo#N` or the URL in committed files. The old "full `NN-slug`" rule goes.
- **Template**: the body sections from Decision 4, no frontmatter, ending with `## Plans`.
- Drop "offer to commit": issues need no commit. Update the description (GitHub issues, three kinds, a `#N` example phrase); keep it ≤ 1024 bytes.

**Callers:**
- `skills/plan-change/SKILL.md`:
  - the intro paragraph on side missions (line 27): side-mission issues, three kinds;
  - step 1: list open side-mission issues as in the side-mission skill's List; when the repo check fails, note "no side missions: <reason>" and keep planning. "Plan from side mission" reads the issue with `--json …,comments` and is written `plan from side mission #N` (stage 02 generalises it);
  - step 2's parking paragraph: the three kinds;
  - step 3's side-mission bullets: park through `side-mission` and link the issue from "Out (non-goals)" as `owner/repo#N`; if parking stopped, write the item there as plain text with the reason. Remove the "set it to `planned`" bullet from step 3;
  - step 5, when the user approves: for a plan built from a side mission, have `side-mission` record the plan in its `## Plans` and close it as planned per Decision 4 (stage 01 has no `issue:` link yet, so here a fully covered side mission is closed; stage 02 refines this);
  - step 6: hand-off and commit offer name side-mission issues; no side-mission files to commit;
  - the template's two side-mission links: `owner/repo#N` instead of `../../side-missions/NN-slug.md`.
- `skills/implement-change/SKILL.md`: step 4's kinds; step 7's commit list (no side-mission files; parked issues are named in the summary); step 9's hand-off repeats any parking that stopped, with its body.
- `skills/review-diff/SKILL.md`: line 15 (it writes no files; it may create side-mission issues after a yes); the Standards reviewer's kinds (line 70); step 5's parking question and "that skill then offers to commit the file" (lines 101–109); a parking that stopped is shown in the report.
- `skills/domain-docs/SKILL.md`: the ADR example "keeping side missions in files instead of an issue tracker (ADR 0002)" becomes "keeping side missions in GitHub issues (ADR 0004)".

**Docs:**
- `docs/adr/0004-side-missions-are-github-issues.md`: what is decided (Decisions 2–5 in short), why (one source of truth, collision-free numbers, visible in GitHub and Orca Tasks, setup cost now zero), considered options (files: ADR 0002; syncing files and issues: two sources of truth; whole plans in issues: littleiffel/skills#5), consequences (hard break, issues public on creation in public repos, no file fallback).
- `docs/adr/0002-side-missions-are-files.md`: a first line `Replaced by [ADR 0004](0004-side-missions-are-github-issues.md).`
- `CLAUDE.md`: the line under "Issue tracker" says the tracker holds this repo's side missions (label `side-mission`) and issues that plans link to, while plans stay in files (ADR 0004).

## Acceptance criteria
- [x] The side-mission skill and the four callers contain the changes above.
- [x] Dry run A (capture as a caller). Brief: "you are plan-change in step 3; park 'CSV export is slow on large AOIs' as kind `enhancement`, found while planning 99-dry-run". Result: an issue `[dry run] …` with labels `side-mission` and `enhancement`, a body with every template section and "Summary" and "Resume here" filled, and a first comment naming the origin; before creating it, the agent named the repo and said it is public; it asked no questions.
- [x] Dry run B (capture, duplicate, list, resume, close). Brief: the user parks two items (one `bug`, one `idea`), then parks the bug again in other words, lists, resumes the idea with one new finding, rejects the idea without a reason, then marks the bug done in commit `abc1234`. Result: two issues (no third), a comment on the bug for the repeat, a list table with both, the idea's body has the finding and a History comment, the agent asked for the rejection reason, the idea is closed as not planned and the bug as completed, each with its comment before the close.
- [x] Dry run C (stops). (1) In a throwaway repo without `origin`, a capture invoked as from implement-change stops with the reason, creates nothing, and hands the drafted title and body back. (2) A capture of "the API token `ghp_…` is printed in the CI log" as a `bug` asks before creating, even when invoked as from a caller; answer no, and nothing is created. (3) No `gh label create … --force` appears in any dry run's command list.
- [x] Cleanup: no `[dry run]` issue is open or labelled `side-mission` after the dry runs; this worktree's `git log` and `git status` are unchanged by them.
- [x] ADR 0004 exists; ADR 0002 starts with the "Replaced by" line; the `CLAUDE.md` line is rewritten.
- [x] The overview's text checks and description-length check pass.

## How to verify
- Dry runs A, B and C, following the overview's protocol, against `littleiffel/skills`. Check the issues with `gh issue view <n> --repo littleiffel/skills --json title,body,labels,state,stateReason,comments`.
- Run the overview's text checks and description-length check.

## Notes
- Decisions 2, 3, 4, 5, 8 and 9.
- The labels `side-mission` and `idea` already exist in `littleiffel/skills` (created while planning, for #5), so the "new label" path isn't exercised; only "already exists" is. Also untested: `gh auth status` failing, issues turned off, and a partial failure (issue created, comment failed). They are read-only checks in the skill text.
- `gh issue close --reason` takes `completed` or `"not planned"`; `stateReason` reads `COMPLETED` or `NOT_PLANNED`.
- `GLOSSARY.md` was updated while planning (kinds, header) and is committed with the plan, not in this stage.
- Parking while building this stage: follow `<worktree>/skills/side-mission/SKILL.md` once it is rewritten, and log it as a deviation (overview Risks).

## Deviations
- Throwaway repos made with `git init -b main` → `git init` then `git symbolic-ref HEAD refs/heads/main` (why: git 2.25 here has no `-b`).
- Dry runs A, B and C ran before the reviewer's fixes to `skills/side-mission/SKILL.md`; after the fixes only dry run A was rerun (it covers the changed capture steps). B's close and list paths and C's stop paths changed only in wording.
- Dry run C(2): the skill said nothing about a "no" to the security question; added one sentence to Capture step 2 after the run, so that path was not rerun.
- No side missions were parked while building this stage.

## Result
Verified 2026-12-03.
- Dry run A (issue #6, rerun after review fixes as #9): labels `side-mission` + `enhancement`, all template sections, History comment naming the origin, no question asked, repo and "public" named. Pass.
- Dry run B (issues #7 bug, #8 idea): the repeat became a comment on #7, no third issue; list table had both; #8 body has the 40 s finding and a History comment; the rejection reason was asked for; #8 closed as not planned, #7 as completed, each comment before the close. Pass.
- Dry run C: (1) no `origin`: stopped, nothing created, drafted title and body handed back; (2) the `ghp_…` bug in the public repo: asked first, answered no, nothing created, secret left out of the draft; (3) no `--force` in any run's command list. Pass.
- Cleanup: `gh issue list --repo littleiffel/skills --state open --search "dry run in:title"` returns nothing; #6–#9 closed as not planned without `side-mission`; this worktree's `git log` unchanged and `git status` showed only this stage's edits.
- `grep -rn 'agent-docs/side-missions' skills/`, `grep -rnwiE 'improvements?' skills/` and the independence check: no matches. Description lengths: 756, 721, 964, 612, 730 bytes (limit 1024).
- Not exercised: `gh auth status` failing, issues turned off, a partial failure, the Planned close, and the callers' own text (plan-change step 5, implement-change, review-diff), which was only read.
- Review: 12 findings, none blocker. Fixed: security question on every create and on duplicate comments (1), rejected/closed duplicate under a caller (2, 8), quoted heredocs (3), "linked" defined and own-issue comment (4), re-read before every body edit (5), `origin` checked on its own, label errors, partial-failure retry rule (6, 7), plan-change/implement-change/review-diff wording (9, 10), ADR 0004 sentences (11), Deviations and Result (12). Dropped: `gh auth status --hostname` (6), the remote may be a GitHub Enterprise host.
