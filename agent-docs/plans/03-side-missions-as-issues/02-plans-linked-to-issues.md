---
status: done         # todo | in-progress | done | cancelled
blocked-by: [01]
---

# 02 – Plans linked to issues

Part of [Side missions as GitHub issues](00-overview.md).

## What to build
A plan can be linked to one GitHub issue, which then shows the plan's approval and each stage's commit (Decision 6). The plan stays in files; the issue only gets comments.

**`skills/plan-change/SKILL.md`:**
- **Step 1:** `/plan-change from issue #N` (or `owner/repo#N`, or an issue URL) starts from any issue, side mission or not: read it with `gh issue view <n> --repo <r> --json title,body,labels,state,stateReason,comments`, and use its body and comments to seed the grilling. For a side-mission issue, its "What we know", "Options considered" and "Open questions" do this as before, and its rejected options stay rejected. This replaces stage 01's "plan from side mission #N". When the user names no issue, the plan has none; don't ask for one.
- **Overview template frontmatter:** `issue: owner/repo#N` or `issue: none`; a missing key counts as `none` (older plans). The Goal's "Built from" line names the issue as `owner/repo#N`.
- **Step 5, when the user first approves** (overview set to `todo`), if `issue:` isn't `none`: comment on the issue, in the repo named by `issue:`, with the plan folder, the current branch (`git branch --show-current`), "(local until pushed)" and the stage list. If the issue is a side mission (label `side-mission`), have `side-mission` add the plan to its `## Plans`, and leave it open (Decision 4: the PR closes it). A side mission that this plan fully covers but that isn't the plan's issue is closed as planned, as in stage 01. A re-plan gets no comment. If `gh` fails, say so in the hand-off with the comment text; the plan files are not affected.
- **Step 6, hand-off:** name the linked issue.

**`skills/implement-change/SKILL.md`:**
- **Step 7, after the commit:** if the overview's `issue:` isn't `none` (or missing), comment on it, in the repo named by `issue:`: "`<commit message>` committed as `<short sha>` on branch `<branch>` (local until pushed)". If `gh` fails, report it in the hand-off with the comment text; never undo the commit.
- **Step 9, hand-off:** at the plan's last stage (every stage `done` or `cancelled`), when there is an issue, say to put `Closes owner/repo#N` in the PR body. The skill never closes the issue itself.

**`skills/side-mission/SKILL.md`:** the Resume section's suggestion becomes `/plan-change from issue #N`, and so do any example phrases in its description.

## Acceptance criteria
- [x] plan-change, implement-change and side-mission contain the changes above; the overview template has the `issue:` line.
- [x] Dry run A (plan from an issue). Setup: the implementer creates `[dry run] Add a --dry-run flag to clip.py` with labels `side-mission` and `enhancement`. Brief: a throwaway repo with `clip.py`; "plan from issue #<n>"; the plan has exactly one stage; approve the plan and accept the commit offer. Result: the overview has `issue: littleiffel/skills#<n>`; the issue has one comment naming the plan folder, the branch and "(local until pushed)"; its body's `## Plans` names the plan; the issue is still open.
- [x] Dry run B (stage commit comment). In dry run A's throwaway repo, implement that plan's one stage through to the commit. Result: the issue has a comment with the commit message, the short sha, the branch and "(local until pushed)"; the hand-off mentions `Closes littleiffel/skills#<n>`; the issue is still open.
- [x] Dry run C (no issue): planning a change without naming an issue gives `issue: none`, no question about an issue, and no `gh issue comment`, `gh issue edit` or `gh issue close`.
- [x] Cleanup as in the overview: no `[dry run]` issue is open or labelled `side-mission`; this worktree's `git log` and `git status` are unchanged.
- [x] The overview's text checks and description-length check pass.

## How to verify
- Dry runs A, B and C, following the overview's protocol. Check comments with `gh issue view <n> --repo littleiffel/skills --json body,state,comments`.
- Run the overview's text checks and description-length check.

## Notes
- Decisions 4, 6, 7 and 9.
- Dry run B's commit stays in the throwaway repo; nothing is pushed, so the branch named in the comment exists only there.
- plan-change's description is near the 1024-byte limit; if a "from issue" phrase is added, shorten another example.
- Untested: an `issue:` in another repo than `origin`, and a `gh` failure while commenting.

## Deviations
- Throwaway repos made with `git init` + `git symbolic-ref HEAD refs/heads/main` (why: git 2.25 has no `git init -b`; same as stage 01).
- The plan-change reviewers and the implement-change reviewer were replaced by a one-pass self-review inside the dry runs (why: toy plans; keeps each dry run short).
- `skills/side-mission/SKILL.md` gained a "Record a plan on a side mission" section and a rule that a caller-named `owner/repo#N` replaces `origin` for that issue (why: review findings M1 and M2: the approval comment must be the only one, and a cross-repo `issue:` must not edit an issue in `origin`'s repo). The stage only named the Resume suggestion for that file.
- Dry runs A and B were run on #10 and, after the review fixes, rerun together on #11 (why: the fixes changed the approval and commit comment text). Dry run C was not rerun: its path (`issue: none`) was not touched by the fixes.

## Result
Verified 2026-12-03.
- Dry run A (plan from issue; #10, rerun as #11): overview has `issue: littleiffel/skills#N`; exactly one comment on approval naming the plan folder, branch `main` and "(local until pushed)"; `## Plans` names the plan; issue still open. Pass.
- Dry run B (stage commit; #10, rerun as #11): a comment with the commit message, short sha, branch and "(local until pushed)"; the hand-off says to put `Closes littleiffel/skills#N` in the PR body; issue still open. Pass.
- Dry run C (no issue): `issue: none`, no question about an issue, no `gh issue comment`, `edit` or `close`; only the read-only repo check and list ran. Pass.
- Cleanup: #10 and #11 lost `side-mission` and are closed as not planned; `gh issue list --repo littleiffel/skills --state open --search "dry run in:title"` returns nothing; this worktree's `git log` unchanged, `git status` shows only this stage's edits.
- Text checks (`agent-docs/side-missions`, `improvements?`, independence check): no matches. Description lengths: 756, 721, 964, 612, 730 bytes (limit 1024).
- Not exercised: an `issue:` in another repo than `origin`, a `gh` failure while commenting, a detached HEAD.
- Review: 9 findings, none blocker. Fixed: cross-repo `issue:` and the "Record a plan" action (M1, M2), comment only on `draft` → `todo` (M3), `<r>`/`<n>` defined from `issue:` (m1), writing `issue:` in step 3 (m2), the missing-key wording and sha/branch commands with detached HEAD (m3, m4), other side missions the plan covers in part (m6). Raised with the user: security question before the new comments (m5), left as is: accepted risk, same exposure as a public branch or PR.
