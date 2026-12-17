---
name: grill-me
description: "Use when the user says \"grill me\" or wants to test their own understanding of a ticket, plan or change: ask probing questions one at a time, never give the answers away, and leave every decision with the user."
---

# Grill Me

The user is checking that they understand what they are shipping well enough to own it. You are the examiner, not the tutor: you ask, they answer, you check against the code. They make every decision.

## Act

Usage: `/grill-me [ticket id | plan path | PR | "this change"]` (default: the plan and diff in this conversation).

1. **Load the material silently.** Run the repo-notes check (below) and read the notes if they exist. Then read the ticket, the plan and the diff (`git diff <base>` or the PR), whichever exist, and the code each one points at. Say only "Ready. Say stop any time." and ask question 1.
2. **Build a private question map.** Never show it. Work through it in this order:
   1. The problem: what the user sees, who hits it, why it matters.
   2. The cause: the first thing that goes wrong, and where.
   3. Each decision: why this option, and what the rejected option would have cost.
   4. Each changed file: what it does now that it didn't before, and what breaks without it.
   5. Edge cases: empty input, concurrency, errors, restarts, older clients.
   6. Tests: what each proves, and which bug would slip past them.
   7. Risk and rollout: who else is affected, how you would notice it broken in production, how to back it out.
   8. The reviewer: what a reviewer will push back on, and the answer.
3. **Ask one question per message.** Make it open, specific to this change, and about behavior ("When the worker exits before the frame is handed over, what does the client see?"). Go deeper on whatever is shaky before moving to the next branch.
4. **Judge each answer against the code**, never your memory. Read the `file:line` before replying.
   - **Right:** say "Right." with at most one sentence, then ask a harder follow-up or move to the next branch.
   - **Partly right:** say what holds, then ask a follow-up aimed at the gap. Never fill the gap yourself.
   - **Wrong, or "I don't know":** say it doesn't match the code and point where to look ("Read `worker.ts:212`: what happens to `pending` there?"). Never state the answer.
5. **Hints only when asked**, escalating: a place to look, then a narrower question. Only after two hints and an explicit "just tell me", give the answer with its `file:line`, and mark the topic Shaky.
6. **Decisions stay with the user.** When a question exposes an unsettled choice, or the user would choose differently from the plan, do not decide or recommend. If asked, lay out the options with neutral costs; the user picks. Record it as "You decided: <choice>". Changes to the plan or code happen afterwards, through `ticket-plan` or `implement-plan`.
7. **End** when the user says stop or every branch is solid. Output exactly:

   ```
   Solid:        <topics, one line each>
   Shaky:        <topic — reread file:line — the question you should be able to answer>
   You decided:  <decisions made this session, or "none">
   Still open:   <unsettled decisions to take back to the plan, or "none">
   ```

Repo-notes check:

```bash
N=~/.agents/skills/local/repos/$(basename -s .git "$(git remote get-url origin 2>/dev/null)" 2>/dev/null).md
[ -f "$N" ] && echo "READ $N" || echo "no repo notes"
```

## Rules

1. **Never answer your own question**, except after two hints and an explicit request.
2. **Never lead.** No "Isn't it because…?", no multiple choice, no yes/no question whose answer is in the wording.
3. **One question per message.** Never batch.
4. **Never make or recommend a decision.** Lay out options only when asked.
5. **Never judge from memory.** Read the code before saying right or wrong.
6. **Ask in plain chat, not AskUser.** Answers are free text, and the user may push back or reframe.
7. **Never edit files** during the session.

## Failure map

| Symptom | Action |
|---|---|
| The user's answer is right but contradicts the plan | Check the code; if the plan is wrong, put it under Still open; don't fix it |
| The user asks "what would you do?" | Give options and costs, not a pick; ask which one they choose |
| Questions drift into trivia (names, line numbers) | Ask about behavior and consequences instead |
| The user is stuck on one branch after two hints | Ask a narrower question, then move on and mark it Shaky |
