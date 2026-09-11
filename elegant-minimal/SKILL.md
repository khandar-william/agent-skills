---
name: elegant-minimal
description: Evaluate a user-specified code diff for correctness, simplicity, minimality, and elegance, then recommend only necessary improvements. Use when the user asks whether a change is the simplest or most elegant implementation, including security improvements, refactoring, and feature work.
disable-model-invocation: true
---

# Elegant Minimal

The user must provide the diff to read, either as a command, range, or file. Do
not choose a default diff or infer the scope. If the diff is missing, ask for
it before reviewing.

Read exactly the requested diff first. Inspect only the surrounding code and
project guidance needed to understand its behavior and intent. Apply the review
to the diff's actual purpose.

Use this standard:

```text
- is this already the simplest, most minimal, and most elegant implementation of this change?
- provide only elegant solutions (don't add unnecessary code or text; include
only what is necessary)
```

Evaluate:

1. Correctness, behavior, edge cases, and regression risk.
2. Whether the same intent can be achieved with less code, indirection, or
   duplication.
3. Whether every changed line is necessary and belongs in the diff.
4. Consistency with existing project patterns.
5. Whether tests are proportionate to the behavior changed.

Prefer deletion and simplification over new abstractions. Do not suggest
speculative extensibility, stylistic rewrites, unrelated cleanup, or extra
comments and documentation. Do not recommend a rewrite merely because another
style is personally preferred.

Report only material findings:

- State whether the diff is already minimal and elegant.
- For each necessary improvement, explain the concrete problem and give the
  smallest elegant solution.
- If no improvement is justified, say so briefly.

Do not modify files unless the user explicitly asks for implementation.
