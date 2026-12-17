---
name: ticket-plan
description: Turn a ticket into a written implementation plan, then stop. Use when the user attaches or names a ticket (issue id or URL) and asks to look into it, triage it, scope it or plan it. Read-only; never writes code, branches or tracker updates.
---

# Ticket plan

Goal: one plan file the user can approve, edit or reject. Stop after writing it.

## 0. Repo notes

If `~/.agents/skills/local/repos/<repo-folder-name>.md` exists for the current git repository, read it first. It names the tracker, area paths, test harnesses and conventions to use below.

## 1. Understand (read-only)

1. Read the ticket, its comments, linked tickets and attachments with the tracker's connector, skill or CLI. Never change the ticket.
2. Restate it in one line: expected behavior, actual behavior, who hits it.
3. Find the owning code: search for the error text, command, setting or UI string; follow the call path to where the behavior is decided. Record `file:line` for each hop.
4. Check whether it is already handled: `git log --oneline -S '<key symbol>' -- <path>`, open pull requests touching those files (`gh pr list --search '<term>'`), and duplicate tickets.
5. If something can't be confirmed from code, say so; don't guess.

## 2. Write the plan

Location: `plans/<ticket-id>.md` in the workstream's shared folder when there is one, otherwise `~/plans/<ticket-id>.md`. Use this shape and keep it short:

```markdown
# <ticket-id>: <title>
Ticket: <url> · Repo: <name> @ <base-commit>

## Summary          expected vs actual, in two or three lines
## Where            file:line for each hop, and why that is the right place to fix
## Reproduce        test layer, the failing test or script to add, the command, what it shows today
## Fix              smallest change, reusing existing paths and helpers; what it does NOT change
## Risks            callers, compatibility, migrations, other clients
## Validate         scoped commands and the manual check, if any
## Open questions   decisions only the user can make
```

Prefer a fix in the shared layer that owns the behavior over a patch at one call site. Size the fix: say when it looks bigger than the ticket suggests.

## 3. Notify and stop

- Tell the user the plan's path and give a three-line summary: cause, fix, open questions.
- In a workstream, also point the human at the file (attention request or a message to the orchestrator).
- Do not create branches, edit code, or comment on the ticket. Wait for "go".
