# Design Principles

Load this file for the **code** lens. These are heuristics. Repo conventions win. Apply as strong maintainability pressure, not blind rules. If the architecture or framework requires an exception, say why.

## Structural regression blockers

Treat as presumptive blockers unless the author justifies them:

- **Spaghetti Growth:** new ad-hoc conditionals inserted into unrelated existing flows.
- **Boundary Leakage:** feature-specific logic added to shared/canonical modules.
- **Abstraction Churn:** wrappers or pass-through helpers that add indirection without clarity.
- **Canonical Duplication:** a new helper duplicates an existing utility.
- **Wrong-Layer Ownership:** logic lives outside the module that already owns the concept.
- **Unjustified File Sprawl:** the diff grows an already large file without decomposition.

## Strategic design red flags

- **Shallow Module:** interface cost is high relative to what the module does.
- **Information Leakage:** a design decision (format, algorithm, protocol) shows up in several modules instead of one.
- **Temporal Decomposition:** structure follows execution order rather than information hiding.
- **Pass-Through Method:** a method only delegates with the same or nearly identical signature.
- **Special-General Mixture:** a general mechanism contains code for one special case.
- **Nonobvious Code:** meaning cannot be understood on a quick read.

## Modular depth

- Are modules deep (simple interface, powerful implementation) or shallow?
- Does each layer provide a **different abstraction** than its neighbors?
- Is complexity pulled down into modules, or pushed out onto callers?

## SOLID

- **SRP:** a class or method has more than one reason to change (e.g. parse and render).
- **OCP:** chains of `if/else` or `instanceof` that must change when a type is added. Prefer polymorphism.
- **LSP:** casts to subtypes, or subtype methods that throw "unsupported" / "not implemented".
- **DIP:** depend on abstractions, not concretions (inject a `Repository`, do not hardcode a connection).

## Five Lines of Code

Flag as maintainability smells, then judge:

- Method exceeds five lines (excluding braces). Recommend EXTRACT METHOD.
- `if` with `else`: prefer polymorphism / late binding, except for uncontrolled external data.
- `switch` with `default`: prefer exhaustive matching or interface dispatch.
- Class inheritance (non-interface): prefer composition.
- Conditions with side effects: separate queries from commands.
- Interface with only one implementation: premature abstraction.
- Getters/setters on non-boolean fields: prefer push-based flow.
- Common affixes across methods or variables: they belong in one class.
- Mixed abstraction levels in one function (call AND pass): EITHER CALL OR PASS.

Length is not complexity. Do not flag exhaustive switches, config objects, test tables, or generated code for line count alone.

## Correctness

- The code and its tests match the intended behavior, including exception paths.
- Edge cases: null, empty collections, boundaries, off-by-one, concurrent access.
- Unclear logic is a refactor signal.
- Prefer APIs that define errors out of existence. Mask exceptions low, or aggregate them at one top-level handler.

## Performance and resources

- Expensive calls inside loops (DB, network, allocation).
- Unclosed streams, connections, files. Prefer RAII / `with` / `using` / `defer` / `finally`.
- Race conditions, non-thread-safe structures in concurrent code, missing synchronization.
- Reflection, unjustified long timeouts, parallelism on tiny datasets.
- Independent work run strictly in sequence when parallel would simplify orchestration.
- Related updates that can leave state half-applied.

## Data structures

- Wrong container for the access pattern (list used as a map, repeated sort instead of a sorted structure).
- Globally exposed maps or collections. Hide them behind a type that owns the invariant.

## Security

- Injection: concatenated SQL, XSS, command injection from unvalidated input.
- Secrets in source or committed config. Secrets in logs.
- New endpoints missing authentication or authorization.
- Path traversal on user-controlled file paths.
- CSRF on state-changing endpoints that need it.
- Non-cryptographic PRNGs for tokens, session IDs, or password resets. Use a CSPRNG.
- Error payloads that leak internals to clients.

## Type and contract clarity

- Java/Kotlin: unchecked casts, `Object` contracts, unclear nullability, `Optional` as a domain field.
- TypeScript/JS: `any` / cast-heavy flows when a model can be named.
- Python: missing or lying annotations on public APIs.
- Boundaries make invariants explicit. Silent fallbacks are not a contract.

## Hygiene and documentation

- Delete unused methods, parameters, imports, and unreachable branches.
- Delete commented-out code.
- Simplify redundant booleans and needless null checks.
- Comments that restate the code are deodorant. Prefer a better name or an extracted method.
- Keep comments that capture non-local invariants or rationale the code cannot say.
- Public APIs document *what* (contract, preconditions, postconditions), not *how*.
- Surprising design choices need a *why* comment.
- A public module must be usable from its docs without reading the source.
