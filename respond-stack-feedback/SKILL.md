---
name: respond-stack-feedback
description: >-
  Triage stacked-PR review feedback: implement worthy items on the correct stack
  branch (one commit), reply to skippable items, rebase descendants with
  --update-refs, and do not push. Use only when the user names this skill
  (e.g. /respond-stack-feedback or "use respond-stack-feedback").
disable-model-invocation: true
---

# Respond Stack Feedback

Triage one or more GitHub pull-request reviews (or review comment thread sets)
on a **stacked PR**, then land local commits on the correct branch and rebase
the rest of the stack. **Never push** unless the user explicitly asks later.

## Required inputs

From the user message, resolve:

| Input | Required | Notes |
|-------|----------|-------|
| Review / PR feedback URL(s) | Yes | One or more. Prefer `#pullrequestreview-…` URLs; a PR URL is OK if they mean all open review feedback on that PR |
| Ordered stack branches | Yes | Bottom → top; each branch depends on the one before it |

If either is missing, ask once and stop until provided.

When multiple feedback URLs are given, triage **all** of them in one run (same
implement / reply / rebase loop), mapping each item to the correct stack branch.

Example invocation (single review):

```text
/respond-stack-feedback https://github.com/ORG/REPO/pull/305#pullrequestreview-4751510839

stack:
f/#265-1a-opensandbox-contract
f/#265-1b-opensandbox-streaming
f/#265-1c-sandbox-dependency-freeze
...
```

Example invocation (multiple reviews / PRs):

```text
/respond-stack-feedback
https://github.com/ORG/REPO/pull/305#pullrequestreview-4751510839
https://github.com/ORG/REPO/pull/306#pullrequestreview-4751601122
https://github.com/ORG/REPO/pull/307#discussion_r3809908853

stack:
f/#265-1a-opensandbox-contract
f/#265-1b-opensandbox-streaming
f/#265-1c-sandbox-dependency-freeze
...
```

## Workflow

Copy and track:

```text
Progress:
- [ ] Fetch feedback from each review URL
- [ ] Triage each item (implement vs reply)
- [ ] Implement worthy items on the correct stack branch
- [ ] Verify changes
- [ ] Single commit via commit-message skill (if any implementations)
- [ ] Rebase descendant branches with --update-refs
- [ ] Reply on GitHub for skipped / addressed items
- [ ] Report local state (no push)
```

### 1. Fetch feedback

Use `gh` to load each review and its comments. Prefer the specific review id from
each URL. Read each comment body and the minimum location needed to act; do not
dump entire JSON payloads into context.

Filter out already-resolved threads unless the user asks to revisit them.

### 2. Triage each item

For every feedback item, decide:

**Worthy → implement** when it fixes a real bug, incorrect behavior, security
issue, missing test for new behavior, or a clear maintainability problem that
belongs in this stack.

**Not worthy → reply** when it is out of scope, speculative, stylistic-only
without project convention backing, already covered, or would expand the PR
beyond the slice. Reply on the thread explaining why it will not be implemented.

Do not implement drive-by refactors unrelated to the feedback.

### 3. Choose the correct stack branch

Map each worthy change to the **lowest** branch in the stack that owns the
touched surface (the PR/slice where the code was introduced or belongs).

- Prefer one target branch for the whole batch when feedback is about one PR.
- If feedback spans multiple slices, either:
  - land separate commits per branch (still one commit per branch), then rebase
    above each, or
  - ask which policy to use when ownership is ambiguous.

Never commit stack-owned changes on an unrelated branch tip “for convenience.”

### 4. Implement and verify

On the chosen branch:

1. Implement the worthy feedback.
2. Whenever source code changes, re-read the comments and docstrings around
   each changed location. Update any stale text so it remains in sync with the
   code.
3. Run the smallest relevant verification (targeted tests/lint the repo already
   uses for that area). Fix failures caused by your changes before committing.

### 5. Commit (one commit per target branch)

If multiple worthy items land on the **same** branch, **combine them into one
commit**.

Generate the message with the `commit-message` skill:

1. Stage only the intentional files (no `git add .` / `git add -A`).
2. Find and read the `commit-message` skill (`SKILL.md`) from assigned skills or
   the standard agent skill directories.
3. Generate the message from the staged diff and commit with a HEREDOC.

If nothing was implemented, do not create an empty commit.

### 6. Rebase descendants

After committing on branch `B` in an ordered stack `… → B → C → D → …`:

1. Check out the **top** of the contiguous descendant chain that must move
   (usually the latest stack branch that contains `B`'s commits).
2. Rebase so descendants replay onto the updated `B`, updating intermediate
   refs:

```bash
git checkout <latest-descendant>
git rebase <B> --update-refs
```

If the stack is linear and `B` is not the tip, rebasing the tip onto the new `B`
with `--update-refs` is preferred over rebasing each branch individually.

On conflict: fix, `git rebase --continue`, finish before starting another rebase.

Do **not** force-push. Do **not** `git push` at all.

### 7. GitHub replies

For each feedback item:

| Outcome | Reply |
|---------|--------|
| Implemented | Brief note that it was addressed (commit subject / what changed) |
| Skipped | Clear rationale why it will not be implemented |

Keep replies concise and technical. Do not resolve threads unless the user asks
or project convention requires it.

### 8. Final report

Return a short local-only summary:

- Per feedback: implemented / skipped (+ one-line reason)
- Branch(es) committed on + commit subject(s)
- Which branches were updated via `--update-refs`
- Reminder: **nothing pushed** — user will inspect local branches first

## Hard rules

- **No push** to origin (no force-push either).
- **One commit** per target branch for all implemented items in this run.
- Use **`commit-message`** for commit text.
- Preserve stack linearity; use `--update-refs` when rebasing descendants.
- Do not amend commits you did not create in this run unless the user explicitly
  requests amend and the usual amend safety checks pass.
- Do not expand scope beyond the review feedback and necessary verification fixes.

## Relation to other skills / commands

| Tool | Role |
|------|------|
| `commit-message` | Required for commit message generation |
| `stacked-prs` | Split/rebase-onto-main only — not this triage loop |
