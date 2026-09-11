---
name: my-code-review
description: >-
  Reviews a PR or diff with parallel specialist lenses (code, comments, tests,
  silent failures, types, simplify) using Philosophy of Software Design, Five
  Lines of Code, and SOLID. Use when reviewing a pull request, PR, diff, or
  branch, or when the user asks for a code review, review-pr, or a focused
  review (--focus=comments|tests|errors|types|code|simplify). Ignores formatting
  nitpicks; reports only high-confidence findings with zero false positives.
---

# Code Review

High-impact review of a PR or diff. Ignore formatting, import order, and naming style. Report only real problems. A clean review with zero findings is a valid result.

Design bar: John Ousterhout, *A Philosophy of Software Design*; Christian Clausen, *Five Lines of Code*; SOLID. Apply those rules as heuristics. Repo conventions override them.

## Usage

```
/my-code-review [PR-number-or-URL|branch|ref] [--focus=comments|tests|errors|types|code|simplify]
```

- No target: review the current branch PR, else `git diff <default-base>...HEAD` plus uncommitted changes.
- No `--focus`: run the full lens stack.
- Multiple focuses: comma-separated, e.g. `--focus=tests,errors`.
- Advisory findings (optional suggestions) only when the user asks for suggestions or sets `--focus=simplify`. High-confidence simplifications that delete a layer or concept still count as Important.

## Process

Copy this checklist and complete every item:

```
Review Progress:
- [ ] 1. Pin the target
- [ ] 2. Gather project guidance
- [ ] 3. Read lens briefs
- [ ] 4. Spawn active lenses
- [ ] 5. Aggregate
- [ ] 6. Report
```

### 1. Pin the target

Done when you have a non-empty diff, a file list, and a one-line change summary.

1. If the user gave a PR number or URL, run `gh pr view` and `gh pr diff`.
2. Else run `gh pr view` for the current branch.
3. Else diff against the repo default branch: `git diff <base>...HEAD` and `git log <base>..HEAD --oneline`.
4. Always include unstaged and staged work: `git diff` and `git diff --staged`.
5. Confirm the ref resolves (`git rev-parse` or `gh pr view`). Stop if the diff is empty.

Read surrounding code at call sites. Do not review unchanged files unless they contain a Critical security issue introduced by this change.

### 2. Gather project guidance

Done when you have listed the guidance files you will honor, or confirmed none exist.

