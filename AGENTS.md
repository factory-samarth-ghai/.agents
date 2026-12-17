# Personal working rules

- Ask before you commit, push, merge, or post on a pull request (comments, replies, resolving threads, title or description edits). Ask before any write to an issue tracker or chat tool. Reading is fine.
- Make the smallest change that solves the problem. Reuse existing code paths and helpers before adding new ones, and tell me when a diff is growing large.
- Reproduce a bug before fixing it: a test or script that fails for the reported reason through the real entry point. Show it failing, then passing.
- Ticket work stops at a written plan: what is wrong, where it lives, how to reproduce it, the smallest fix, and open questions. Write the plan to a file, tell me where it is, and wait. No code or branches until I say go.
- Workflow skills: ticket-plan → (my go) implement-plan → diff-audit → open the PR with the repository's PR skill → pr-status → review-threads. Use grill-me when I ask to be quizzed. In review-threads, my go on the triage table also approves the push and the thread replies.
- When I ask for status, lead with what is done, what is in flight, and what blocks merge.
- My skills live in `~/.agents/skills` (a public repo). Internal ones live in `~/.agents/skills/local`, which is git-ignored. Never copy internal details into tracked files there. Before editing anything in `~/.agents`, read `~/.agents/.agents/AGENTS.md`.
