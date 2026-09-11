# Explain diff reference

Load this file only after source, themes, evidence, and output are locked.

## Page contract

- Start with `<!-- generated-by: explain-diff -->`.
- One HTML5 document with embedded CSS and JavaScript. No network assets.
- One scrolling page with a table of contents and these IDs in order:
  `background`, `intuition`, `code`, `quiz`.
- Use sentence-case headings and clear, concrete prose with smooth section
  transitions. Explain terms before relying on them.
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
come from the evidence. Put an SVG diagram before prose-heavy explanation when
a relationship is easier to understand visually. Choose the diagram family that
matches the relationship:

- Flowchart: branches, loops, validation, and control flow.
- Sequence: time-ordered calls between functions, modules, or services.
- State: lifecycle states and evidence-backed transitions.
- Block/data-flow: modules, boundaries, inputs, outputs, and values.
- Mindmap: a bounded set of related concepts or responsibilities.
- Gantt: source-supported durations, ordering, or parallel work only.
- UI or other custom SVG: visible behavior or a relationship not served by the
  forms above.

All diagrams, including Intuition diagrams, must be inline SVG. Do not use CSS
boxes, CSS grid/flex layouts, ASCII art, Mermaid, external images, or network
assets. The diagram is the explanation; a nearby caption may state what to
notice without introducing unsupported behavior.

### Code

Walk themes in dependency order, not commit or file order. Each non-trivial
theme follows this order:

1. Explain the change with the smallest useful, evidence-grounded SVG.
2. Show a concise snippet from the actual changed implementation that realizes
   the diagrammed path. Put the snippet immediately after the diagram.
3. Explain before/after behavior, affected contracts, edge cases, and checks.

The snippet is not a replacement for the diagram: it lets the reader connect
the visual relationship to the exact implementation. Use real source text,
preserve whitespace, escape HTML, and attach path/hunk evidence. Account for
changed paths through the functional themes and the change-surface inventory.

### Change-surface inventory

At the beginning of `code`, add a clearly labeled inventory with four separate
subsections. List every change found in the locked diff and relevant contracts;
do not collapse multiple changes into a broad summary:

1. **Database schema changes**: tables, columns, types, defaults, indexes,
   constraints, migrations, ORM models, and other persisted-data shape changes.
2. **REST API interface changes**: endpoints, HTTP methods, paths, parameters,
   request or response fields, status codes, authentication requirements, and
   other wire-contract changes.
3. **SDK changes**: public packages, exports, classes, functions, methods,
   parameters, return types, configuration, and documented behavior exposed to
   SDK consumers.
4. **Breaking changes**: any change that can require a caller, consumer,
   persisted dataset, deployment, or integration to be updated or migrated.

For every inventory entry, state what the change is for beside it. Use an
evidence-backed purpose from the implementation, contract, tests, or explicit
documentation; when the purpose cannot be established, write `purpose not
stated in the evidence` instead of inferring intent. Attach `data-source` or
`data-hunk` to both the change and its purpose. If an audited subsection has no
changes, record `none identified` with the evidence showing what was checked.
Keep breaking changes listed separately even when they overlap another
subsection.

### Implementation diagrams

The Code section must contain at least one implementation diagram for every
non-trivial code theme. These diagrams explain the implementation itself,
rather than only the surrounding system. Select flowchart, sequence, state,
block/data-flow, mindmap, Gantt, or another suitable SVG form based on the
relationship being explained:

1. Scope the diagram to the smallest useful unit: a function, method, class,
   module, handler, lifecycle, or call chain.
2. Use the exact identifiers from the source for nodes or lanes. Include file paths or
   concise roles when they disambiguate similarly named code.
3. Draw directed edges, transitions, or timeline relationships only for actual
   calls, returned values, mutations, data flow, lifecycle changes, or
   source-supported timing. Do not imply a relationship merely because two
   components are nearby.
4. Show inputs, outputs, and one concrete example value or data shape when the
   evidence supports it. Keep examples small and never invent fields.
5. When the change alters control flow, prefer a clearly labeled Before/After
   pair. Otherwise use one diagram and call out the changed block or edge.
6. Put evidence on every factual block label, edge label, condition, data shape,
   and before/after annotation using `data-source` or `data-hunk`. A diagram
   caption may explain its teaching purpose, but cannot introduce unsupported
   behavior.
