---
name: review-threads
description: "Use when the user asks to handle, address or answer review comments on their own PR: read every unresolved thread and bot finding, give one triage table, and stop; on the user's go, fix, test, push and reply on each thread."
---

# Review Threads

Two phases, one gate. Phase 1 reads everything and produces one table. Phase 2 runs only on the user's go, and that go covers the push and the replies.

## Act

Usage: `/review-threads [PR number | URL]` (default: the current branch's PR).

Read `references/workflow.md` in full, then follow its steps in order.

## Rules

1. **Read every unresolved thread**, all pages, bots included, plus review bodies and conversation comments. Never triage from the first page or from notifications.
2. **Phase 1 output is exactly one table** (template in step 3) and one line asking for the go. No other prose.
3. **Never change code, push, reply or resolve before the go.**
4. **The go is the push approval for this flow.** It overrides the general "ask before you push" rule, for the approved rows only. It never covers force-pushing, rebasing, other branches, edits outside the approved rows, or the PR title and description.
5. **A real defect is never "None".** Fix it, or mark it `Your call` with the exact decision.
6. **No hedging in the table.** If you cannot say what the change is, the row says `Investigate: <what you would read or run>`.
7. **Reply before resolving, and keep replies to one or two sentences**: what changed and in which commit, or why nothing changed.
8. **Never reply into a pending review** (step 5).

## Failure map

| Symptom | Action |
|---|---|
| REST reply returns 422 "one pending review" | A pending review exists: run the step-5 check; never route around it with GraphQL |
| Thread is outdated | Read the current code; if it is already fixed, the row is `None: fixed in <sha>` |
| Reviewer or bot proposed a specific patch | Treat it as one option; the row names the change you would actually make |
| Scoped tests fail after the fix | Caused by the approved change: fix it. Otherwise stop and report before pushing |
| CI fails after the push | Caused by your change: fix and push (the go covers it). Unrelated: report it, don't fix it |
| New comments arrive during phase 2 | Finish the approved rows; add the new threads to the report as a new table |
| The repo has stricter review rules (notes **Review**) | Follow the stricter rule |
