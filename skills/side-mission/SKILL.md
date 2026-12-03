---
name: side-mission
description: Keep work found along the way that the current context doesn't need to solve (a bug, an enhancement or an idea) as a GitHub issue labelled side-mission in the repo of origin, so it survives across sessions and can be picked up from anywhere. Use this whenever the user wants to note, park or save something for later, resume or continue the analysis on an earlier side mission, list or review side missions, or close or reject one, with phrases like "note this bug for later", "park this idea", "add a side mission", "resume side mission #12", "what side missions do we have". Also used by plan-change, implement-change and review-diff to park findings that are out of scope. Not for planning committed work: that is plan-change.
---

# Side missions

A side mission is work found along the way that the current context doesn't need to solve: a bug, an enhancement or an idea. It is a GitHub issue in the repo of `origin`, labelled `side-mission` plus one kind label, so it survives the end of a session and can be picked up later by the user, by another session, or by `plan-change` when it becomes real work. The reasons are in `docs/adr/0004-side-missions-are-github-issues.md`.

Three kinds of project knowledge outlive a session, each in its own place: `GLOSSARY.md` holds the terms, ADRs in `docs/adr/` hold settled decisions, and side missions hold what is not yet settled or not yet done.

A side mission is useful only if someone who has never seen the original conversation can read it and continue from where it stopped. Write for that reader: concrete findings, numbers, file and data paths, and a clear next step, rather than a transcript of what was said. Large data and analysis outputs stay out of the issue; link their location from "What we know" instead.

## Repo check

