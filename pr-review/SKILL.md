---
name: pr-review
description: Use this skill when the user asked to review a PR with a given link.
---

# PR Review

Review one GitHub pull request in two stages. Stage 1 ends with a write-up of
the proposed review comments and a wait. Start stage 2 only after the user
approves that write-up. A comment revises the proposal: update it and ask
again. Leave the remote untouched until stage 2.

## Inputs

The user gives a pull request URL. If it is missing, ask once and stop.

## Stage 1 — Review and propose

Change nothing on GitHub: post no review, reply, or resolution.

### 1. Read the task

Read the title, body, and enough of the diff to say what the PR changes.
Write one task statement. Record `owner/repo`, the PR number, and `headRefOid`.

```bash
gh pr view <N> --repo <owner>/<repo> --json title,body,headRefOid,url
```

### 2. Review

Read and follow the `interrogate` and `elegant-minimal` skills for this PR.
Its verdict is the input to the comments below. The interrogate write-up stays
in the chat. It is not the GitHub review body.

### 3. Revalidate and draft comments

Re-read the cited code for every **Act on** and **Consider** finding, plus the
one guard, caller, or test the finding depends on. Drop a finding the re-read
disproves. Pin each survivor to a path and line on the PR diff: `RIGHT` for a
new or changed line, `LEFT` for a deleted line. A survivor with no commentable
line goes in the review body.

Draft one inline comment per survivor. The comment states the defect on this
PR, why it matters, and the change to make. Keep model names, buckets, and
the review process out of the comment text. **Noted** and **Dismissed**
findings stay in the write-up and get no comment.

Propose comments in straightforward languages. Use bullet points for easier reading.
Show code diff of the proposed change, if applicable.

### 4. Threads to resolve

List open review threads whose first comment author is the authenticated user
(`gh api user --jq .login`) and whose point the current head already fixes.
Propose those for resolution. Leave a thread open when the point still stands.
Skip threads that are already resolved. REST does not expose resolution, so
use GraphQL `pullRequest.reviewThreads { id isResolved comments { author { login } } }`.

### 5. Present and wait

```text
## Task
- <PR>: <what this change is responsible for>
- Head: <headRefOid>

## Interrogate
- Act on: <count> — <titles>
- Consider: <count> — <titles>
- Noted / Dismissed: <one line each, or "none">

## Proposed comments
- <path:line> (<side>): <exact comment text>
- Review body: <exact body, or "none">

## Resolve
- <thread url or id>: <why the current head already fixes it>

Approve these comments, or comment on what to change. Nothing is posted yet.
```

A proposal with no comments and no threads to resolve is valid. Say so.

## Stage 2 — Post

Post the approved comments against the head SHA from stage 1. When
`headRefOid` has moved, stop and return to stage 1. A moved head gets a new
proposal, not line comments on the old diff.

### 1. Submit the review

When the approved set has an inline comment or a review body, submit one
review with event `COMMENT`. `commit_id` is the stage 1 head SHA. Each inline
comment has `path`, `line`, `side`, and `body`.

```bash
gh api --method POST "repos/<owner>/<repo>/pulls/<N>/reviews" --input review.json
```

When the API rejects a line, move every inline comment into the body and
submit once more. Record the review URL, or the error and the comment text.

### 2. Resolve the approved threads

After the review submission succeeds, resolve each approved thread:

```bash
gh api graphql -f query='mutation($id:ID!){ resolveReviewThread(input:{threadId:$id}) { thread { isResolved } } }' -f id="<thread node id>"
```

A failed review submission resolves nothing. A failed resolution stops the
rest. Report which threads were resolved.

### 3. Report

The stage 1 write-up with the review URL, each resolved thread, and anything
not posted or not resolved and why.
