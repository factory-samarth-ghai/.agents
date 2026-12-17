# <TICKET-ID>: <what is wrong or what is asked, in plain words>

Ticket: <url> · Repo: <name> @ <short sha> · Status: Draft — awaiting approval

## Summary

<Three to five sentences a teammate can read cold: what the user sees today, what should happen instead, what we will change, and how we will know it worked.>

## What happens today

1. `<file:line>`: <what this step does>
2. `<file:line>`: <...>

**Root cause** (bugs): <the first unintended effect, at `file:function`, and how it leads to what the user sees>
**Reproduced:** <command and the key output line, or "by Testing row 1">

## Decisions

| # | Question | Answer | Decided by |
|---|---|---|---|
| 1 | <the choice> | <the answer> | <user> |

## Conventions we follow

| Convention | Source | How this plan follows it |
|---|---|---|
| <rule> | `<doc path › heading>` or `<file:line>` | <what we do because of it> |

## Changes

### 1. `<path>` (modify | add | delete), ~<N> lines

- **What:** <the change, concretely: function, branch, type, field>
- **Why:** <tied to the root cause or a decision>

### Not changing

- `<path>`: <why a reader might expect a change here, and why there isn't one>

## Testing

| # | Layer | Test | Proves | Fails today because | Command |
|---|---|---|---|---|---|
| 1 | Unit | `<file> › <test name>` (new) | <behavior> | <failing assertion on the base branch> | `<command>` |
| 2 | E2E | `<file> › <test name>` | <behavior> | <...> | `<command>` |
| 3 | Manual | <exact steps> | <what you see> | <what you see today> | — |

## Risks and compatibility

- <callers, other clients, version skew, migrations, flags; "None" only after checking each>

## Out of scope

- <related work this plan deliberately leaves out, and where it belongs>
