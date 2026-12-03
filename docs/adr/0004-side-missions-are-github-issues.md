# Side missions are GitHub issues

Side missions are issues in the GitHub repo of `origin`, labelled `side-mission` plus one kind label (`bug`, `enhancement` or `idea`). The skills no longer read or write `agent-docs/side-missions/`: nothing is migrated or synced, so existing side-mission files stay as they are, unread. There is no setup step: the repo comes from `origin`, and the `side-mission` skill creates the labels before the first issue it files in a session. Status is GitHub's state (open, closed as completed, closed as not planned); History is the issue's comments. In issues a side mission is `#N`; in committed files `owner/repo#N`, because GitHub doesn't link `#N` there. A side mission that is itself a plan's issue stays open, and the PR's `Closes` line closes it; one that other plans (or none) fully cover is closed as completed with a comment naming them. Plans stay in files and may be linked to an issue (`issue:` in the overview), which gets a comment when the plan is approved and after each stage commit.

This replaces [ADR 0002](0002-side-missions-are-files.md). Its objection was the setup each repo needed before an issue tracker could be used; with `gh` and the label check built into the skill, that cost is zero. One source of truth, collision-free numbers, and visibility in GitHub and Orca Tasks are now worth more than keeping all state in files.

## Considered Options

- **Side-mission files** ([ADR 0002](0002-side-missions-are-files.md)): work in any repo with nothing set up, and travel with branches, but numbers collide across worktrees and Orca Tasks stays empty. Replaced.
- **Syncing files and issues**: two sources of truth that drift apart. Rejected.
- **Whole plans and stages in issues**: a bigger change, parked as [littleiffel/skills#5](https://github.com/littleiffel/skills/issues/5).

## Consequences

- A hard break: repos with old side-mission files lose them from planning until someone files them as issues by hand.
- An issue in a public repo is public as soon as it is created, before any branch is pushed, so the skill names the repo and asks first about security-sensitive findings.
- No file fallback: without a GitHub `origin`, a logged-in `gh` and issues turned on, parking stops and hands the drafted body back to the caller.
