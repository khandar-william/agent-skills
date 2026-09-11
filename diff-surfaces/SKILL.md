---
name: diff-surfaces
description: >-
  Catalogs every database schema, REST API, SDK, and breaking change in a
  git diff or PR, each with its purpose. Use when the user asks to list schema
  changes, REST API interface changes, SDK changes, or breaking changes from a
  diff, PR, or branch; or says "among this diff", "diff surfaces", or "for
  what" about those surfaces.
---

# Diff Surfaces

Inventory the **surfaces** in a diff: database schema, REST API, SDK, and
breaking changes. For each change, state **for what** — the product or
consumer reason, not a restatement of the patch.

This skill catalogs contracts. It does not review code quality.

## Usage

```
/diff-surfaces [PR-number-or-URL|branch|ref]
```

No target: current branch PR, else `git diff <default-base>...HEAD` plus
uncommitted changes.

## Process

Copy this checklist and complete every item:

```
Inventory Progress:
- [ ] 1. Pin the target
- [ ] 2. Collect surfaces
- [ ] 3. Infer for what
- [ ] 4. Classify breaking
- [ ] 5. Report
```

### 1. Pin the target

Done when you have a non-empty diff, a changed-file list, and the comparison
range written as `BASE → HEAD` (or PR number).

1. If the user gave a PR number or URL, run `gh pr view` and `gh pr diff`.
2. Else run `gh pr view` for the current branch.
3. Else diff against the repo default branch: `git diff <base>...HEAD`.
4. Always include unstaged and staged work: `git diff` and `git diff --staged`.
5. Stop if the diff is empty.

Read PR body, issue links, and commit subjects. They are the first source for
**for what**.

### 2. Collect surfaces

Done when every changed migration, persisted model, HTTP route, request or
response schema, OpenAPI path, and published SDK export is either listed or
explicitly ruled out.

Scan the changed-file list first. Then read the matching diffs. Then trace
shared schemas to consumers **even when those consumer files are not in the
diff**.

| Surface | Look here |
|---|---|
| DB schema | `alembic/`, `migrations/`, Flyway/Liquibase, Prisma/Drizzle schema, `CREATE`/`ALTER`/`DROP`, ORM models that map to tables/columns/indexes/constraints |
| REST API | routers/controllers, OpenAPI/Swagger, FastAPI/Flask/Express/Spring routes, request/response DTOs used by those routes, auth dependencies, status codes |
| SDK | packages named `*-sdk` / `sdk/`, public `__init__` / `__all__` / `export`, generated clients, documented client classes and their signatures |

A schema-only DTO change with zero route-file edits still counts as a REST
change for every endpoint that uses that DTO. Trace prefixes so the listed
path is the one clients call.

Internal-only modules are not SDK. Tests and docs are evidence of purpose, not
surfaces themselves, unless they are the published contract (OpenAPI spec,
migration file).

If a bucket has no hits, keep it in the report as **None**.

### 3. Infer for what

Done when every listed change has a purpose clause, or an explicit
`purpose unclear`.

Prefer, in order: linked issue or spec, PR body, commit subject, code comment,
then a short inference from call sites. Write the consumer or product reason.

- Good: `add unique (backend_run_ref) so one backend run cannot map to two GL runs`
- Bad: `added UniqueConstraint on runs.backend_run_ref`

Do not invent a business reason. If the diff does not support one, write
`purpose unclear` and name the missing source (no issue, empty PR body).

### 4. Classify breaking

Done when every breaking or potentially-breaking change is in the breaking
section, including those already listed under schema, REST, or SDK.

A change is **breaking** when an existing caller, client, query, or migration
path must update to keep working.

| Kind | Breaking examples |
|---|---|
| DB | drop/rename table or column; incompatible type change; new NOT NULL without default; drop index/constraint callers rely on; tighten uniqueness |
| REST | remove or rename endpoint; change method or path; add required request field; remove or incompatibly retype a response field; add auth; change status codes callers branch on |
| SDK | remove or rename export; change required args; incompatibly change return type; narrower types |

Additive optional fields, new endpoints, new tables, and new optional SDK
exports are not breaking. List them in their surface section only.

Renames are breaking (remove + add). Flag ambiguous behavior changes as
`potentially breaking` with the caller assumption at risk.

A breaking item may appear twice: once under its surface, once under breaking.
The breaking line says **why it breaks**, not a copy of **for what**.

### 5. Report

Done when the user-facing report uses the four headings below, every collected
change is present, empty buckets say **None**, and the summary counts match
the lists.

Use these headings **verbatim**:

```markdown
# Diff surfaces

Comparing: {BASE → HEAD or PR #}

## DB schema changes
- {what changed} — {for what}

## REST API interface changes
- {METHOD /path} {what changed} — {for what}

## SDK changes
- {symbol or module} {what changed} — {for what}

## Breaking changes
- {surface}: {what changed} — {why it breaks existing callers}
```

Rules:

- One bullet per distinct contract change. Collapse a multi-file rename of
  one column into one bullet.
- REST bullets start with `METHOD /full/path`.
- SDK bullets name the public symbol the consumer imports.
- Breaking bullets prefix the surface: `DB:`, `REST:`, or `SDK:`.
- End with a one-line count line:

```
Schema: N · REST: N · SDK: N · Breaking: N
```

## Example

```markdown
# Diff surfaces

Comparing: main → HEAD (PR 412)

## DB schema changes
- `runs.backend_run_ref` unique constraint — prevent one backend run mapping to two GL runs

## REST API interface changes
- `GET /v1/runs/{run_id}` response adds optional `backend_run_ref` — expose the backend id to clients that poll run status
- `POST /v1/runs` required body field `kind` — callers must name the run kind at create time

## SDK changes
- `RunnerClient.start_run()` adds required `kind` — match the new create-run contract

## Breaking changes
- REST: `POST /v1/runs` requires `kind` — existing clients that omit it get HTTP 400
- SDK: `start_run()` requires `kind` — existing positional/keyword callers fail at type-check or runtime

Schema: 1 · REST: 2 · SDK: 1 · Breaking: 2
```
