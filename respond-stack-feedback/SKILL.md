---
name: respond-stack-feedback
description: >-
  Triage stacked-PR review feedback in three stages with a user approval
  between each: plan every item against the PR task, commit the agreed fixes
  locally, then push each moved branch and reply.
disable-model-invocation: true
---

# Respond Stack Feedback

Triage one or more GitHub pull-request reviews (or review comment threads) on
a **stacked PR**. Run the work in three stages. Each of stages 1 and 2 ends
with a write-up and a wait: start the next stage only after the user approves
the write-up. A comment revises the current stage: update the work and the
write-up, and ask again. Leave the remote untouched until stage 3.

The **task** is what each PR exists to change, taken from its title, body, and
the commits on its branch. Judge feedback against the task.

## Inputs

The user gives one or more feedback URLs (`#pullrequestreview-…`,
`#discussion_r…`, or a PR URL meaning all its open feedback) and the stack
branches in order, bottom → top. If either is missing, ask once and stop.
Map every item from every URL to its stack branch and handle them all in the
same three stages.

```text
/respond-stack-feedback
https://github.com/ORG/REPO/pull/305#pullrequestreview-4751510839
https://github.com/ORG/REPO/pull/307#discussion_r3809908853

stack:
f/#265-1a-opensandbox-contract
f/#265-1b-opensandbox-streaming
f/#265-1c-sandbox-dependency-freeze
```

## Stage 1 — Plan

Change nothing: worktree, commits, and remote stay as you found them.

### 1. Read the task

For each PR the URLs belong to, read the title, body, commit subjects, and
enough of the diff to say what that slice owns. Write one task statement per
PR.

### 2. Fetch feedback

Use `gh`. Read each comment body and the minimum location needed to act; do
not dump whole JSON payloads into context. Skip resolved threads unless the
user asks for them. REST does not expose resolution, so use GraphQL
`pullRequest.reviewThreads { isResolved comments { databaseId } }`.

### 3. Decide each item

**Implement** when it fixes a real bug, incorrect behavior, security issue,
missing test for new behavior, or a clear maintainability problem that belongs
in this stack. Name the **lowest** branch that owns the touched surface.

**Reply** when it is out of scope, speculative, stylistic without project
convention behind it, already covered, or would grow the PR beyond its slice.
State why.

Plan one commit per target branch. When ownership is ambiguous, say so and ask
which branch to use. Leave drive-by refactors out.

Propose replies in straightforward languages. Use bullet points for easier reading.
Show code diff of the change, if applicable.

### 4. Present and wait

```text
## Task
- <branch / PR>: <what this slice is responsible for>

## Plan
- <PR, file, thread>: Implement on <branch> — <what will change>
- <PR, file, thread>: Reply — <why it will not be implemented>

Approve this plan, or comment on what to change.
```

## Stage 2 — Fix and commit locally

### 1. Check the starting state

- `git status` is clean.
- `git fetch origin`, then every stack branch equals `origin/<b>`. If one
  differs, stop and ask: someone may have pushed, or the local branch is
  behind.
- Record each stack branch's SHA. Stage 3 uses these as push leases:

```bash
for b in "${STACK_BRANCHES[@]}"; do echo "$b $(git rev-parse "$b")"; done
```

- Write the stack refs and a snapshot of every other local branch to a
  scratch directory outside the repo:

```bash
work=<scratch-dir>
for b in "${STACK_BRANCHES[@]}"; do echo "refs/heads/$b"; done > "$work/stack-refs"
non_stack_refs() {
  git for-each-ref --format='%(refname) %(objectname)' refs/heads \
    | awk 'NR==FNR { stack[$0]; next } !($1 in stack)' "$work/stack-refs" -
}
non_stack_refs > "$work/non-stack-before"
```

### 2. Fix, commit, rebase — per target branch, bottom → top

Finish all three steps for the lowest target branch `B` before you start the
next target. A commit on a higher branch made first would be rewritten by the
lower rebase.

**a. Implement and verify.** On `B`, implement the approved items. Re-read the
comments and docstrings around each changed location and fix any that are now
stale. Run the smallest relevant verification the repo already uses for that
area, and fix failures your change caused.

**b. Commit.** One commit for all of `B`'s items. Stage only the intended files
(no `git add .` / `-A`) and write the message with the `commit-message` skill.
No items → no commit.

**c. Rebase descendants.** A plain `git rebase --update-refs` moves **every**
local branch whose tip is in the rewritten range, including `backup/*`
branches, silently. Never run it here. Check out the top stack branch and
rebase with `scripts/keep-stack-refs.sh` (in this skill's directory), which
drops the `update-ref` lines for non-stack branches. `-i` only makes git run
the script; nothing prompts.

```bash
git checkout <top-stack-branch>
STACK_REFS_FILE="$work/stack-refs" \
GIT_SEQUENCE_EDITOR="<skill-dir>/scripts/keep-stack-refs.sh" \
  git rebase -i --update-refs <B>
```

"Updated the following refs" must list stack branches only. On conflict: fix,
`git rebase --continue`, and finish before any other rebase.

Then check that no other branch moved. The diff must be empty; if it is not,
stop and report the branch.

```bash
non_stack_refs | diff "$work/non-stack-before" -
```

### 3. Present and wait

```text
## Done
- <branch>: <commit subject> — <what changed>
- Verification: <what ran and the result>
- Rebase: <descendants that moved>; non-stack check empty
- Push leases (stage 3): <branch> <sha recorded in step 1>

## Draft replies
- <thread>: <exact reply text> (implemented: file and line; link added in stage 3)
- <thread>: <exact reply text for a skipped item>

Approve this, or comment on what to change. Nothing is pushed yet.
```

A comment asking for a code change: amend it into the unpushed commit this
run created on that branch, re-verify, then repeat step 2c for that branch so
its descendants sit on the amended commit. Amend nothing else unless the user
explicitly asks. Stay within the approved plan and the fixes its verification
requires.

## Stage 3 — Push and reply

### 1. Push, one branch at a time

Push only when no rebase is in progress, `git status` is clean, and every
adjacent pair still links (`git merge-base --is-ancestor <parent> <child>`).

Push the branches that moved in this run, bottom → top, **one `git push` per
branch**, and check each result before the next:

```bash
git push --force-with-lease=<b>:<recorded-sha> origin <b>
```

Always give the recorded SHA. A bare `--force-with-lease` compares against
`origin/<b>`, which a background fetch can update, so it may overwrite work you
never saw. Never use `--force`, `--all`, `--mirror`, or `--atomic`, and never
push a branch outside the stack.

If a push is rejected (stale lease, hook, protection rule) or the harness
denies it: stop. Do not retry, do not push the branches above it, and **post
no replies**. Report which branches were pushed and give the exact remaining
push commands.

### 2. Reply on GitHub

After every push succeeds, post each approved reply on its thread
(`gh api -X POST repos/<o>/<r>/pulls/<n>/comments/<comment-id>/replies -f body=…`;
a review-body item with no thread gets a PR comment). For an implemented item,
append a permalink pinned to the new commit SHA
(`https://github.com/<o>/<r>/blob/<sha>/<path>#L<n>`); branch links break on the
next stack rebase. Resolve threads only when the user asks or project
convention requires it.

### 3. Report

The stage 2 write-up with each pushed branch's old → new SHA, plus anything not
pushed or posted and why.