7. Keep diagrams readable: use roughly 3–12 nodes or steps per diagram, short
   labels, consistent direction, adequate spacing, and a sized `viewBox`. Split
   a larger relationship into multiple diagrams instead of shrinking it.
8. Render every implementation diagram as inline SVG; never use CSS boxes,
   ASCII art, Mermaid, or external images. Each SVG must include a `viewBox`,
   readable text, appropriate directional markers, and an accessible name
   (`role="img"` with a label, or an equivalent `<title>`/`<desc>` pair).
   Prefer actual SVG `<text>` over text converted to paths.

### Diagram readability loop

After building the page:

1. Render it in a browser when available and capture each diagram at normal
   page width and at a narrow/mobile width.
2. Use AI vision to inspect the captures. Check that labels and code snippets
   are legible, nodes do not overlap, edges point to the intended targets,
   arrowheads are visible, nothing is clipped, contrast is sufficient, and
   before/after panels are unmistakable.
3. Fix the SVG `viewBox`, dimensions, wrapping, spacing, or split the diagram
   when any check fails. Capture and inspect again.

Do not claim visual verification without performing this loop. If browser or
vision capabilities are unavailable, run the static checklist and report
`verification: static-only`.

For trivial or documentation-only themes, a diagram may be omitted when the
theme includes a brief evidence-backed explanation of why there is no code flow
to visualize. Do not replace an implementation diagram with generic
architecture clip art.

### Quiz

Write exactly five medium-difficulty questions that require understanding the
substance of the change (not gotchas). Each has four options, one correct
answer, feedback for every option, and an evidence pointer. Use `fieldset`,
`legend`, labels, and keyboard-accessible controls. Inline JavaScript must show
the score and per-option feedback without reloading.

## Code, snippets, and diagrams

- Use `<pre><code>` and CSS `white-space: pre-wrap`. If a custom styled div
  holds code, it must include `white-space: pre` or `pre-wrap`; otherwise the
  browser collapses newlines. Before saving, scan every code block and confirm.
- Escape source text, quiz options, and feedback before inserting them.
- Treat implementation diagrams as evidence-bearing teaching content, not
  decoration. Render every diagram as inline SVG with a `viewBox`, readable
  text, appropriate directional markers, and an accessible title or
  description. Do not use CSS box/grid/flex layouts to draw diagrams.
- Place a concise, source-derived implementation snippet immediately after
  each non-trivial theme diagram. Use the changed code when possible; otherwise
  use the smallest directly relevant surrounding implementation. Attach
  `data-source` or `data-hunk` to the snippet container.
- Use callouts for key concepts, definitions, contracts, and important edge
  cases.
- No top-level tabs, markdown syntax, decorative animation, or generated filler.

## Verification checklist

1. Generator marker appears once.
2. All four sections and TOC anchors appear once and in order.
3. Every factual paragraph, bullet, table row, diagram label, question, answer,
   and feedback string has evidence.
4. Every changed path is accounted for by a functional theme.
5. The Code section has separate inventories for database schema, REST API,
   SDK, and breaking changes; every entry states what it is for, or says
   `purpose not stated in the evidence`, and every audited empty inventory says
   `none identified`.
6. Every non-trivial code theme has an inline-SVG implementation diagram
   followed by a grounded implementation snippet, or a documented
   evidence-backed reason why its diagram was omitted.
7. Every diagram node, edge, condition, example data shape, and before/after
   annotation has a `data-source` or `data-hunk` attribute; no diagram is
   implemented with CSS boxes, grid, or flex.
8. No network URL appears in `src`, CSS `url()`, or `@import`; every `href` is a
   local `#` anchor.
9. HTML source is escaped and code whitespace is preserved.
10. Five questions each have four options, one keyed answer, and four feedback
   strings.
11. HTML parses without structural errors, and every SVG diagram has an
    accessible name.
12. Every SVG has a suitable `viewBox`; labels are readable, edges are
    directional, and no diagram is clipped or overlapped at normal and narrow
    widths.
13. Browser check passes every question and AI vision passes the diagram
    readability loop when available; otherwise JavaScript parses, static
    structure passes, and the result says `verification: static-only`.
14. Default filename starts with `YYYY-MM-DD-explain-`.
