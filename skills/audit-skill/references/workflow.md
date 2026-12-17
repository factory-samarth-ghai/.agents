# Audit-skill workflow

Fire TodoWrite with one item per step on your first tool call.

## 1. Resolve the target

```bash
T=<path or name>
[ -f "$T/SKILL.md" ] && D="$T" || D=$(dirname "$(rg --files -g SKILL.md ~/.agents/skills .factory ~/.factory 2>/dev/null | rg "/$T/SKILL.md$" | head -1)")
echo "$D"; find "$D" -type f | sort; wc -l $(find "$D" -name '*.md')
git -C "$D" status --short -- . 2>/dev/null; git -C "$D" log --oneline -3 -- . 2>/dev/null
```

Read every file under the skill directory in full, with line numbers. Record: new or changed (and the changed lines from `git diff`), lines in `SKILL.md`, total lines, description word count.

## 2. Inventory the neighbors

List the name and description of every skill this agent could see, so overlap and name collisions are visible:

```bash
for f in $(rg --files -g SKILL.md ~/.agents/skills .factory ~/.factory 2>/dev/null); do
  printf '%s\t%s\n' "$f" "$(rg -m1 '^description:' "$f" | cut -c1-160)"; done
```

Mark every skill whose description shares the target's trigger or output. A project skill with the same name hides a personal one in that repository; record any collision.

## 3. Pick and read the reference skills

Sources, in this order:

1. The reference repositories listed in `~/.agents/skills/local/audit-references.md`, when it exists (clone or update them as it says).
2. Skills in the current repository (`.factory/skills/**`, and plugin skills under `.factory/**/skills/**`).
3. Public examples: `gh api repos/anthropics/skills/contents/skills --jq '.[].name'`, then read the chosen one from `https://raw.githubusercontent.com/anthropics/skills/main/skills/<name>/SKILL.md`.

Search each source by job, not name: `rg -il '<two or three words from the target description>' <source> -g SKILL.md`. Choose the two or three skills that do the closest job (same trigger, same output, or same gate). Read each in full, plus the reference files the comparison needs. For each, write one line: what it does that the target does not, and the reverse.

## 4. Score the rubric

Score rows 1–9 exactly as `references/rubric.md` defines them. For each row: Pass, Fail or N/A, and evidence as `file:line "verbatim quote"` (for a Pass, the strongest quote; for a Fail, the offending quote or "absent: <what you searched for>").

Row 9 runs the safety scan in the rubric. Never paste a secret into the report; cite its location only.

## 5. Run the three verdict checks

Score A (Too general), B (Too rigid) and C (Not helpful) exactly as the rubric defines them. Write out the variants for B and the deltas for C in the report; they are the evidence.

Optional behavior probe, when C is borderline or the owner asks: run the skill once on one realistic input in a fresh read-only session (`droid exec "<realistic request>"` from a scratch directory or the relevant repository) and check its output against the skill's own output template and gates. Report the command and what diverged.

## 6. Decide and write the edits

Apply the verdict rule from the rubric. Then write the edits:

- Each edit: `file:line`, the exact text to replace (quoted) and its replacement, or the exact text to insert and where, then the row(s) it fixes.
- At most eight, highest impact first. Cuts before additions. An edit that only adds words must fix a Fail.
- For a changed skill, edits target the changed lines first; flag any change to the `description` that does not change the trigger.

## 7. Report and stop

Output exactly:

```
Audit: <name> (<path>, <new | changed | unchanged>, SKILL.md <n> lines, total <m>)
References: <name> (<source>) — <one-line comparison>
            <name> (<source>) — <one-line comparison>

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | Trigger | Pass/Fail/N/A | `file:line` "quote" |
| 2 | Concrete steps | | |
| 3 | Stop gates | | |
| 4 | Output format | | |
| 5 | Failure map | | |
| 6 | Overlap | | |
| 7 | Length and context | | |
| 8 | Repo-notes layer | | |
| 9 | Public-repo safety | | |
| A | Too general | | |
| B | Too rigid | | <variants walked> |
| C | Not helpful | | <deltas named> |

Verdict: Ship | Revise | Drop — <one sentence>
Edits:
1. `<file>:<line>`: replace "<quote>" with "<text>" (fixes <row>)
Commit line: Audit: <name> <Verdict> (<failed rows, or "all pass">)
```

Stop. Do not edit any file.
