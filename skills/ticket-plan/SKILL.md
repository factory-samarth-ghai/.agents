---
name: ticket-plan
description: "Use when the user names or attaches a ticket (id, URL or pasted text) and asks to look into it, scope it or plan it: research the code and its conventions, ask every open question, and write a fixed-format plan for approval. Read-only; never writes code, branches or tracker updates."
---

# Ticket Plan

Turn one ticket into one approved plan. The plan is the contract `implement-plan` executes: written for a person, it names every file that will change and why, cites the source of every convention it follows, and leaves nothing open.

## Act

Usage: `/ticket-plan <TICKET-ID | URL | pasted text>`.

Read `references/workflow.md` in full, then follow its steps in order. Write the plan from `references/plan-template.md`, never from memory.

## Rules

1. **Never edit repo files, create branches, or write to the tracker.** Running existing commands, tests and the app to observe behavior is allowed.
2. **Never cite a path, symbol, line, command or convention you have not read in this session.** `rg` it first.
3. **Every convention the plan follows names its source**: a doc path and heading, an `AGENTS.md` line, or a sibling implementation at `file:line`. "Common practice" is not a source.
4. **Every file expected to change is listed** with what changes and why. A file the build later needs that the plan didn't list is a plan failure.
5. **Ask during planning, never in the plan.** Unresolved choices are asked one at a time and answered before the plan is written. The plan has no "Open questions" section; a plan with an unknown in it is not ready.
6. **No hedging in Root cause or Changes.** "Likely", "probably", "should", "might", "I think" mean the research is unfinished: keep reading, or ask.
7. **Every Testing row says what it proves and why it fails today.** A test that cannot fail is not a row.
8. **Plain language.** A teammate who hasn't read the code can follow the Summary and Changes. Define a term the first time or drop it.
9. **Stop after delivering.** Approval is the user's explicit "go" or "approved"; nothing else counts.

## Failure map

| Symptom | Action |
|---|---|
| Already fixed, or a PR is open for it | Stop at step 3; report the commit or PR instead of a plan |
| Ticket has no acceptance criteria | Derive them from ticket and code; confirm them as question 1 (step 5) |
| Two credible fixes | Ask which (step 5) with your recommendation and each one's cost; never pick silently |
| Can't name the root cause's file and symbol | Not done: narrow further (step 4), or turn the gap into a question |
| `implement-plan` reports the test passes before the fix | The cause was wrong: redo steps 3–7 and get a fresh approval |
| You needed a repo fact the notes don't have | Use it, and list it under "Repo notes to add" when delivering |
| A rule in the plan came from habit, not a source | Find its source or drop it |
