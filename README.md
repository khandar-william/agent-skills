# agent-skills

A collection of [Agent Skills](https://agentskills.io/home) — portable, version-controlled instruction sets that extend AI agents with specialized workflows and domain expertise. Skills follow the open [Agent Skills format](https://agentskills.io/specification) and work across any compatible agent (Cursor, Claude Code, Copilot, Gemini CLI, OpenCode, and [many others](https://agentskills.io/clients)).

## Skills

| Skill | Description |
|-------|-------------|
| [commit-message](commit-message/) | Writes conventional commit messages from git diffs with a body that covers both why and what |
| [deep-research](deep-research/) | Produces long-form research reports using a Planner + Writer methodology with multi-source synthesis and citations |
| [diff-surfaces](diff-surfaces/) | Catalogs schema, REST API, SDK, and breaking changes in a git diff or PR, each with its purpose |
| [elegant-minimal](elegant-minimal/) | Evaluates a specified diff for correctness, simplicity, and elegance, then recommends only necessary improvements |
| [explain-diff-html](explain-diff-html/) | Turns a git diff, branch, or PR into a self-contained HTML teaching page with diagrams and implementation snippets |
| [idx-stock-analysis](idx-stock-analysis/) | Analyzes Indonesian stocks (IDX/BEI) for retail investors — fundamentals, eligibility, DCA, and IDX-adapted value investing |
| [my-code-review](my-code-review/) | Reviews a PR or diff with parallel specialist lenses; reports only high-confidence findings |
| [my-good-code](my-good-code/) | Guides implementation toward simple, deep, maintainable code using *Philosophy of Software Design* and *Five Lines of Code* |
| [pr-explainer](pr-explainer/) | Generates detailed pull request descriptions from code diffs that demonstrate engineering understanding |
| [respond-stack-feedback](respond-stack-feedback/) | Triages stacked-PR review feedback, lands commits on the correct stack branch, and rebases descendants |
| [stacked-prs](stacked-prs/) | Splits a large diff into stacked branches/draft PRs, or rebases an existing stack onto latest main |
| [write-github-issue](write-github-issue/) | Writes GitHub issue / task descriptions with Background, Goal, and Notes bullet sections |

### commit-message

Use when you need a commit message, help committing staged changes, or a diff summarized for git. Reads the diff, infers intent, and outputs a [Conventional Commits](https://www.conventionalcommits.org/) subject line plus a body that leads with *why* (motivation) and then *what* (bullets covering each meaningful change area).

### deep-research

Use for deep dives, comprehensive analysis, or long-form research reports (2,000–10,000+ words). Follows a dual-agent Planner + Writer pipeline inspired by Alibaba's WebWeaver: search and outline first, then section-by-section synthesis with inline citations. Includes reference files for extraction patterns, outline structure, source reliability, Mermaid diagram rendering, and writer prompts.

### diff-surfaces

Use when listing schema, REST API, SDK, or breaking changes from a diff, PR, or branch. Catalogs those contract surfaces and states *for what* each change exists — the product or consumer reason, not a restatement of the patch. It does not review code quality.

### elegant-minimal

Use when asking whether a change is the simplest or most elegant implementation (including security improvements, refactoring, and feature work). Evaluates a user-specified diff for correctness, simplicity, minimality, and elegance, then recommends only necessary improvements. Invoke this skill explicitly; it does not choose a default diff.

### explain-diff-html

Use for a rich explanation of a code change, diff, branch, or PR. Produces one self-contained dark-mode HTML teaching page: evidence-grounded, diagram-led (inline SVG), then short implementation snippets for the exact section each diagram explained. Does not commit, push, or mutate a PR.

### idx-stock-analysis

Use when analyzing Indonesian stocks (IDX/BEI), nabung saham / DCA, ticker eligibility, or IDX-specific factors (FOL, conglomerate dominance, BI Rate, ORI/SBN). Applies Buffett / Graham / Lynch-style frameworks tuned for the Indonesian market, with reference files for market data and company-research methodology.

### my-code-review

Use when reviewing a pull request, PR, diff, or branch, or for a focused review (`--focus=comments|tests|errors|types|code|simplify`). Runs parallel specialist lenses (code, comments, tests, silent failures, types, simplify) against *Philosophy of Software Design*, *Five Lines of Code*, and SOLID. Ignores formatting nitpicks; reports only high-confidence findings.

### my-good-code

Use when implementing features, refactoring, or when you want high design quality with minimal surgical changes. Encodes principles from John Ousterhout's *A Philosophy of Software Design* and Christian Clausen's *Five Lines of Code*: deep modules, information hiding, simplicity, and goal-driven execution. (Formerly `writing-code`.)

### pr-explainer

Use when you have a diff and need a PR description or summary. Produces a structured description covering overview, changes made, motivation, and notes for the reviewer — focused on impact, intent, and demonstrating the author's engineering understanding rather than restating the diff.

### respond-stack-feedback

Use when triaging review feedback on a stacked PR. Implements worthy items on the correct stack branch (one commit), replies to skippable items, rebases descendants with `--update-refs`, and does not push. Invoke this skill explicitly and provide the review URL(s) plus the ordered stack branches.

### stacked-prs

Use when splitting a large diff into stacked branches / draft PRs, or rebasing an existing stack onto latest main. Invoke this skill explicitly (`/stacked-prs`); natural-language split or rebase intent is enough — verbatim subcommands are optional.

### write-github-issue

Use when drafting a GitHub issue, task description, or issue body from a problem statement. Writes Background, Goal, and Notes as bullet sections. Creates or updates the issue with `gh` only when asked.

## Installation

### Manual install

Copy a skill directory into your agent skills folder:

```bash
# User-level (available across all projects)
cp -r commit-message ~/.agents/skills/

# Project-level (shared with anyone using the repository)
mkdir -p .agents/skills
cp -r commit-message .agents/skills/
```

Repeat for any other skills you want. Your agent discovers skills at startup and loads full instructions only when a task matches a skill's description.

### Skills CLI

You can also install individual skills with the [Skills CLI](https://skills.sh/):

```bash
npx skills add khandar-william/agent-skills@commit-message
npx skills add khandar-william/agent-skills@deep-research
npx skills add khandar-william/agent-skills@diff-surfaces
npx skills add khandar-william/agent-skills@elegant-minimal
npx skills add khandar-william/agent-skills@explain-diff-html
npx skills add khandar-william/agent-skills@idx-stock-analysis
npx skills add khandar-william/agent-skills@my-code-review
npx skills add khandar-william/agent-skills@my-good-code
npx skills add khandar-william/agent-skills@pr-explainer
npx skills add khandar-william/agent-skills@respond-stack-feedback
npx skills add khandar-william/agent-skills@stacked-prs
npx skills add khandar-william/agent-skills@write-github-issue
```

Add `-g -y` to install globally and skip confirmation prompts.

## Repository structure

Each skill is a directory with a `SKILL.md` file (required) and optional supporting files:

```
agent-skills/
├── commit-message/
│   └── SKILL.md
├── deep-research/
│   ├── SKILL.md
│   └── references/
│       ├── extraction-pattern.md
│       ├── mermaid-diagram-rendering.md
│       ├── outline-pattern.md
│       ├── source-reliability.md
│       └── writer-system-prompt.md
├── diff-surfaces/
│   └── SKILL.md
├── elegant-minimal/
│   └── SKILL.md
├── explain-diff-html/
│   ├── REFERENCE.md
│   └── SKILL.md
├── idx-stock-analysis/
│   ├── SKILL.md
│   └── references/
│       ├── idx-healthcare-mika-silo-2026-07.md
│       ├── idx-stock-data-2026-07.md
│       └── indonesian-company-research-methodology.md
├── my-code-review/
│   ├── lenses.md
│   ├── principles.md
│   └── SKILL.md
├── my-good-code/
│   └── SKILL.md
├── pr-explainer/
│   └── SKILL.md
├── respond-stack-feedback/
│   └── SKILL.md
├── stacked-prs/
│   ├── context-planning-small-prs.md
│   ├── leveraging-llm-for-stacked-prs.md
│   └── SKILL.md
└── write-github-issue/
    └── SKILL.md
```

Agents load skills through [progressive disclosure](https://agentskills.io/home): they read each skill's `name` and `description` at startup, pull in the full `SKILL.md` when a task matches, and load referenced files only as needed.

## Authoring

To add a new skill, create a directory with a `SKILL.md` that includes YAML frontmatter (`name` and `description` are required). Keep the main file concise; put detailed reference material in sibling files and link to them from `SKILL.md`.

See the [Agent Skills specification](https://agentskills.io/specification) and [quickstart guide](https://agentskills.io/skill-creation/quickstart) for the full authoring guide.

## License

[MIT](LICENSE)

---

Update this file with the following prompt:
```
Read this codebase and update its README.md appropriately
```