Look for `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `CODING_STANDARDS.md`, ADRs, and lint/typeconfig. Repo rules override this skill. Do not re-flag anything a linter or formatter already enforces.

### 3. Read lens briefs

Done when each active lens prompt contains its full brief.

Read [lenses.md](lenses.md). For `code`, also read [principles.md](principles.md). Paste those briefs into the specialist prompts. Specialists have no other access to them.

| `--focus` | Lens | Brief |
|---|---|---|
| `code` | Code | [lenses.md](lenses.md) § Code, plus [principles.md](principles.md) |
| `comments` | Comments | [lenses.md](lenses.md) § Comments |
| `tests` | Tests | [lenses.md](lenses.md) § Tests |
| `errors` | Silent failures | [lenses.md](lenses.md) § Silent failures |
| `types` | Types | [lenses.md](lenses.md) § Types |
| `simplify` | Simplify | [lenses.md](lenses.md) § Simplify |

### 4. Spawn active lenses

Done when every active lens has returned, each with findings that already passed the confidence gate, or an explicit zero-finding result.

Spawn **one isolated sub-agent per active lens, in parallel**. In Cursor, use the Task tool with `subagent_type: generalPurpose`. Launch them in one message.

Each specialist prompt must include:

- The diff command, commit list, and changed-file list.
- Paths (or short excerpts) of project guidance from step 2.
- The matching lens brief from step 3.
- The confidence gate and false-positive skips from this file.
- The **Finding schema** section from this file.
- This constraint: review only. Do not edit files.

If the Task tool is unavailable, run the same briefs inline, one lens at a time, and keep their notes separate until Aggregate.

### 5. Aggregate

Done when overlapping findings are merged, severities are ranked, and Advisory noise is dropped when required.

1. Dedupe: merge findings that name the same failure mode. Keep the strongest severity and the most specific location.
2. Drop any finding that fails the confidence gate.
3. If any Structural or Critical finding remains, drop Advisory findings.
4. Rank in this order:
   1. Structural regressions / architecture drift
   2. Correctness, data integrity, and security
   3. Silent failures and bad fallbacks
   4. High-confidence simplifications that remove a concept
   5. Type/contract holes
   6. Test gaps
   7. Comment rot and documentation

### 6. Report

Done when the user-facing review uses the schema below, grouped by severity, and ends with a summary and a verdict.

## Confidence gate

Report a finding only when confidence is ≥ 80. Before writing it, answer yes to all four. If any answer is no or unsure, drop the finding or demote it.

1. Can I cite the exact file and line?
2. Can I name the trigger, state, and bad outcome?
3. Have I read callers, imports, and tests around this change?
4. Is the severity defensible? A missing comment is never Critical. A test-only `any` is never Critical.

Critical and Important findings also need:

- The snippet and line.
- The failure scenario: input, state, outcome.
- Why existing guards (types, validation, framework defaults, callers) do not catch it.

Skip these unless this codebase shows a real trigger:

- Error handling already done by the caller or framework.
- Validation already done by callers of an internal function.
- "Function too long" on exhaustive switches, config objects, test tables, or generated code.
- Possible null dereference where the preceding lines already narrow the type.
- N+1 on a tiny fixed set, or on a path that already batches.
- Fire-and-forget I/O that is intentionally detached (logging, metrics, queue push).
- Stack-change advice ("rewrite this file in TypeScript").
- Hardcoded values in tests, examples, or docs.
- Security theater (`Math.random` for jitter, `eval` in an explicit plugin loader).

Ask: would a senior engineer on this team block or request this change? If no, skip.

## Finding schema

**Severity:** `Critical` | `Important` | `Advisory`

- **Critical:** bugs, security, data loss, structural blockers.
- **Important:** missing tests, design violations, quality problems that should land before merge.
- **Advisory:** optional suggestions. Omit unless the user asked for suggestions or `--focus=simplify`.

**Lens:** `code` | `comments` | `tests` | `errors` | `types` | `simplify`

**Issue:** One-sentence problem statement.

**Source Reference:** Why it is an issue. Cite the principle (e.g. Information Leakage — *A Philosophy of Software Design*, FIVE LINES — *Five Lines of Code*, OCP — SOLID).

**Recommended Fix:** A concrete change the author can apply now.

## Report shape

1. One-paragraph summary of what the change does.
2. Findings grouped by severity. Empty groups omitted.
3. Brief note of what the change does well, when that is true.
4. Summary table and verdict.

```
## Review Summary

| Severity  | Count |
|-----------|-------|
| Critical  | 0     |
| Important | 2     |
| Advisory  | 0     |

Verdict: REQUEST CHANGES — 2 Important issues should land before merge.
```

Verdicts:

- **APPROVE** — no Critical or Important findings. Zero findings is APPROVE.
- **REQUEST CHANGES** — Important findings only, or unmet approval-bar items.
- **BLOCK** — any Critical finding.

## Approval bar

"Tests pass" or "behavior looks right" is not enough. Approve only when all of these hold:

- Touched areas keep their layering and module ownership.
- Shared modules stay free of feature-specific logic; new helpers reuse canonical ones.
- New behavior does not grow unrelated flows with ad-hoc branches.
- Correctness, security, and data integrity are resolved.
- Avoidable complexity is deleted when a high-confidence simplification exists.

If any item fails, mark REQUEST CHANGES or BLOCK and give an actionable fix.

## Discipline

- Surgical scope: changed code and code it directly affects.
- Consolidate repeats: one finding for "five empty catch blocks", not five findings.
- Specialists review. The parent reports. Nobody edits the reviewed tree.
