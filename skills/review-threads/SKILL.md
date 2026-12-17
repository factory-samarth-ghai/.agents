---
name: review-threads
description: Triage and address review comments on the user's own pull request. Use when the user asks to handle, answer, address or resolve PR review comments or bot findings. Proposes a plan first; changes code, replies or resolves threads only after the user approves.
---

# Review threads

Two phases. Phase 1 is read-only. Phase 2 runs only after the user says which items to do.

If `~/.agents/skills/local/repos/<repo-folder-name>.md` exists, read it for that repository's review conventions and scoped test commands. If the repository has its own PR-fixing skill, follow its rules where they are stricter.

## Phase 1: triage (read-only)

1. Collect unresolved review threads with the GraphQL query in the pr-status skill (add `id` to each thread node), plus review summaries and bot comments (`gh pr view <pr> --comments`).
2. For each item, read the code it points at on the current HEAD; outdated threads may already be fixed.
3. Decide per item:
   - **Fix**: a real defect or a clear improvement in scope.
   - **Deflect**: a preference, already handled, or not applicable; reply with the reason.
   - **Escalate**: needs the user's judgment (design choice, scope change, disagreement).
   A real defect is never deflected as "out of scope"; fix it or escalate it.
4. Show one table and stop:

| # | Author | file:line | Ask (one line) | Real defect? | Action | Effort S/M/L | Draft reply |

Ask which rows to do, and whether any draft reply should change.

## Phase 2: act (after approval)

1. Make only the approved fixes, smallest diff each. Run the scoped checks for touched files.
2. Show the diff and check results. Ask before committing and pushing.
3. After the push, for each handled thread: reply first (say what changed and the commit, or why not), then resolve:

```bash
gh api graphql -f query='mutation($id:ID!){ resolveReviewThread(input:{threadId:$id}){ thread{ isResolved } } }' -f id=<thread-id>
```

4. Leave escalated threads open. Re-run the thread query and confirm only escalated ones remain unresolved.

## Rules

- No replies, resolves, commits or pushes before the user's OK.
- Never resolve a thread without a reply. Don't resolve other people's open questions just to clear the list.
- Don't edit the PR title or description unless asked.