Before the first `gh` call of a session, run `git remote get-url origin` on its own, then `gh repo view "<that url>" --json nameWithOwner,visibility,hasIssuesEnabled` (it accepts SSH and HTTPS URLs). Stop, with the reason, when there is no `origin` (don't let `gh` guess another remote), it isn't on GitHub, `gh auth status` fails, or `hasIssuesEnabled` is false. Every later `gh` call passes `--repo <nameWithOwner>`, because in a fork `gh` can default to the upstream repo. When a caller names an issue as `owner/repo#N` (a plan's `issue:`), every call about that issue uses that `owner/repo` instead, and the check above is for `origin` only.

**When this skill stops or a `gh` call fails**, show the full drafted title and body, and say what did and didn't land (for example "issue #12 created, History comment failed"), so nothing is lost. Retry a failed comment or edit once; never run `gh issue create` again once an issue number exists, and give the caller the `#N` together with the text that didn't land. Any `gh label create` error other than "already exists" (no permission, say) counts as a failed `gh` call. When another skill invoked this one, hand that back to it, so it repeats it in its own hand-off.

## Kinds

- `bug`: something behaves wrongly.
- `enhancement`: new behaviour someone wants, or making existing code, docs or tooling better (a cleanup, a refactor, a faster path).
- `idea`: something worth exploring before anyone knows whether to build it.

The kind is a label with the same name.

## Statuses

A side mission has no status field: GitHub's state is the status.

- **open**: nothing is scheduled yet, or the analysis is ongoing.
- **done**: solved directly, without a plan (for example a small bug fixed in one commit). Closed as completed, with a comment naming the commit.
- **rejected**: decided against. Closed as not planned, with a comment giving the reason, so it isn't proposed again without new information.
- **planned**: everything in it is covered by one or more plans. Closed as completed, with a comment naming the plan(s), only when plans linked to *other* issues (or to none) cover all of it. A plan is linked to an issue when its `00-overview.md` has `issue:` naming it; a missing key counts as `none`. A side mission that is itself a plan's issue stays open: the PR's `Closes` line closes it. When only part of a side mission has become a plan, it stays open, and its `## Plans` section shows which plans took which parts.

## References

In issues and comments, a side mission is `#N`. In committed files always write `owner/repo#N` or the issue URL, because GitHub doesn't link `#N` inside files. Never delete a side-mission issue: plans and other files link to it, and rejected ones are a record of what was considered.

## What to do

Work out which of these the user wants. If it's unclear, ask.

### Capture a new side mission

1. Look for a duplicate: `gh issue list --repo <r> --label side-mission --state all --limit 1000 --search "<words>" --json number,title,state,stateReason`. An open match: comment on it instead of creating one, and tell the user you did. A match closed as completed or as not planned: show it with its closing comment (for not planned, its rejection reason) and ask before filing it again. When another skill invoked this one, don't file: hand the match and its closing comment back, and let the caller ask.
2. Before the first create of the session, create the labels `side-mission`, `bug`, `enhancement` and `idea` with `gh label create <name> --repo <r>`. Never use `--force`, which overwrites an existing label's colour and description; "already exists" is fine. Say in one line which labels were new. Name the repo and whether it is public: an issue in a public repo is public as soon as it is created.
   Every time, before any `gh issue create`, and before commenting on an existing issue in step 1: if the repo is public and the finding looks security-sensitive (a credential, an exploitable bug), ask first, even when another skill invoked this one. On a no, stop as described under Repo check: show the drafted body (leave the secret itself out) and hand it back.
3. Pick a `kind`, then create the issue from the template below, using what the conversation already contains: `gh issue create --repo <r> --title "<short title from the summary>" --label side-mission --label <kind> --body-file -`, with the body as a quoted heredoc (`<<'EOF'`, so backticks and `$` in it are not run by the shell; keep backticks and `$` out of the title). Then add a first comment as the History line, saying where it came from: `gh issue comment <n> --repo <r> --body-file - <<'EOF'`, always with a quoted heredoc. Ask only for what you can't infer. Capturing should be quick, because a slow capture means things don't get captured. "Summary" and "Resume here" are the two sections that must be filled; for a small bug, "Resume here" is the reproduction or the fix step. The others can say "Nothing yet".

When another skill (such as `plan-change`, `implement-change` or `review-diff`) invokes this one to park something, create the issue straight from the conversation without asking questions (apart from step 2's security question; a duplicate is handed back, see step 1), use the `kind` the caller passes (infer one if it passes none), then return to that workflow. The History comment says where it came from, using what the caller tells you, e.g. "split off while planning 03-cloud-shadow" or "found while building stage 02 of 03-cloud-shadow". Tell the caller the issue as `owner/repo#N`.

### Resume a side mission

1. Read the issue: `gh issue view <n> --repo <r> --json title,body,labels,state,stateReason,comments` (plain `--comments` leaves out the body when not on a terminal), and any plans listed under `## Plans`.
2. Tell the user in a few lines where it stands: the summary, what is known, what is still open, and the "Resume here" step.
3. Continue the work with the user. Finding facts in the code, data or docs is your job, so use subagents for broad searches instead of asking the user. When the work settles a term, or a decision that may deserve an ADR (the `domain-docs` skill has the test), invoke `domain-docs`, so it lands in `GLOSSARY.md` or `docs/adr/` and not only in the issue.
4. Write findings into the body as you go, not only at the end. Sessions end without warning and context gets compacted, and anything not written down is lost, which is the very problem side missions exist to solve. Re-read the body right before each `gh issue edit <n> --repo <r> --body-file -` (here and when adding to `## Plans`), so edits made on GitHub meanwhile aren't lost.
5. Before you stop, update "Resume here" with the next concrete step, and add a History comment summarizing the session, naming any glossary terms and ADRs written.

If the work shows the side mission is ready to build, suggest `/plan-change from issue #N`. Planning is that skill's job. If it is small enough to fix directly, fix it with the user and close it as done.

### List side missions

`gh issue list --repo <r> --label side-mission --state all --limit 1000 --json number,title,labels,state,stateReason,updatedAt`. Show a table: `#N`, kind, status (open, or closed as completed / not planned), last updated, title. Put open first.

### Close a side mission

Always add the comment first and close afterwards: `gh issue close --comment` drops the comment on an already closed issue.

- **Done**: comment with the commit that solved it, then `gh issue close <n> --repo <r> --reason completed`.
- **Rejected**: comment with the reason (if the user hasn't given one, ask for it: a rejection without a reason will be proposed again later), then `gh issue close <n> --repo <r> --reason "not planned"`.
- **Planned**: record the plan (next section), and comment naming it. Close with `--reason completed` only when plans linked to other issues (or to none) cover all of it; otherwise leave it open and say in the comment which part was planned, or, if it is the plan's own issue, that the PR's `Closes` line will close it.

### Record a plan on a side mission

Add `- <plan folder> (branch <branch>): <the part it covers>` to `## Plans` (replacing "None yet."): re-read the body, then `gh issue edit <n> --repo <r> --body-file -`. This writes no comment; a caller that wants one (`plan-change` comments once at approval) writes it itself, and Close → Planned adds its own when it closes.

## Template

The issue body has no frontmatter. The kind and the `side-mission` label are labels; created and updated dates come from GitHub; History is the issue's comments.

```markdown
## Summary
What it is, in 2–4 sentences.

## Why it matters
The problem it solves or the opportunity, and for whom.

## What we know
Findings so far, each with its evidence: numbers, file paths, data locations, links to notebooks or runs. Date entries when they come from different sessions.

## Options considered
- <option>: <pros, cons, and whether it is still open or ruled out, and why>

## Open questions
- <question> (what would answer it)

## Resume here
The next concrete step for whoever picks this up, specific enough to start without re-reading the whole history.

## Plans
- <plan folder> (branch <branch>): which part of this side mission it covers
```

An issue with no plan yet says "None yet." under `## Plans`.
