# Ticket-plan workflow

Fire TodoWrite with one item per step on your first tool call. Mark a step done only when its output exists.

## 0. Repo notes (always first)

Run before any other step, and again whenever you move into a different repository:

```bash
N=~/.agents/skills/local/repos/$(basename -s .git "$(git remote get-url origin 2>/dev/null)" 2>/dev/null).md
[ -f "$N" ] && echo "READ $N" || echo "no repo notes"
```

If it prints `READ`, read that file in full now. Its **Tracker**, **Conventions**, **Areas** and **Testing** sections replace the generic defaults below; this skill's Rules still bind. If the session is not inside the ticket's repository, find the repository from the ticket, `cd` into it (or a clean worktree of it), and rerun this step.

## 1. Read the ticket (read-only)

- Fetch the ticket, every comment, linked tickets, attachments and linked PRs with the tracker tool the notes name (connector, CLI or skill). Never edit, comment, assign or change state.
- Write down in your own words: what happens, what should happen, who hits it and how, and the acceptance criteria. Missing criteria become question 1 in step 5.

## 2. Find the conventions (before reading code in depth)

1. Collect the written standards for the area: the root `AGENTS.md`, every `AGENTS.md` in a directory between the root and the area, `CONTRIBUTING*`, and each `docs/**` file whose title matches the area or the kind of change (tests, errors, protocol, API, UI). Read titles first; read in full each one that applies, at most six.
2. Find one or two sibling implementations: the nearest code that already does the same kind of thing (another handler, RPC method, test of the same kind). Record each as `file:line`.
3. Start the Conventions table: convention, source, how the plan will follow it. These rows bind step 6.

## 3. Map the code and check for prior work

- From the entry point the user touches (command, RPC method, UI action) to where the behavior is decided, record each hop as `file:line` with one line on what it does there.
- Check for prior work, all of:
  ```bash
  git log --oneline -S '<key symbol or error text>' -- <paths> | head -20
  gh pr list --state all --search '<ticket id>' --limit 10
  gh pr list --state open --search '<key term>' --limit 10
  ```
  plus duplicate or related tickets in the tracker. Already fixed or in review: stop and report it.

## 4. Root cause (bugs) or entry point (features)

**Bug.** State the expected invariant in one sentence. Trace from the user's action to the wrong result and name the **first unintended effect** as `file:function`: that is the root cause, not the error the user sees. Reproduce it if you can without editing files (an existing test, a CLI command, an SDK script run from a temp directory) and keep the command and the output line. Otherwise the step-6 test is the reproduction.

**Feature.** Trace the existing flow the feature extends and name where the new behavior enters it. Entering an existing flow beats new plumbing; when new plumbing is needed, have the reason ready.

If you cannot name the file and symbol, you are not done: keep reading, or make it a question.

## 5. Ask, one question at a time, and wait

For every choice the code cannot settle (scope, edge-case behavior, which layer, naming, compatibility, acceptance criteria):

- Ask one question per message in plain chat, most consequential first: earlier answers often remove later questions. Use AskUser only when the user is not in the conversation (for example a workstream agent whose human answers cards).
- Each question states: the decision; why it matters, in one sentence with the `file:line` it hinges on; your recommendation; the alternatives and what each costs.
- Never ask what the code can answer. Read the code instead.
- Wait for each answer. Record it in the Decisions table with who decided.

If there are no choices to make, write "No open choices" in Decisions.

## 6. Write the plan

Copy `references/plan-template.md` and fill every section; delete only rows marked optional.

- **Changes:** one entry per file, in the order they will be made, each with a rough line count. Then **Not changing**: files a reader would expect to change, and why they don't.
- **Testing:** one row per layer that applies: unit, integration or e2e, manual. Pick the layer and command from the notes' **Testing** and **Commands** sections. Each row gives the test file and name (new or existing), what it proves, why it fails today (for a bug, the assertion that fails on the base branch), and the exact command.
- **Size:** files and estimated lines. If that is bigger than the ticket suggests, say so in the Summary.

## 7. Gate (every box must hold)

```
[ ] Decisions: every row answered by the user, or "No open choices"
[ ] No "Open questions", "TBD", "TODO" or hedge words anywhere
[ ] Every Changes entry has What and Why; Not changing is filled in
[ ] Every Conventions row has a source path, heading or file:line
[ ] Every Testing row has Proves, Fails today because, and Command
[ ] The Summary reads cleanly without the code open
```

Fix and re-check until every box holds.

## 8. Deliver and stop

- Save to `plans/<ticket-id>.md` in the workstream's shared folder when there is one, otherwise `~/plans/<ticket-id>.md`, with status `Draft — awaiting approval`.
- Send the user exactly:

  ```
  Plan for <ID>: <path>
  Cause: <one line>    Fix: <one line>    Size: <files, ~lines>
  Tests: <unit / e2e / manual in one line>
  Reply "go" to approve, or tell me what to change.
  Repo notes to add: <facts, or "none">
  ```

- In a workstream, also point the human at the file and tell the orchestrator.
- Stop. On "go", set the status to `Approved <date>` and hand off to `implement-plan`. On edits, revise, rerun step 7, and ask again.
