# Skills

One folder per skill: `skills/<name>/SKILL.md`, with `name` and `description` frontmatter, plus `references/` when the skill needs depth.

| Skill | Use it to | Writes? |
| --- | --- | --- |
| `ticket-plan` | turn a ticket into a written plan, then stop | plan file only |
| `implement-plan` | implement an approved plan test-first, then stop before commit | working tree only |
| `diff-audit` | check a branch's diff for scope, size and test quality before a PR | no |
| `pr-status` | see where a PR stands and what blocks merge | no |
| `review-threads` | triage review comments, then fix, reply and resolve on approval | only after OK |

Each skill first reads `skills/local/repos/<repo-folder-name>.md` when it exists, for that repository's commands and rules.

`skills/local/` is git-ignored and holds internal skills and repo notes. Droid still discovers skills there; see the top-level README.
