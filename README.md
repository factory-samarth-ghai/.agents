# .agents

Samarth's personal agent configuration: instructions and skills for [Droid](https://docs.factory.ai), kept in git so they follow me across machines.

This repository is **public**. Nothing internal goes in tracked files: no work repository paths, ticket ids, team names, internal URLs, colleague names, organization settings or session data. Internal material goes in the git-ignored local folder described below.

## How Droid picks it up

Clone this repository **as** `~/.agents`. Droid reads these straight from that folder, with no symlinks or install step:

| Path | What Droid does with it |
| --- | --- |
| `AGENTS.md` | Loads it as personal instructions in every session |
| `skills/<name>/SKILL.md` | Lists it as a personal skill (source "user (.agents)") |
| `skills/<group>/<name>/SKILL.md` | Same; folders without a `SKILL.md` are searched recursively |
| `commands/` | Custom slash commands (skills are preferred; not used yet) |

Droid reads custom droids, hooks and settings only from `~/.factory`. Anything for those lives in `droids/`, `hooks/` and `factory/`, and `install.sh` links it into place. All three are empty for now, so `install.sh` has nothing to do yet.

Skill name rules:

- A project's own skills, and the plugins a project enables, rank above personal skills. Don't give a personal skill the same name as one a work repository already has, or it will be hidden there.
- Keep `~/.factory/skills` empty: a same-name skill there beats this folder.

## Layout

```text
~/.agents/
├── AGENTS.md            personal instructions; loads in every session, so keep it short
├── README.md            this file
├── .agents/AGENTS.md    rules for agents editing this repository
├── skills/              one folder per skill (SKILL.md, plus references/ when needed)
│   └── local/           git-ignored: internal skills, still discovered by Droid
├── notes/papercuts.md   one line each time a skill misfires
├── droids/              custom droids (empty); install.sh links each file into ~/.factory/droids
├── hooks/               hooks (empty); install.sh links hooks/hooks.json to ~/.factory/hooks.json
├── factory/             files linked into ~/.factory at the same relative path (empty)
└── install.sh           idempotent; creates only those links
```

## Internal skills: `skills/local/`

`skills/local/` is in `.gitignore`, so nothing in it is committed or pushed. Droid's skill discovery reads the filesystem rather than git, and it searches folders without a `SKILL.md` recursively, so `skills/local/<name>/SKILL.md` loads like any other personal skill.

Put a skill there when it needs internal context: work repository layouts, ticket conventions, team processes. Keep a generic version in `skills/<name>/` when one makes sense. `skills/local/` exists only on the machine where you created it, so copy it yourself (or keep it in a private repository) when you set up another machine.

## Install on a new machine

```bash
gh repo clone factory-samarth-ghai/.agents ~/.agents
~/.agents/install.sh            # add --dry-run to see what it would link
```

`install.sh` never overwrites a real file. It links into `~/.factory`; set `FACTORY_HOMES` (colon-separated) to link into other Droid config folders as well.

## Improving skills

Start each skill simple. When one misfires, add a line to `notes/papercuts.md`. When a skill collects two papercuts, or one that cost real time, make the smallest edit that would have changed what the agent did, and commit it on its own (`fix(<skill>): ...`).
