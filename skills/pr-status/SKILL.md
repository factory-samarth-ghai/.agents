---
name: pr-status
description: Report where a pull request stands and what blocks merge. Use when the user asks for the status of a PR, whether it is ready to merge, why CI is red, or what reviewers still want. Read-only; no reruns, pushes or comments.
---

# PR status

Read-only snapshot of one pull request. Resolve the PR from the argument (number or URL), else the current branch (`gh pr view --json number`).

First, before any other command, run the repo-notes check:

```bash
N=~/.agents/skills/local/repos/$(basename -s .git "$(git remote get-url origin 2>/dev/null)" 2>/dev/null).md
[ -f "$N" ] && echo "READ $N" || echo "no repo notes"
```

If it prints `READ`, read that file in full now and use its **PR** and **Review** sections (merge rules, CI labels, blocking bots) when writing the verdict.

## Gather

```bash
gh pr view <pr> --json number,title,url,state,isDraft,baseRefName,headRefName,mergeable,mergeStateStatus,reviewDecision,latestReviews,reviewRequests,additions,deletions,changedFiles
gh pr checks <pr>
gh run view <run-id> --log-failed   # only for failing runs; keep the first real error
```

Unresolved review threads:

```bash
gh api graphql --paginate -F owner=<owner> -F name=<repo> -F number=<n> -f query='
query($owner:String!,$name:String!,$number:Int!,$endCursor:String){
  repository(owner:$owner,name:$name){ pullRequest(number:$number){
    reviewThreads(first:100, after:$endCursor){
      pageInfo{ hasNextPage endCursor }
      nodes{ isResolved isOutdated path line
        comments(first:1){ nodes{ author{login} body url } } } } } } }' \
  --jq '.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved|not)'
```

Also skim top-level comments for bot findings: `gh pr view <pr> --comments`.

## Report

Lead with one verdict line:

- **READY**: approved, required checks green, no unresolved threads, mergeable.
- **BLOCKED**: something only the author can fix (failing check, requested changes, conflicts, unresolved thread).
- **WAITING**: nothing to fix; waiting on review, a running check or a merge queue.

Then: checks (failing ones with the first real error and whether it looks related to this diff or flaky/base-branch), a table of unresolved threads (author, `path:line`, one-line ask, outdated?), blockers, and the next step for each. End with size (+/−, files).

## Rules

- Read `reviewDecision`, not your guess: a later push may or may not dismiss approvals depending on the repository.
- No writes: no reruns, comments, label changes or pushes. Don't poll; report once.
- To fix what you found, hand off to the review-threads skill or the repository's own PR-fixing skill.
