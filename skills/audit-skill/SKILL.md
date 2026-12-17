---
name: audit-skill
description: "Use before committing a new or changed skill, or when asked whether a skill is any good: compare it with the closest existing skills and published practice, score a fixed rubric, and flag it as too general, too rigid or not helpful. Report-only; never edits the skill."
---

# Audit Skill

A skill earns its place only if an agent acts better with it than without it. This audit compares the skill with the two or three closest existing skills, scores a fixed rubric with quoted evidence, and returns Ship, Revise or Drop with concrete edits.

## Act

Usage: `/audit-skill <skill path | skill name>`.

Read `references/workflow.md` and `references/rubric.md` in full, then follow the workflow's steps in order. Output only the template in workflow step 7.

## Rules

1. **Never edit the audited skill**, or any other file. The output is a report; the owner decides which edits to make.
2. **Never score from memory.** Read every file of the target and each reference skill in this session. Every Fail cites `file:line` and a verbatim quote.
3. **Compare against at least two reference skills** read in full, chosen by job (same trigger or same output), not by name.
4. **Every row gets Pass, Fail or N/A.** No "partial", "mostly" or "could be better"; a row that is not clearly Pass is Fail with the evidence.
5. **"Not helpful" needs named deltas**: what the agent does differently with the skill than without it. Two or fewer real deltas is a Fail.
6. **The verdict follows the rule in the rubric**, not judgment: Drop if Not helpful fails; otherwise Revise on any Fail; otherwise Ship.
7. **Edits are concrete**: file, line, the text to replace or insert, and the row it fixes. At most eight, most important first. Prefer cuts to additions.

## Failure map

| Symptom | Action |
|---|---|
| Name matches no skill | List near names from the step-2 inventory and stop |
| No comparable skill anywhere | Say so in References; compare with the published practice in the rubric only, and mark row 6 N/A |
| Reference source unreachable (no network, no clone) | Use the remaining sources; list the missing one under References |
| Target is mid-edit (uncommitted changes) | Audit the working tree; note "uncommitted" in the header |
| Target is generated or copied from another source | Audit the source instead and say so |
| Every row passes but the skill still feels weak | Recheck row C with a behavior probe (workflow step 5) before shipping |
