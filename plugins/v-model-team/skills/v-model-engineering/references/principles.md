# Principles

Each principle has what it asks, a quick check and the smell that shows it's broken. Name the principle in findings and reviews.

## Design principles

- KISS (keep it simple): the simplest solution that meets the requirement. Complicated code is harder to debug and breaks more often. Check: can a newcomer explain it in a minute? Smell: layers that only forward calls, clever one-liners, options nobody uses.
- DRY (don't repeat yourself): every piece of knowledge or logic exists in exactly one place. Check: would one rule change need edits in two places? Caution: code that looks alike but changes for different reasons isn't duplication; merging it couples unrelated things.
- YAGNI (you aren't gonna need it): no features, options or abstractions before they are needed. Smell: unused parameters, interfaces with one implementation "for later", speculative config.
- Separation of concerns: split the system into parts that each handle one clearly defined concern (UI, domain rules, data access, transport). Check: can the storage change without touching the UI?
- Modularity: independent, replaceable modules that talk through clear interfaces; high cohesion inside, low coupling between. Check: a module builds and tests on its own.
- Abstraction and information hiding: hide complexity behind a small interface, so callers only need to know what they use. Check: callers don't depend on internals. Caution: leaky or premature abstractions.
- Also: Law of Demeter (talk only to direct collaborators), composition over inheritance, least astonishment, fail fast with clear errors, explicit over implicit.

Links: https://github.com/castorm/engineering-principles, https://www.d.umn.edu/~gshute/softeng/principles.html, https://www.geeksforgeeks.org/software-engineering/basic-principles-of-good-software-engineering-approach/, https://martinfowler.com/bliki/Yagni.html, https://en.wikipedia.org/wiki/Don%27t_repeat_yourself

## SOLID

- S, single responsibility: a class has one reason to change, so it has one job. Smell: one class parses, stores and renders.
- O, open/closed: open for extension, closed for modification, through interfaces, strategies or plugins. Smell: the same switch on type edited for every new case.
- L, Liskov substitution: objects of a subclass can replace objects of the base class without breaking correct behavior (no stronger preconditions, no weaker guarantees). Smell: overrides that throw "not supported".
- I, interface segregation: several client-specific interfaces are better than one general interface. Smell: implementers with empty methods.
- D, dependency inversion: high-level modules don't depend on low-level modules; both depend on abstractions. Smell: domain code constructs database or HTTP clients itself.

Links: https://staff.cs.utu.fi/~jounsmed/doos_06/material/DesignPrinciplesAndPatterns.pdf, https://en.wikipedia.org/wiki/SOLID

## Usability

Nielsen's five quality components:
- Learnability: how fast can users do basic tasks the first time they meet the design?
- Efficiency: how fast can they work once they know it?
- Memorability: how easily do they find their way back after a long break?
- Errors: how many errors do they make, how severe are they, how easily do they recover?
- Satisfaction: how pleasant is it to use?

Ten heuristics: visibility of system status; match between the system and the real world; user control and freedom; consistency and standards; error prevention; recognition rather than recall; flexibility and efficiency of use; aesthetic and minimalist design; help users recognize, diagnose and recover from errors; help and documentation. Accessibility baseline: WCAG 2.2 level AA.

Links: https://www.nngroup.com/articles/usability-101-introduction-to-usability/, https://www.nngroup.com/articles/ten-usability-heuristics/, https://www.w3.org/TR/WCAG22/

## Security principles

- Confidentiality: protection against unauthorized access (token validation, encryption, access control).
- Integrity: protection against tampering (signatures, hashes, input validation, audit logs).
- Availability: protection against outages and overload (throttling, bulkheads, redundancy, backups).
- Attack surface reduction: least privilege, defense in depth, no unused endpoints, ports, permissions or debug features.
- Saltzer and Schroeder: economy of mechanism, fail-safe defaults, complete mediation (check every access), open design, separation of privilege, least privilege, least common mechanism, psychological acceptability.
- Also: zero trust (verify every request wherever it comes from), secure by default, privacy by design (collect and keep only what is needed), distrust input, secrets out of code and logs, secure supply chain, security event logging.

Links: https://www.security.gov.uk/policy-and-guidance/secure-by-design/principles/, https://learn.microsoft.com/en-us/azure/well-architected/security/design-patterns, https://en.wikipedia.org/wiki/Security_pattern, https://en.wikipedia.org/wiki/Saltzer_and_Schroeder%27s_design_principles

## Parallel and concurrent computing

- Concurrency structures many tasks that may interleave, even on one core; parallelism runs them at the same time on physically separate units. Concurrency is design, parallelism is execution.
- Shared memory: one address space; needs synchronization; watch cache coherence and false sharing. Distributed memory: processes or nodes exchange messages; adds latency and partial failure. NUMA: memory cost depends on the node; keep data near the threads that use it.
- Amdahl's law: speedup = 1 / ((1 - p) + p / n) for parallel fraction p on n units. The serial part caps the gain, so shrink it first. Gustafson's law: larger problems parallelize better.
- Hazards: race conditions, deadlock, livelock, starvation, priority inversion. Patterns: patterns.md, Concurrency and parallel.

Links: https://w3.cs.jmu.edu/kirkpams/OpenCSF/Books/csf/html/ParallelDesign.html, https://www.geeksforgeeks.org/system-design/distributed-system-patterns/, https://en.wikipedia.org/wiki/Amdahl%27s_law
