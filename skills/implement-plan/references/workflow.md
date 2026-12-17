# Implement-plan workflow

Fire TodoWrite on your first tool call. After step 1, rebuild it: one item per Changes entry, one per Testing row, then "Reviewer subagent", then the final item "Re-read the plan; confirm every Changes entry and Testing row is done".

## 0. Repo notes (always first)

```bash
N=~/.agents/skills/local/repos/$(basename -s .git "$(git remote get-url origin 2>/dev/null)" 2>/dev/null).md
[ -f "$N" ] && echo "READ $N" || echo "no repo notes"
```

If it prints `READ`, read that file in full now. Use its **Commands** section (setup, scoped test, lint, format, typecheck) in steps 2 and 4, and its **Testing** section (harnesses, how to run the real thing) in step 4.

## 1. Load the plan

- Read the plan in full. Check that the status is Approved (or the user said "go" in this conversation), every Decision is answered, and nothing is open. If any check fails, stop and ask.
- Confirm where to work: the branch or worktree the user named; otherwise propose a branch name that follows the notes' **PR** section and ask. Never switch branches over uncommitted changes: `git status --porcelain` must be empty, or use a new worktree.
- Drift check: for every `file:line` in "What happens today" and Changes, confirm the code still matches the plan. If it moved materially, stop and report.

## 2. Build, one Changes entry at a time

For each entry, in plan order:

1. **Red.** When a Testing row covers this change, write that test first, where the plan says. Run it with the plan's command. It must fail, and the failure must match "Fails today because". Keep the command and the failing assertion line. For a feature, invert the new assertion once, see it fail, and restore it.
2. **Green.** Make the change the entry describes: the smallest edit, reusing what the plan names.
3. **Rerun** the test and keep the passing line.
4. **Scoped checks** for the files this entry touched: format, lint, typecheck and the existing tests for those files, using the notes' commands. Fix failures before the next entry.

Entries with no behavior to test (docs, renames, config) skip red; say so in the report.

## 3. Stop conditions (check after every entry)

Stop, show the evidence, propose the smallest plan edit, and wait, when:

- a test passes before its fix, or fails for a reason other than the plan's;
- the change needs a file, layer, contract or dependency the plan doesn't list;
- the diff is heading more than about half past the plan's size;
- the build shows that a Decision rested on something false.

Edit the plan only after the user agrees, and record the change in its Decisions table.

## 4. Test the result

Run every Testing row, in order:

- **Unit and integration:** the plan's command. All green.
- **E2E:** the harness the notes name. All green.
- **Manual:** build or start the real thing (CLI, daemon, app, or an SDK script against a real process, per the notes) and walk the plan's steps. Keep the command and the output or screenshot that shows the expected behavior.

Then compare `git diff --stat` with the plan: every listed file touched, no unlisted file touched.

## 5. Reviewer subagent (before asking the user to look)

Spawn a fresh subagent with the Task tool (a read-only type when one exists). Fill in and send this prompt:

```
Review an uncommitted change against its plan. Read-only: do not edit any file.
Repo: <abs path>   Plan: <abs path>   Diff: `git -C <repo> diff <base sha>`
Tests already run: <commands and results from steps 2 and 4>

Check, citing file:line for every finding:
1. Correctness: does the code do what the plan's Changes say, including edge cases (empty input, concurrency, errors, restarts)?
2. Intent: does it fix the root cause or deliver the feature in the plan's Summary, or only the symptom?
3. Tests: would each new test fail if the change were reverted? Do they assert behavior rather than implementation? Is any Testing row missing?
4. Scope and conventions: anything outside the plan, a duplicated helper, or a convention from the plan's table not followed?
Output one line per finding: [blocker|should|nit] file:line — problem — evidence — suggested fix.
End with "No findings" if there are none.
```

Handle every finding as one of:

- **Fixed:** change it within the plan, then rerun the affected checks.
- **Rejected:** one line of evidence for why it is wrong.
- **Raised:** it needs the user's call, or it would change the plan.

Run the reviewer again only if the fixes were more than trivial.

## 6. Report and stop

```
Implemented <plan path> on <branch or worktree> (uncommitted)

Diff:      <N files, +A −D>; matches plan: yes | no (<why>)
Red/green:
  1. <test>: red <failing line> → green <passing line>
Tests:
  unit    <command> → <result>
  e2e     <command> → <result | not run: reason>
  manual  <what you did> → <what you saw>
Checks:    <format, lint, typecheck commands → results>
Reviewer:  <n findings>
  | # | Finding | Severity | Handled | How |
Deviations from plan: <none | each one, with when you approved it>
Next: run diff-audit, then tell me whether to commit.
Repo notes to add: <facts, or "none">
```

Stop. Do not commit.
