---
name: self-review-loop
description: Review a git diff or ref, triage the findings, dispatch fixer subagents, and repeat until no finding is worth fixing.
disable-model-invocation: true
---

First, understand the context of the given code (could be a diff, ref, or PR link).

Then, use "/interrogate" and "/elegant-minimal" skill to review the given code.

Then, revalidate each review findings.
Spawn Haiku 5.5 subagent to fix all necessary findings.

Repeat until there's no more findings.
