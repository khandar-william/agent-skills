# Explain diff reference

Load this file only after source, themes, evidence, and output are locked.

## Page contract

- Start with `<!-- generated-by: explain-diff -->`.
- One HTML5 document with embedded CSS and JavaScript. No network assets.
- One scrolling page with a table of contents and these IDs in order:
  `background`, `intuition`, `code`, `quiz`.
- Use sentence-case headings and concrete prose in the clarity and flow of
  Martin Kleppmann: engaging, classic style, smooth section transitions.
- Put evidence on factual elements with
  `data-source="path:line"` or `data-hunk="path:hunk"`.
- Give factual diagram labels, quiz options, and feedback the same evidence
  attributes.

## Sections

### Background

Explain the existing system relevant to this change. Separate two layers:

1. Deep beginner context (skippable if the reader already knows the system).
2. Narrow context for the modules the change directly affects.

Do not claim motivation from commit messages or PR text unless the locked PR
metadata proves it.

### Intuition

State the core before details. Use one small example with toy data whose shapes
come from the evidence. Prefer a small number of reusable diagram families:

- A simplified UI the user would see, when the change is UI-facing.
- A system diagram of data flow or component communication that includes
  example data.

Intuition diagrams may use CSS boxes, grid, flex, or inline SVG. No ASCII
art. Block diagrams of the code in the Code section must use inline SVG.

### Code

Walk themes in dependency order, not commit or file order. Each theme includes
the before/after behavior, representative hunks, affected contracts, and
relevant checks. For a large diff, add a complete inventory table mapping every
changed path to one theme.

### Block diagrams of the code

The Code section must contain at least one block diagram of the code for every
non-trivial code theme. These diagrams explain the implementation itself,
rather than only the surrounding system:

1. Scope the diagram to the smallest useful unit: a function, method, class,
   module, handler, or call chain.
2. Use the exact identifiers from the source for blocks. Include file paths or
   concise roles when they disambiguate similarly named code.
3. Draw directed edges for actual calls, returned values, mutations, data flow,
   and relevant branch conditions. Do not imply an edge merely because two
   components are nearby.
4. Show inputs, outputs, and one concrete example value or data shape when the
   evidence supports it. Keep examples small and never invent fields.
5. When the change alters control flow, prefer a clearly labeled Before/After
   pair. Otherwise use one diagram and call out the changed block or edge.
6. Put evidence on every factual block label, edge label, condition, data shape,
   and before/after annotation using `data-source` or `data-hunk`. A diagram
   caption may explain its teaching purpose, but cannot introduce unsupported
   behavior.
7. Keep diagrams readable: use roughly 3–12 blocks per diagram, short labels,
   consistent directional flow, and a sized `viewBox`. Split a larger flow into
   multiple diagrams instead of shrinking it.
8. Render every block diagram of the code as inline SVG; never use CSS boxes,
   ASCII art, or external images for these diagrams. Each SVG must include a
   `viewBox`, readable text, directional edges, and an accessible name
   (`role="img"` with a label, or an equivalent `<title>`/`<desc>` pair).

For trivial or documentation-only themes, a diagram may be omitted when the
theme includes a brief evidence-backed explanation of why there is no code flow
to visualize. Do not replace a block diagram of the code with a generic architecture
diagram.

### Quiz

Write exactly five medium-difficulty questions that require understanding the
substance of the change (not gotchas). Each has four options, one correct
answer, feedback for every option, and an evidence pointer. Use `fieldset`,
`legend`, labels, and keyboard-accessible controls. Inline JavaScript must show
the score and per-option feedback without reloading.

## Code and diagrams

- Use `<pre><code>` and CSS `white-space: pre-wrap`. If a custom styled div
  holds code, it must include `white-space: pre` or `pre-wrap`; otherwise the
  browser collapses newlines. Before saving, scan every code block and confirm.
- Escape source text, quiz options, and feedback before inserting them.
- Treat block diagrams of the code as evidence-bearing teaching content, not
  decoration. Render them as inline SVG with a `viewBox`, readable text,
  directional edges, and an accessible title or description. Do not use CSS
  box/grid/flex layouts for code block diagrams.
- Use callouts for key concepts, definitions, contracts, and important edge
  cases.
- No top-level tabs, markdown syntax, decorative animation, or generated filler.

## Verification checklist

1. Generator marker appears once.
2. All four sections and TOC anchors appear once and in order.
3. Every factual paragraph, bullet, table row, diagram label, question, answer,
   and feedback string has evidence.
4. Every changed path appears in a theme or inventory.
5. Every non-trivial code theme has an inline-SVG block diagram of the code, or
   a documented evidence-backed reason why its diagram was omitted.
6. Every code-diagram block, edge, condition, example data shape, and
   before/after annotation has a `data-source` or `data-hunk` attribute; no
   code block diagram is implemented with CSS boxes, grid, or flex.
7. No network URL appears in `src`, CSS `url()`, or `@import`; every `href` is a
   local `#` anchor.
8. HTML source is escaped and code whitespace is preserved.
9. Five questions each have four options, one keyed answer, and four feedback
   strings.
10. HTML parses without structural errors, and every SVG block diagram has an
    accessible name.
11. Browser check passes every question when available; otherwise JavaScript
   parses and static structure passes.
12. Default filename starts with `YYYY-MM-DD-explain-`.
