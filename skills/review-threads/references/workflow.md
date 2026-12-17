# Review-threads workflow

## 0. Repo notes (always first)

```bash
N=~/.agents/skills/local/repos/$(basename -s .git "$(git remote get-url origin 2>/dev/null)" 2>/dev/null).md
[ -f "$N" ] && echo "READ $N" || echo "no repo notes"
```

If it prints `READ`, read that file in full now. Use its **Review** section (resolve rules, blocking bots) in steps 2 and 5, and its **Commands** and **PR** sections (scoped checks, commit format) in step 4.

## 1. Gather everything (read-only)

```bash
PR=<n>; REPO=$(gh repo view --json nameWithOwner --jq .nameWithOwner); O=${REPO%/*}; R=${REPO#*/}
gh pr view $PR --json url,headRefName,headRefOid,reviewDecision
```

Unresolved review threads, all pages:

```bash
gh api graphql --paginate -F o=$O -F r=$R -F n=$PR -f query='
query($o:String!,$r:String!,$n:Int!,$endCursor:String){ repository(owner:$o,name:$r){ pullRequest(number:$n){
  reviewThreads(first:100, after:$endCursor){ pageInfo{ hasNextPage endCursor }
    nodes{ id isResolved isOutdated path line
      comments(first:50){ nodes{ databaseId author{login} body url } } } } } } }' \
  --jq '.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved|not)'
```

Review bodies and conversation comments, bots included:

```bash
gh api --paginate "repos/$REPO/pulls/$PR/reviews" --jq '.[] | select(.body != "") | {state, user: .user.login, body, url: .html_url}'
gh api --paginate "repos/$REPO/issues/$PR/comments" --jq '.[] | {user: .user.login, body, url: .html_url}'
```

Skip pure status reports (deploy previews, CI and coverage summaries with no finding). Keep every comment, human or bot, that names a defect or asks for a change. Count threads, review bodies and comments; each one becomes a row or is skipped as a status report.

## 2. Decide each row

Read the cited code on the PR head (`headRefOid`), not the diff hunk.

- **Change needed from us:** the concrete edit (`file` `symbol`: what changes); or `None: <reason>` (already fixed in `<sha>`, or wrong because of `<evidence>`); or `Investigate: <what>`; or `Your call: <the exact decision>`.
- **Who asked:** `[@login](comment url)`.
- **Blocking:** `Yes` if any of: it is part of a `CHANGES_REQUESTED` review; it is a real defect; it comes from a required code owner of that path; the notes mark that bot as blocking. Otherwise `No`.
- **Effort:** `S` one spot, under about 15 minutes. `M` a few spots or a new test. `L` a design change, or several files plus tests. `—` when nothing changes.

## 3. Present and stop

Output exactly this, and nothing else:

```
| # | Change needed from us | Who asked | Blocking | Effort |
|---|---|---|---|---|
| 1 | `path/file.ts` `fn`: <change> | [@login](url) | Yes | S |
| 2 | None: <reason> | [@bot](url) | No | — |

Reply "go" for every row that needs a change, "go 1,3" for some, or tell me what to change.
```

Stop and wait.

## 4. On the go: fix, test, push

1. Check the branch: `git branch --show-current` equals `headRefName`, the working tree is clean apart from your edits, and `git pull --ff-only` succeeds.
2. Make each approved row's change, with the smallest edit.
3. Test: run the scoped checks for touched files (notes **Commands**) and the tests covering each change. Add or update a test when a row fixes a defect. Everything is green before you push.
4. Commit and push without asking again:
   ```bash
   git commit -m "fix(<scope>): address review feedback" && git push
   ```
   Use the repo's commit format from the notes when it differs. Never force-push.

## 5. Reply, then resolve

**Pending-review check first.** While the account has a pending review, replies get filed into it, where nobody else can see them:

```bash
gh api graphql -F o=$O -F r=$R -F n=$PR -f query='query($o:String!,$r:String!,$n:Int!){ repository(owner:$o,name:$r){ pullRequest(number:$n){
  reviews(states:PENDING, first:1){ nodes{ url comments{ totalCount } } } } } }' --jq '.data.repository.pullRequest.reviews.nodes'
```

If it prints a review, stop, give the user its URL, and send no replies until they deal with it.

Reply on each row's thread, using the thread's first comment `databaseId` (GitHub rejects replies to replies):

```bash
gh api "repos/$REPO/pulls/$PR/comments/<first comment databaseId>/replies" -X POST -f body="Fixed in <sha>: <what changed>."
```

Review bodies and conversation comments have no thread: answer each with one PR comment that quotes the point (`gh api "repos/$REPO/issues/$PR/comments" -X POST -f body=...`).

Reply shapes:

- `Fixed in <sha>: <what changed>.`
- `No change: <reason, with the evidence>.`
- `Holding for <owner>'s decision on <exact decision>.` (leave the thread open)

Resolve each thread whose reply settles it (fixed, or no change with evidence), unless the notes' **Review** section says otherwise. Leave `Your call` and `Investigate` threads open.

```bash
gh api graphql -f query='mutation($id:ID!){ resolveReviewThread(input:{threadId:$id}){ thread{ isResolved } } }' -f id=<thread id>
```

## 6. Verify and report

Rerun the step-1 thread query, then report:

```
Pushed <sha> to <branch>. Rows done: <#s>. Replied: <n>. Resolved: <n>.
Still open: <#s and why: Your call / Investigate / not approved>
Checks: <commands → results>    CI: <summary of gh pr checks>
```
