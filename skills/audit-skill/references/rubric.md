# Audit-skill rubric

Every row is Pass, Fail or N/A, with a quoted `file:line`. Published practice behind each row is cited so a disagreement can be settled from the source.

Sources (checked 2026-12): Anthropic, "Skill authoring best practices" (docs.claude.com › agents-and-tools › agent-skills › best-practices); Anthropic `skill-creator` (github.com/anthropics/skills); Factory, "Skills" (docs.factory.ai › cli › configuration › skills).

## Rows

| # | Check | Pass when | Fail when |
|---|---|---|---|
| 1 | Trigger | The `description` says what the skill does, the moments or phrases that should trigger it, and its boundary (what it does not do, or "read-only"), in one or two sentences. | Vague verbs ("helps with", "handles"); no trigger moments; shares a trigger with a neighbor (step 2) without a boundary. Practice: the description is the routing surface (Factory; Anthropic). |
| 2 | Concrete steps | Each step names its action with a command, path, tool, query or template the agent can run or fill. | Two or more steps are advice without a how ("make sure", "consider", "as appropriate", "be careful"). |
| 3 | Stop gates | Every write, commit, push, post, tracker write or delete has an explicit gate (ask and wait) or an explicit, scoped authorization; read-only skills say they are read-only. | Any outward or irreversible action without a gate; a gate with no stated resume condition ("wait for go"). |
| 4 | Output format | The final output is a fixed template (fenced, with placeholders). | The output is described in prose only, or left to the agent. Practice: "ALWAYS use this exact template" (skill-creator). |
| 5 | Failure map | Symptom → action rows for the likely failures: missing or bad input, missing tool or access, the premise proving wrong, partial completion. Each row ends in an action. | Absent; or rows that end in "investigate" or "use judgment" with no action. |
| 6 | Overlap | No neighbor does the same job; or the skill names the neighbor, states the boundary, and delegates shared parts instead of copying them. No name collision with a project skill. | Silent duplication of a neighbor's job or text; a name a work repository already uses. Practice: extend one existing owner rather than add a skill that restates it. |
| 7 | Length and context | `description` ≤ about 60 words; `SKILL.md` ≤ about 80 lines (hard cap 500); every reference file is linked from `SKILL.md` with when to read it, one level deep; nothing explains what the model already knows. | Any of those broken; a paragraph that would not change what the agent does. Practice: "Does this paragraph justify its token cost?" (Anthropic). |
| 8 | Repo-notes layer | Repo-agnostic skill: no repository facts inline. Skill that needs repository facts: runs the standard repo-notes check at a named step, reads the file in full, and names the sections it uses. N/A for skills that never touch a repository. | Repository-specific paths, commands or names hard-coded in a generic skill; notes read "when relevant" instead of at a named step. |
| 9 | Public-repo safety | The scan below finds nothing outside rule text. | Any internal path, ticket id, team or person name, private host, credential, or session data in a tracked file. Practice: never copy secrets or private host names into a skill (Factory). |

Safety scan for row 9, from the skill's repository root:

```bash
git grep -n -i -E '(api[_-]?key|token|secret|password)[[:space:]]*[:=]|/Users/|/home/|https?://[^ )]*\.(internal|local|corp)\b|[A-Z]{2,5}-[0-9]{2,}' -- <skill dir>
[ -f ~/.agents/skills/local/audit-terms.txt ] && git grep -n -i -E -f ~/.agents/skills/local/audit-terms.txt -- <skill dir>
```

## Verdict checks

**A. Too general.** Count the steps in the procedure. Mark each step "advice" when it has no command, path, tool, query or template, or when it leans on hedges (`should`, `consider`, `try to`, `as needed`, `if appropriate`, `ensure`, `best practice`). Fail when a quarter or more of the steps are advice, or when any Rule is a hedge. Evidence: the advice steps, quoted.

**B. Too rigid.** Walk three reasonable variants of the skill's input or setting through its steps, chosen from: input in a different form (pasted text instead of an id, a URL instead of a number), a repository without repo notes, the user absent (a workstream or background run), a required tool or access missing, the premise wrong (already fixed, plan wrong), a larger or smaller case than the template assumes. Fail when any variant reaches a step it cannot complete and no failure-map row or "if X, then Y" branch covers it; or when the skill fixes exact wording or order for a task where many approaches are valid. Practice: match the degree of freedom to the task's fragility (Anthropic). Evidence: each variant and the step where it breaks or the branch that saves it.

**C. Not helpful.** Write "Without this skill the agent would …" and "With it the agent …" for each concrete delta: a fact or command it would not otherwise know, a gate it would otherwise skip, an output it would otherwise shape differently, a mistake it would otherwise make. Count only deltas not already delivered by always-loaded instructions (`~/.agents/AGENTS.md`, the repository's `AGENTS.md`) or another skill the target delegates to. Fail with two or fewer. Practice: write the minimum that changes behavior against a no-skill baseline (Anthropic, evaluation-driven development); every sentence must change what the agent does.

## Verdict rule

- **Drop**: C fails (the skill does not change behavior), or row 6 fails with no delta the neighbor lacks.
- **Revise**: any other row or check fails.
- **Ship**: every row and check is Pass or N/A.
