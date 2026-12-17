---
name: diff-audit
description: Audit the current branch's diff for scope, size and test quality before opening or updating a pull request. Use when the user asks whether a change is ready, too big, well tested, or worth trimming. Reports only; does not edit.
---

# Diff audit

Question to answer: is this the smallest correct change for its goal, and do its tests prove it? Report findings; change nothing.

## Setup

1. First, before any other command, run the repo-notes check:
   ```bash
   N=~/.agents/skills/local/repos/$(basename -s .git "$(git remote get-url origin 2>/dev/null)" 2>/dev/null).md
   [ -f "$N" ] && echo "READ $N" || echo "no repo notes"
   ```
   If it prints `READ`, read that file in full now; use its **Conventions**, **Testing** and **PR** sections (default branch, contract rules, test rules, review skills) in the checks below.
2. Base: `git merge-base HEAD origin/<default-branch>` (fetch first if stale). Diff = base..HEAD plus uncommitted changes.
3. `git diff --stat <base>`; split lines into code vs tests vs generated.
4. State the goal in one line from the ticket, plan file or PR description. If none exists, ask.

## Check

- **Size vs goal.** Does the line count fit the goal? Name the largest hunks that don't serve it.
- **Scope.** Unrelated refactors, renames, formatting, drive-by fixes, debug leftovers, commented-out code, TODOs.
- **Reuse.** New helpers, types, flags or code paths that duplicate something already in the repo (search before claiming).
- **Fix lives in the right layer.** A patch at one call site when the shared owner should change, or the reverse.
- **Tests can fail.** Each test would fail if the change were reverted; no tests that only assert mocks, snapshots of the implementation, or `toBeDefined`. For a bug fix, give the command that shows the new test red on the base and green on HEAD; run it only if the user asks.
- **Contracts.** Changes to public APIs, protocol or schema types, config keys, CLI flags or persisted formats: is the version step, migration or doc update the repo requires present?
- **Behavior callers rely on.** Changed defaults, error shapes, ordering or timing.

## Report

```text
Goal: <one line>     Diff: +A −D across N files (code X / tests Y)
Must fix      file:line, problem, smallest fix
Should fix    ...
Consider      ...
Cut list      hunks that can go with no loss
```

Keep each finding one or two lines with evidence. For bug hunting or a simplification pass, suggest the repository's own review and simplify skills rather than repeating them here.
