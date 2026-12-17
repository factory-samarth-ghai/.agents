---
name: implement-plan
description: "Use when the user approves a plan (\"go\") or asks to implement a plan file: build it exactly as written, red test first, test the result at every layer, get a reviewer subagent's critique, then stop before committing."
---

# Implement Plan

Build an approved `ticket-plan` plan exactly as written. The plan is ground truth: its Changes are the only edits, and its Testing table is the definition of done.

## Act

Usage: `/implement-plan <plan path>`.

Read `references/workflow.md` in full, then follow its steps in order.

## Rules

1. **Never start without an approved plan**: its status says Approved, or the user said "go" on it in this conversation.
2. **Never edit a file the plan doesn't list**, or make a change its Changes section doesn't describe.
3. **Red before green.** Every bug-fix test runs and fails for the plan's stated reason before the fix exists. A failure for another reason (import, typo, setup) does not count.
4. **Always test the result** at every layer the Testing table lists: unit, e2e, and manual, meaning you start the real thing and try it yourself. A row you could not run is reported as not run, with the reason; never as passing.
5. **Never hand off without the reviewer subagent** (step 5), and never drop a finding: each one is Fixed, Rejected with evidence, or Raised to the user.
6. **Stop and ask when the plan proves wrong** (step 3). Never improvise a different fix.
7. **Run only scoped checks** for the files you touched, with the repo notes' commands. Ask before any whole-package or whole-repo run.
8. **Never commit, push or open a PR.** End at the report.

## Failure map

| Symptom | Action |
|---|---|
| New test passes before the fix | The plan's cause is wrong: stop, show the output, send it back to `ticket-plan` |
| Test fails, but not for the plan's reason | Test setup problem: fix the test. Different bug: stop and report |
| Fix needs an unlisted file, a contract change, or a much bigger diff | Stop; propose the plan edit; wait |
| A check fails in code you didn't touch | Run it on the base branch; if it fails there too, report it as pre-existing and leave it |
| Runner, binary or dependencies missing | Run the setup command from the notes, then retry; report blocked only if setup fails, quoting its error |
| Reviewer finding contradicts the plan | Raise it to the user; never edit the plan yourself |
| Manual check impossible here (no display, account or device) | Say exactly what is missing and who or what can run it |
