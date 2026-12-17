# Working in this repository

This is a personal agent-configuration repository, published **publicly** on GitHub and cloned as `~/.agents`. Droid loads `~/.agents/AGENTS.md` and `~/.agents/skills/` into every session on this machine, so a mistake here affects every session.

## Public repository: keep it generic

- Never commit internal material: work repository paths, ticket ids, team or project names, internal URLs, colleague names, organization settings, session ids or transcripts, tokens or keys.
- Internal skills go in `skills/local/<name>/`, which is git-ignored and still discovered by Droid.
- Before every commit, read the staged diff (`git diff --cached`) for internal details and secrets.

## Skills

- One concern per skill: `skills/<name>/SKILL.md`, with `name` and `description` frontmatter. The description is the trigger, so name the moments it applies to, verb first.
- Keep `SKILL.md` under about 80 lines; move depth into `references/*.md`.
- Point to skills that already exist elsewhere instead of copying them.
- Don't reuse the name of a skill a work repository already provides; project skills win and yours would be hidden there.
- Log misfires in `notes/papercuts.md`; fix with the smallest edit that changes what the agent does.
- Run the `audit-skill` skill on every new or changed skill before committing it. Apply the edits the owner approves, then put the result in the commit message body as one line per skill, copied from the audit's `Commit line:` (for example `Audit: pr-status Ship (all pass)`).

## Wiring

- Droid reads `AGENTS.md`, `skills/` and `commands/` from here directly. Droids, hooks and settings are read only from `~/.factory`, so `install.sh` links `droids/*.md`, `hooks/hooks.json` and `factory/**` into place.
- Keep `install.sh` idempotent. It must never overwrite a real file, and it must not touch anything in `~/.factory` it did not link.
- Keep `~/.factory/skills` empty.

## Commits

- Conventional Commits, scoped by skill or area: `feat(pr-status): ...`, `fix(install): ...`, `chore: ...`.
- Ask the owner before committing or pushing.
