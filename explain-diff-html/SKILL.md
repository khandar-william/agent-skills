---
name: explain-diff-html
description: >
  Turns a git diff, branch, or pull request into a self-contained HTML teaching
  page with evidence-grounded, diagram-led explanations and implementation
  snippets. Use when the user asks for a rich explanation of a code change,
  diff, branch, or PR, or mentions explain-diff or explain-diff-html.
---

# Explain Diff HTML

Produce one self-contained HTML teaching page for one locked code change.
Load `./REFERENCE.md` only after source, themes, evidence, and output are locked.
Use clear, engaging, technically precise prose with smooth transitions. Lead
with diagrams that explain the implementation, then show a short, real code
snippet for the exact section the diagram just explained. Never commit, push,
or mutate a PR. Do not paste the HTML into the chat.

Use dark mode for the page.

## Non-negotiable output rules

- All diagrams are inline SVG. Do not use CSS boxes, CSS layout, ASCII art,
  Mermaid, external images, network assets, or diagram libraries that emit
  non-inline output.
- Choose the diagram form that matches the evidence: flowchart for control
  flow, sequence for time-ordered calls, state for lifecycle transitions,
  block/data-flow for modules and values, mindmap for bounded concepts, and
  Gantt only for source-supported durations or parallel work. Use other SVG
  forms when they explain the change better; do not force every theme into one
  form.
- For every non-trivial theme, put the explanatory SVG before a concise snippet
  of the actual changed implementation. The snippet must be source-derived,
  escaped, and annotated with its path and hunk evidence. Do not substitute
  pseudocode for the implementation snippet.
- Treat diagrams as evidence-bearing content: every factual node, edge,
  condition, value shape, and before/after annotation needs `data-source` or
  `data-hunk`.
- Perform visual QA. When browser/screenshot and AI vision capabilities exist,
  render the page and inspect each diagram at normal and narrow widths for
  legible text, clipping, overlap, missing arrowheads, contrast, and correct
  direction; revise and recheck. If vision is unavailable, perform the static
  checks and report `verification: static-only`.

## Flags

| Flag | Default | Effect |
|---|---|---|
| `--target <branch>` | `main` | Explain `<branch>...HEAD` |
| `--pr <n\|url>` | off | Explain one PR diff and metadata |
| `--staged` | off | Explain the index |
| `--unstaged` | off | Explain worktree changes |
| `--output <path>` | `/tmp/YYYY-MM-DD-explain-<slug>.html` | Set HTML path |

The four source choices are mutually exclusive; conflicting or valueless flags
are `BLOCKED`; bare `--pr` is the only value-less exception and may resolve the
current branch PR. With no source flag, use the equivalent of `--target main`.
Natural-language requests map to the same sources (e.g. "explain this PR" →
`--pr`, "explain unstaged" → `--unstaged`). Block when a PR diff cannot be
fetched. Missing optional PR metadata permits a diff-only page with no motive
claims.

## Workflow

### 1. Lock source and output

Capture source identity, head SHA, exact diff, sorted paths, and SHA-256 diff
hash. Empty diff is `NO_CHANGES`. Derive slug from sanitized branch name, PR
number, or `change-<head8>`, capped at 40 characters.

Resolve output to an absolute path outside the repo. An explicit in-repo path is
`BLOCKED`, never relocated. Create a missing parent. Block before overwriting a
user-supplied existing file. A default output may replace only a prior artifact
containing `<!-- generated-by: explain-diff -->`.

Record `source/hash | theme(name/paths/path-hash/gate) | evidence | output |
gate | verification | terminal`. Gates are `lock`, `research`, `build`, and
`verify`. Persist beside the output as `<output>.ledger` after every gate and
completed theme. Resume an active ledger only when output and source hash match;
otherwise `BLOCKED`. Remove it on success.

Done when source and safe output are immutable.

### 2. Group, research, and storyboard

Assign every changed path to a functional theme before reading surrounding
code. For more than 50 paths, explain themes through representative hunks and
include every sorted path without truncation. Represent a rename as
`old → new`; list generated or binary paths under those themes and make no
behavioral claim without text hunks. Use at most 12 themes, three surrounding
files per theme, and 30 surrounding files total. Read direct definitions,
callers, contracts, tests, and config only when a planned claim needs them.

In the evidence pass, audit four change surfaces separately: database schema,
REST API interface, SDK surface, and breaking changes. For each surface, list
every change and what it is for, using only evidence-backed purpose claims. A
surface may overlap a functional theme. If a surface has no changes, record
`none identified` only after checking the relevant diff and surrounding
contracts.

Plan Background in two layers: (1) deep beginner context for the system, marked
skippable if familiar; (2) narrow context for modules the change touches. Plan
Intuition around one concrete toy example using only evidence-backed data
shapes. For each theme, storyboard the smallest useful SVG: identify its
diagram type, exact identifiers, inputs, outputs, changed relationship, and
evidence pointers. Immediately pair it with the smallest real implementation
snippet that demonstrates that relationship.

Done when every path has a theme and each planned claim has a hunk or read-file
pointer.

### 3. Build the teaching page

Load `./REFERENCE.md`. Write one HTML file in this order: Background, Intuition,
Code, Quiz. Include a table of contents, inline CSS and JavaScript, responsive
layout, and only HTML or inline-SVG diagrams. Make each non-trivial theme
diagram-led: explanation SVG first, actual implementation snippet second, then
brief prose about contracts, edge cases, and checks. Code sections group by
theme. For trivial or documentation-only themes, omit a diagram only with a
brief evidence-backed reason.

At the start of Code, include a clearly labeled change-surface inventory that
lists all database schema changes, REST API interface changes, SDK changes, and
breaking changes. State what each change is for beside the change, attach
evidence to every row, and explicitly record `none identified` for an audited
surface with no changes. Keep breaking changes separate even when they also
appear in another surface.

Every factual sentence about the change traces to a hunk. Every system claim
traces to a surrounding file. Remove unsupported intent, motive, or PR claims.
Every diagram node, edge, condition, data shape, and before/after label must
trace to a hunk or read-file pointer. Show changed control flow as a
before/after pair when that is clearer than one merged diagram. Use exact
identifiers, not generic boxes or invented architecture.

Done when the file exists with all four non-empty sections and five grounded
quiz questions.

### 4. Verify and report

Apply the reference checklist. Verify no external asset URL, all anchors,
generator marker, code whitespace (`white-space: pre` or `pre-wrap` on every
code block), evidence pointers, and quiz answer feedback. When a browser tool
exists, load the file and test one correct and one incorrect answer for every
question; capture diagrams at normal and narrow widths and use AI vision to
check readability and layout when those capabilities exist; otherwise parse
JavaScript and HTML and disclose
`verification: static-only`. A browser and vision run reports
`verification: browser+vision`.
Verify each non-trivial theme has an accessible, readable inline-SVG diagram
followed by a grounded implementation snippet. Verify every diagram label and
edge has evidence and every before/after diagram is explicitly identified.
Recompute the live source fingerprint before `SUCCESS`; drift is `BLOCKED` so
the page never mixes snapshots.

After interruption, compare source hash and ledger. Restart changed themes;
otherwise continue at the first incomplete gate.

Report the absolute output path, source, theme count, changed-path count,
diagram count, snippet count, quiz count, and verification level. Do not
enumerate changed files in the report. Terminal values are `SUCCESS`,
`NO_CHANGES`, and `BLOCKED`.
