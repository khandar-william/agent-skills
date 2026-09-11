---
name: write-github-issue
description: >-
  Writes GitHub issue / task descriptions from a prompt using Background, Goal,
  and Notes bullet sections. Use when the user asks to write a GitHub issue,
  draft an issue body, write a task description, or open an issue from a
  problem statement.
---

# Write GitHub Issue

Turn a prompt or problem statement into a clear GitHub issue body (task description).

## Workflow

1. Read the user's prompt. Preserve concrete facts: paths, commands, errors, URLs, observed vs expected behavior, constraints, and links.
2. If the request is too vague to draft Background and Goal, ask one clarifying question and stop. Prefer drafting when enough signal exists.
3. Optionally suggest a short issue **title** (imperative or conventional `type(scope): summary`) above the body.
4. Write the issue body using the output format below. Every section uses bullet points only.
5. Show the draft to the user. Create or update the GitHub issue with `gh` only when the user explicitly asks.

## Output Format

Use these headings and section meanings **verbatim**:

```
# Background

...in bullet points, explaining WHY do we need to do this...

# Goal

...in bullet points, explaining the end result that must be achieved...

# Notes

...in bullet points, write anything relevant that is neither Background nor Goal...
```

### Section rules

| Section | Put here | Do not put here |
|---|---|---|
| **Background** | Motivation, pain, context, why now | Implementation steps, acceptance checks |
| **Goal** | Observable end state / outcomes that must be true when done | Rationale, side context, how-to speculation |
| **Notes** | Constraints, non-goals, related issues/PRs, risks, pointers, open questions | Core why (Background) or must-achieve outcomes (Goal) |

## Writing Rules

- Bullets only under each heading; no prose paragraphs unless a single bullet needs a short nested sub-bullet.
- Keep Background focused on **why**; keep Goal focused on **done-when**.
- Prefer concrete, testable Goal bullets over vague aspirations.
- Do not invent requirements, acceptance criteria, or technical solutions the user did not imply.
- Do not add extra top-level sections (no Problem, Summary, Acceptance Criteria, etc.) unless the user asks.
- If Notes would be empty, omit the `# Notes` section entirely.
- Keep scope minimal; if the prompt mixes unrelated work, say so and draft separate issues.

## Example

**Prompt:** Redis consumer crashes when acking a message whose stream entry was already trimmed.

**Output:**

```
# Background

- Prefetch consumer can receive a Redis stream ID that no longer exists after XTRIM / maxlen eviction.
- Acking that dangling ID raises DataError and aborts the consumer loop.
- Failed acks leave the worker unable to make progress on otherwise healthy traffic.

# Goal

- Acking a missing/dangling stream ID is treated as a no-op (or otherwise non-fatal) so the consumer keeps running.
- Legitimate ack failures still surface clearly for real Redis errors.
- Add or extend coverage for the dangling-ID ack path.

# Notes

- Related: recent Prefect Redis consumer changes; check existing error handling around XACK.
- Prefer the smallest fix at the ack boundary over broader consumer rewrites.
```
