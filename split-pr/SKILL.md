---
name: split-pr
description: Split one large diff into a linear stack of draft pull requests.
disable-model-invocation: true
---

# Split PR

Turn one existing change into a **linear stack**. Each **slice** is one branch, one commit, and one draft pull request. The branch above contains every commit below it.

A request to rebase an existing stack belongs to `/rebase-pr-stack`. Name that command and stop.

A help-only message (`/split-pr` with only "help" or "what can you do?") shows [help](#help) and stops before any git command.

### Help

```text
/split-pr — split one large diff into stacked draft pull requests

  /split-pr
  /split-pr since 6a2d416
  /split-pr break up commit abc123

Default split base: main. Default split tip: HEAD (includes uncommitted work).
Name a commit, branch, or tag to override the base.
```

## Rules

- **Plan first.** Branches, commits, pushes, and pull requests start only after the user approves the plan.
- **Keep the work recoverable.** Save a backup ref before the first new branch. `reset --hard`, `clean -fdx`, branch deletion, and force-push need explicit approval.
- **Stage named paths only.** `git add .` and `git add -A` stage the whole tree. They are not a named path.
- **One linear stack.** Each branch tip is an ancestor of the next branch. Pull request 1 targets the split base. Each later pull request targets the branch under it.
- **Merge bottom-up.** Reviewers merge pull request 1 first, then 2, and so on.

Read [context-planning-small-prs.md](context-planning-small-prs.md) when a slice is hard to place. The rules above still govern the run.

## 1. Resolve refs

Set **split base** and **split tip** before reading the diff.

| Ref | Default | When the user names one |
|-----|---------|-------------------------|
| **Split base** | `main` (use `origin/main` when it exists and differs) | A commit, branch, or tag named as base, since, from, onto, or after |
| **Split tip** | `HEAD`, including uncommitted work | One commit, when they mean that commit alone |

1. **Range split** is the usual case. The user wants everything after a point. Diff with `git diff <split-base>...<split-tip>`. Example: "break this into stacked PRs since `6a2d416`" sets base `6a2d416` and tip `HEAD`.
2. **Single-commit split.** The user points at one commit to decompose. Use `git show <sha>` and `git diff <sha>^..<sha>`. Pull request 1 still targets the split base (`<sha>^`, or a base they named).
3. **Ambiguous SHA.** When "this commit `<sha>`" could be the base or the tip, state that reading in the plan. Wait for confirmation before any git write.
4. **Non-branch split base.** A GitHub pull request targets a branch. A bare commit or tag cannot be the target. When the split base is not an existing branch, create a branch at that commit before pull request 1 (`git branch <base-branch-name> <split-base>`, then push it). Target pull request 1 at that branch. Say this in the plan.

Confirm both refs with `git rev-parse --verify <ref>`.

**Done when** both refs resolve and the plan will name them.

## 2. Read the diff

Compare the work with the split base. Include uncommitted work unless the tip is a fixed commit.

```bash
git diff <split-base>...<split-tip>
git diff
git status
git log --oneline <split-base>..<split-tip>
```

Skip `git diff` with no args when the tip is not `HEAD`.

Name the slices you see. Check `CODEOWNERS` (or the repo equivalent) for reviewer boundaries.

**Done when** you can name each slice and the files that belong to it.

## 3. Propose the plan

This phase ends at the written plan.

State the split base and the split tip at the top.

Each slice is a logical unit. A line count is only a guide.

| Guideline | Detail |
|-----------|--------|
| Size | Aim under ~300 lines. Split by meaning. |
| CI | Each pull request compiles, passes CI, and is reviewable in about one hour. |
| Tests | Each slice carries tests for its behavior. |
| Count | Too many slices are hard to maintain. Too few are hard to review. |

| Strategy | Example stack |
|----------|----------------|
| By layer | migration, then service, then API, then UI |
| By behavior | create, then update, then delete |
| Refactor first | pure refactor (zero behavior change), then the feature |
| Interface first | contract and mocked tests, then the implementation |
| Mechanical isolation | dependency bump or formatting, then logic |

Keep each slice meaningful. A lone unused type has no review context. Keep a refactor out of the feature slice. Keep the dependency order: each slice builds on the branch under it.

For each slice provide:

- **Branch name** — see [Branch names](#branch-names)
- **Pull request title**
- **One-sentence purpose**
- **Files or paths**
- **Base branch** (split base for the first slice, previous branch for the rest)
- **Commit order** in the stack

Show the stack as a text tree or a Mermaid diagram. Ask the user to approve it, merge thin slices, split large slices, and correct the dependency order.

**Done when** the user approves the plan, or returns a revised plan that you then show again.

## 4. Execute

Start this phase only after approval.

1. Save a backup. The snapshot must include untracked files. `git stash create` drops them.

```bash
if git stash push -u -m "pre-split" >/dev/null 2>&1; then
  SHA=$(git rev-parse stash@{0})
  git update-ref "refs/backup/pre-split-$(date +%s)" "$SHA"
  git stash pop --index
fi
```

2. Create slices from the bottom upward. The first branch starts at the split base.

   - Create the branch from its base.
   - Put this slice into the worktree. A new branch matches its base commit. Restore content that exists only between the base and the split tip before you stage it. For added or modified files: `git checkout <split-tip> -- <files-for-slice>`. For files this slice deletes: `git rm <files>`.
   - Stage only this slice's paths.
   - Commit with a message from [Commit messages](#commit-messages).
   - Push the branch.
   - Write the pull request body from [PR descriptions](#pr-descriptions).
   - Open a **draft** pull request from [Opening pull requests](#opening-pull-requests).

3. Report the titles, the URLs, the split base, and the split tip. Report anything left on the starting branch or in the worktree. Keep backup refs until the user asks to delete them.

**Done when** every approved slice has a draft pull request URL and the report lists leftover work.

### Commit messages

Read the staged slice before you commit:

```bash
git diff --cached
```

When a `commit-message` skill is assigned, or you find `commit-message/SKILL.md` in the agent skill directories, read it and follow its format for this staged diff.

Otherwise use a conventional commit subject in the imperative. Add a short body when the subject is not enough.

The message describes this slice only.

### PR descriptions

Read the slice diff:

```bash
git diff <base-branch>...<branch>
```

When a `pr-explainer` skill is assigned, or you find `pr-explainer/SKILL.md` in the agent skill directories, read it and follow its template for this diff.

Otherwise write a fallback body: one-sentence overview, a bullet list of the changes, and a short test plan.

Add stack context when it helps. Example: "PR 2 of N. Merge bottom-up." Also say so when the split base is not `main`.

### Opening pull requests

Open every pull request as a draft. Reviewers stay quiet until the stack is ready.

```bash
gh pr create --draft \
  --base <base-branch> \
  --head <branch> \
  --title "<title>" \
  --body "$(cat <<'EOF'
<description>
EOF
)"
```

### Branch names

```text
f/ or e/ or b/ + <prefix>-<index>-<slug>
```

Indices (`0`, `1a`, `1b`, `2`, …) keep order. The top branch contains every commit below it.

```text
main
 └── f/#17196-0-ctp10-db-migration              PR 1  (base: main)
      └── f/#17196-1a-ctp10-refactor-validator  PR 2  (base: 0)
           └── f/#17196-1b-ctp10-refactor-modifier   PR 3  (base: 1a)
                └── ...
                     └── f/#17196-z-ctp10-update-docs   PR N (base: previous)
```

When the split base is not `main`, pull request 1 targets that ref only if it is an existing branch. A commit or a tag needs a branch first. See [Resolve refs](#1-resolve-refs). Name that base in the pull request body.

### What reviewers see

| Branch | Pull request targets | Diff shows |
|--------|----------------------|------------|
| `f/...-0-...` | split base | Slice 0 only |
| `f/...-1a-...` | branch `0` | Slice 1a only |
| `f/...-z-...` | previous branch | Final slice only |

Each diff is the branch against its base.

### Revise the plan

**Large slice.** Split it into two stacked branches. Each branch delivers one reviewable behavior. Keep tests with the behavior they cover.

**Mixed refactor.** Put moves, renames, and other zero-behavior-change edits on the first branch. Feature logic starts on branch 2.

**Bad split.** Recover from `refs/backup/pre-split-*`. Use `git branch -v` and `git log --oneline`. Keep the existing work.

## Checklist

- [ ] Split base and split tip resolve, and the plan names them
- [ ] Backup ref is saved
- [ ] User approved the plan
- [ ] Branches were created bottom-up
- [ ] Each pull request targets the branch under it
- [ ] Each commit message follows `commit-message` when that skill exists
- [ ] Each body follows `pr-explainer` when that skill exists
- [ ] Each pull request is a draft
- [ ] Each slice compiles, passes CI, and is reviewable in about one hour
