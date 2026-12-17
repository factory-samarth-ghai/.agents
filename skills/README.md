# Skills

One folder per skill: `skills/<name>/SKILL.md`, with `name` and `description` frontmatter. A skill with a long procedure keeps it in `references/workflow.md`, and its `SKILL.md` holds the entry point, the hard rules and a failure map.

| Skill | Use it to | Writes? |
| --- | --- | --- |
| `ticket-plan` | turn a ticket into a fixed-format plan, asking every question during planning | plan file only |
| `grill-me` | have the agent quiz you on a ticket, plan or change, one question at a time | no |
| `implement-plan` | build an approved plan test-first, test it, get a reviewer subagent's critique | working tree only |
| `diff-audit` | check a branch's diff for scope, size and test quality before a PR | no |
| `pr-status` | see where a PR stands and what blocks merge | no |
| `review-threads` | triage every review comment into one table; on your go, fix, push and reply | only after your go |
| `audit-skill` | check a new or changed skill against the closest existing skills and a fixed rubric before committing it | no |

## Repo notes

Generic skills stay generic. Everything specific to one repository lives in `skills/local/repos/<repo>.md`, where `<repo>` is the origin remote's repository name (so worktrees resolve to the same file). Each skill runs this check as its first step and reads the file in full when it exists:

```bash
N=~/.agents/skills/local/repos/$(basename -s .git "$(git remote get-url origin 2>/dev/null)" 2>/dev/null).md
[ -f "$N" ] && echo "READ $N" || echo "no repo notes"
```

A notes file uses these sections, and each skill names the ones it uses:

| Section | Holds | Used by |
| --- | --- | --- |
| Tracker | where tickets live and how to read them | ticket-plan |
| Conventions | the docs and rules that govern changes | ticket-plan, diff-audit |
| Areas | owned paths and where to start reading | ticket-plan |
| Commands | setup and scoped test, lint, format, typecheck | implement-plan, review-threads |
| Testing | test layers, harnesses, how to run the real thing | ticket-plan, implement-plan, diff-audit |
| PR | branch, title, description and CI rules | implement-plan, pr-status, review-threads, diff-audit |
| Review | how review comments are answered and resolved | review-threads, pr-status |
| Learned | dated facts a skill got wrong once in this repo | all |

Skills get more specific to a repository by trial and error: when a skill misfires because of a repository fact, add the fact to that repository's notes (usually **Learned**), not to the skill. A misfire that would happen in any repository goes in `notes/papercuts.md` and is fixed in the skill.

`skills/local/` is git-ignored. Droid still discovers skills there; see the top-level README.
