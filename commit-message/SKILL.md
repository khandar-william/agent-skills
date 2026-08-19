---
name: commit-message
description: >-
  Writes conventional commit messages from git diffs with a body that covers
  both why and what. Use when the user asks for a commit message, help
  committing staged changes, or summarizing a diff for git.
---

# Commit Message

Generate a conventional commit message from the code diff.

## Workflow

1. If no diff was provided, gather changes:
   - Staged: `git diff --cached`
   - Unstaged: `git diff`
   - Use staged changes when the user is about to commit; otherwise use what they specify.
2. Read the diff and infer the primary intent (feature, fix, refactor, docs, test, chore, etc.).
3. Match the repository's existing commit style when `git log` shows a clear convention; otherwise use [Conventional Commits](https://www.conventionalcommits.org/).

## Output Format

**Subject line** (required):

```
<type>(<optional scope>): <short imperative summary>
```

- **type**: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `perf`, `ci`, `build`, or `style` (only when formatting-only).
- **scope**: optional module or area (e.g., `auth`, `api`).
- **summary**: imperative mood, ≤ 72 characters, no trailing period.

**Body** (required): explain both *why* the change is needed and *what* changed. Do not omit either.

1. **Why** (lead with this): the problem, risk, constraint, design reason, or user/operational impact that motivates the change. Prefer one short paragraph. Do not invent motivation — if it is unclear from the diff or user context, ask.
2. **What** (then bullets): cover meaningful change areas from the diff — not a line-by-line replay, and not a restatement of the subject alone. A long list is fine when the commit is large; do not compress or omit areas of the diff to keep the body short.

Wrap body lines at 72 characters when practical.

Example (small commit):

```
feat(auth): add idle session timeout configuration

Tenants had no way to enforce idle logout, so abandoned sessions stayed
valid indefinitely and increased account-takeover risk.

- Add admin settings page for tenant idle timeout (5 min – 2 weeks)
- Validate input and apply default of 20,160 minutes on new tenants
- Invalidate sessions that exceed the new threshold on config change
```

## Rules

- Every message must include both why (motivation) and what (change coverage).
- Generate the message from the full provided diff; cover every meaningful change area with bullets rather than summarizing away detail.
- Long bullet lists are expected for large commits — prefer completeness over brevity.
- One logical change per commit message; if the diff mixes unrelated work, say so and suggest splitting.
- Do not invent changes or motivation not present in the diff or user context.
- Omit scope if unclear; do not guess issue IDs unless they appear in branch names or user context.
