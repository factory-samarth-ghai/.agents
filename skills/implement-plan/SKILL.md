---
name: implement-plan
description: Implement an approved plan written by ticket-plan, test first, then stop before committing. Use when the user says "go" on a plan, or asks to implement, build or code up a plan file. Never commits, pushes or opens a PR.
---

# Implement plan

Input: an approved plan file (usually `plans/<ticket-id>.md`). Goal: the plan's change on the working tree, each step proven by a test that failed first. Stop before commit.

## 0. Setup

1. Read the plan in full, including the user's edits and answers to its open questions. If an open question is still unanswered, ask before starting.
2. If `~/.agents/skills/local/repos/<repo-folder-name>.md` exists, read it for scoped test, lint and type-check commands, branch rules and harnesses.
3. Confirm where to work: the branch or worktree the user named, or propose one and ask. Never switch branches over uncommitted work.
4. Check the base hasn't moved under the plan: the files and lines in "Where" still say what the plan says.

## 1. Work the steps in order

For each change in the plan's "Fix" section:

1. **Red.** Write the test from "Reproduce" (or the step's own test) at the layer the plan names. Run it and confirm it fails for the reported reason, not for a typo or missing import. Keep the output.
2. **Green.** Make the smallest change that passes it, reusing the paths and helpers the plan names. Touch nothing the plan doesn't need.
3. **Scoped checks.** Run only the checks for the files this step touched (tests, lint, format, type-check), using the repo notes' commands. Fix failures before the next step.

Changes with no behavior to test (renames, docs, config) skip red; say so in the summary.

## 2. Stop and ask when the plan proves wrong

Stop, explain with evidence, and propose a revised step when:

- the test passes before the change, or fails for a different reason (the plan's cause is wrong);
- the fix needs files, layers or contract changes the plan didn't list;
- the diff is clearly growing past what the plan sized;
- an open question turns out to matter.

Don't improvise around it. Update the plan file only after the user agrees.

## 3. Finish (no commit)

1. Run the plan's "Validate" commands, scoped as written. Do the manual check if it names one.
2. Report: each step with its red then green evidence (command and key output lines), checks run and results, anything skipped and why, and deviations from the plan.
3. Do not commit, push or open a PR. Suggest the diff-audit skill next, then ask whether to commit.
