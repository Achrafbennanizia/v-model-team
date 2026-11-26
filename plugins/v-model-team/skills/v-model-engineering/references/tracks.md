# Tracks

Each track detects problems in phase 4 and fixes them in phase 5 through task specs. Read only the section you need.

## Test case design

Techniques (ISO/IEC/IEEE 29119-4): equivalence partitions; boundary values (at, just below, just above each limit); decision tables; state transitions, including invalid ones; pairwise combinations when a configuration space is too large; property-based tests for invariants (sync converges, merge is order-independent, parse(serialize(x)) == x); metamorphic relations where there is no easy oracle; error guessing from the findings.

Case checklist for each requirement or interface: normal path; empty, null and missing values; boundaries; invalid and malicious input; errors and timeouts from each dependency; two or more devices at once; offline, reconnect and duplicate delivery; restart in the middle of an operation; old and new versions together; permission denied; load at and above the budget. Mark a case that doesn't apply as n/a with a reason.

Test rules: deterministic (inject the clock and random seeds, wait on conditions with a timeout instead of sleeping, isolate state); names carry REQ and F IDs; real dependencies through Testcontainers where cheap, fakes otherwise.

## Multi-device and concurrency checklist

- Every remote call has a timeout; retries use exponential backoff with jitter and a cap, and only for idempotent or keyed operations.
- Reconnects back off; heartbeats or keepalives detect half-open connections.
- At-least-once delivery is assumed: messages carry unique IDs, receivers drop duplicates.
- No ordering across connections or devices is assumed; per-entity versions or sequence numbers decide.
- Queues are bounded; producers handle backpressure or rejection.
- Events from different devices are never ordered by device clocks; use server order, versions or logical clocks. Last-write-wins on device time is tested with skewed clocks.
- Pending writes persist in a local outbox and survive restarts; the conflict policy is written down and tested with concurrent edits; the UI shows sync state.
- Every multi-step operation survives a crash or a dropped link between steps (transaction, outbox or compensation).
- Messages and APIs carry a version; old and new peers are tested together or explicitly unsupported; readers ignore unknown fields.
- Shared mutable state is guarded or confined; no blocking I/O on the UI thread; race detectors run where the stack has one (go test -race, ThreadSanitizer).
- TLS with certificate validation on every link; per-device, revocable credentials; the server validates everything a device sends.
- A correlation ID follows each request across devices and services.

## Logs

1. Collect per run and instance into $SWARM/logs/<run-id>/<instance>/: `adb -s <serial> logcat -v threadtime`, `xcrun simctl spawn <device> log stream`, `docker compose logs --timestamps`, browser console (Playwright console events), CI logs, crash reports (tombstones, ANR traces, iOS crash logs). Redact tokens, passwords and personal data first.
2. Group: `python3 $SKILL/scripts/log_signatures.py <files> --top 30 > $SWARM/logs/<run-id>/signatures.md`. Work from the table, not the raw logs.
3. Normalize clocks: note each device's offset against the server at a known event.
4. Correlate by correlation or request ID; otherwise by a time window around each error. A missing ID is a finding.
5. Rank by count, severity and requirement impact. The first error in a cascade, and the warnings just before it (retries, timeouts, slow queries), usually matter most.
6. Locate the emitting code by grepping the constant part of the message and following the stack trace. If a dependency or another service writes it, name it before going further.
7. Write the hypothesis, then reproduce it with a test or scenario. Only reproduced signatures are confirmed.
8. Log quality findings: swallowed errors, errors at debug level, missing correlation ID, app version or device ID, secrets or personal data in logs, noise that hides errors, silent failure paths.

## Security

Principles: principles.md, Security principles. Patterns: patterns.md, Security patterns.

1. Threat model: from the communication matrix, list assets, entry points and trust boundaries; apply STRIDE to each boundary (spoofing, tampering, repudiation, information disclosure, denial of service, elevation of privilege). Each threat gets a mitigation and a test, or a finding.
2. Scans, recording tool, version, command and counts: Semgrep or CodeQL, plus Bandit (Python), gosec (Go), SpotBugs with Find Security Bugs (JVM), eslint security plugins (JS/TS), cargo clippy (Rust), MobSF (Android, iOS); osv-scanner or the ecosystem audit (npm audit, pip-audit, govulncheck, cargo audit, OWASP Dependency-Check); gitleaks or trufflehog over the tree and the git history; Trivy for images and infrastructure files. Triage every hit as confirmed, false positive (with the reason) or needs a test.
3. Targeted tests against local instances: missing, expired, revoked and tampered tokens; object-level authorization (user or device A can't read or change B's data, OWASP API1); role checks on the server; oversized and malformed input, injection for every interpreter in use (SQL, shell, template, path), upload type and size, SSRF; replay of a captured request; rate limits on login and expensive endpoints; cleartext traffic (Android network security config, iOS ATS), CORS, security headers, cookie flags, debug flags in release; mobile storage, exported components, WebView bridges, deep links; device default credentials, unauthenticated local services, signed firmware, BLE pairing, MQTT TLS, auth and ACLs; ZAP baseline or API scan; time-boxed fuzzing of parsers (go test -fuzz, Atheris, Jazzer, cargo-fuzz, libFuzzer).
4. Findings carry a CWE ID, the OWASP reference (ASVS or MASVS requirement, Top 10 or API Top 10), exploit evidence and a draft spec.
5. After each security fix the security agent, not the coder, re-runs the reproduction and the scanners and keeps the regression test.

Rules of engagement: only targets started for this run or named by the user, never production, third-party services or other people's devices; no destructive payloads; a live secret is reported by location (file:line or commit), never by value, and the user rotates it; an exploitable issue in a deployed system stops that work and goes to the user.

## Data

Patterns: patterns.md, Relational database patterns and Data engineering patterns.

1. Schema: a primary key on every table; foreign keys with defined delete behavior; unique and check constraints for invariants; NOT NULL by default; timestamps with time zone in UTC; decimal for money; consistent names.
2. Indexes: foreign keys and hot WHERE, JOIN and ORDER BY columns; composite order equality first, then range; covering indexes for hot queries; partial indexes for sparse predicates; unused and duplicate indexes removed (PostgreSQL: pg_stat_user_indexes with idx_scan = 0).
3. Queries: EXPLAIN (ANALYZE) on the hot queries from the map, logs and pg_stat_statements; N+1, OFFSET paging on large tables, SELECT *, unbounded results, string-built SQL.
4. Transactions: isolation level stated; version column for user edits; SELECT ... FOR UPDATE (SKIP LOCKED for queues) for contended rows; upserts for idempotent writes; short transactions with no network calls inside; retries only for serialization failures and deadlocks.
5. Migrations: expand, migrate, contract; every step compatible with the running app; reversible or with a tested rollback; batched backfills; tested on a copy with realistic volume; linted with squawk (PostgreSQL) or sqlfluff.
6. Mobile databases (Room, SQLDelight, GRDB): migration tests, WAL mode, queries off the main thread.
7. Pipelines: reruns are idempotent; incremental loads use watermarks; late data is handled; schemas are versioned contracts; quality checks run at layer boundaries (counts, nulls, uniqueness, ranges, freshness); bad records go to a dead letter; personal data is masked; lineage is recorded.
Measure on a copy or a Testcontainers database, never on production.

## Dead code

1. Detect: knip (JS/TS files, exports, dependencies), vulture and deptry (Python), staticcheck U1000 and deadcode (Go), compiler warnings plus cargo-machete or cargo-udeps (Rust), Android Lint UnusedResources and detekt (Kotlin), Periphery (Swift), cppcheck unusedFunction and -Wunused (C, C++), dart analyze. Coverage data adds candidates, not proof.
2. Verify each candidate and record the checks: repo-wide grep including configs, templates, manifests, build scripts and SQL; dynamic use (reflection, dependency injection, string lookups, serialization, plugins, native bindings, platform entry points such as Android manifest components, iOS selectors and storyboards, service workers, scheduled and queue handlers, feature flags); public API exports (deprecate first, remove later with approval); test-only use (dead unless a test helper).
3. Remove in small commits per area (`chore(dead-code): remove unused ReportCache (F-031)`); build every target and run the full suite; removed exports, endpoints, files or dependencies get a CHANGES entry of type removal. Commented-out code goes outright.
4. Never remove migrations, generated code (fix the generator input), code behind flags that config still enables, shims inside a deprecation window, or vendored code.

## Refactoring

Principles: principles.md.
1. Metrics: lizard (complexity), jscpd or PMD CPD (duplication), dependency cycles from the map; hot spots are churn times complexity. Without repo settings, flag functions above 10 cyclomatic or 15 cognitive complexity, over 50 lines, over 4 parameters or nesting deeper than 3, and files over 500 lines. Flags start a review; they are not orders.
2. Each refactoring finding names the smell, the principle it breaks, the target structure and the named steps (Extract Function, Extract Class, Move Function, Inline Function, Replace Conditional with Polymorphism, Introduce Parameter Object, Replace Magic Literal, Split Phase, Decompose Conditional, Remove Flag Argument, Encapsulate Collection).
3. Loop: characterization tests if coverage is thin, one small step, tests green, commit (`refactor(sync): extract retry policy from SyncWorker (F-040)`), next step; metrics before and after.
4. Refactor only hot spots or code that blocks a fix or a test; skip code scheduled for deletion. The result must be simpler, not more abstract. Renaming or moving anything another group uses needs a CHANGES entry first.

## Performance

1. Budgets from the requirements (API p95 latency, cold start, frame time, memory, battery, data per sync); if none exist, propose them from the baseline and ask.
2. Benchmarks in the stack's harness: JMH, Jetpack Microbenchmark and Macrobenchmark, XCTest performance tests, pytest-benchmark, go test -bench with benchstat, criterion, Vitest bench, Google Benchmark, hyperfine, k6 or Locust. Release builds, fixed inputs, warm-up, at least 10 runs, median and spread, machine recorded. Raw results in $SWARM/bench/.
3. Profile under realistic load: flame graphs (perf, async-profiler, py-spy, pprof, Chrome DevTools, Android Studio Profiler, Xcode Instruments), allocation profilers, query stats and EXPLAIN, payload sizes and request counts per user action, frame timing.
4. Usual causes: O(n²) loops where a set or map gives O(n); repeated linear search; sorting inside loops; string concatenation in loops; recomputation that a bounded cache would avoid; the wrong structure (list instead of set, map, heap, deque or trie); N+1 queries and missing indexes; chatty network calls; full sync where delta sync works; polling where push works; blocking I/O on hot or UI paths; unbounded caches and leaks; needless re-renders; large payloads without paging or compression.
5. Change loop: equivalence tests first (old and new implementation on the same random and edge inputs; the old one stays as the oracle until merge); change, preferring a standard library or library implementation; benchmark before and after on the same machine at n, 10n and 100n; keep the change only if the gain beats run-to-run noise and moves a budget or hot path (default at least 10%), otherwise revert and record "no gain"; check side effects (iteration order, stale caches, races, latency from batching) and record them in CHANGES.md; add a regression benchmark with a tolerant budget.
6. Never trade correctness for speed; algorithmic gains beat micro-tuning.

## Usability

Principles: principles.md, Usability.
1. Walk each main flow from the requirements on an emulator, simulator or browser; capture screenshots (Playwright, `adb exec-out screencap -p > shot.png`); count steps per task.
2. Check each screen against the 10 heuristics: status visible, loading, empty, error and offline states present, error messages plain with a way to recover, consistent controls, undo or confirmation for destructive actions, no need to remember data between screens.
3. Accessibility basics (WCAG 2.2 AA): contrast, touch targets (48 dp Android, 44 pt iOS), screen-reader labels, focus order; Lighthouse or axe (web), Accessibility Scanner or Espresso accessibility checks (Android), Accessibility Inspector (iOS).
4. Findings: heuristic, screen, severity 0 to 4, draft fix. A heuristic review finds likely problems; only tests with real users measure learnability and satisfaction, so recommend a short test with five users for key flows.

## Tools

- Several clients: Android emulators (adb -s per serial), iOS simulators (xcrun simctl), one Playwright browser context per simulated device, docker compose --scale.
- UI flows: Playwright (web); Maestro, Espresso or XCUITest (mobile).
- Network faults: Toxiproxy, Linux tc netem, Playwright context.setOffline, `adb shell svc wifi disable` and `svc data disable`, `adb emu network delay` and `adb emu network speed`.
- Clock skew: libfaketime; emulator or simulator clock settings.
- Brokers and devices: a local Mosquitto broker with mosquitto_pub and mosquitto_sub as extra devices.
- Contracts: Pact or schema validation tests. Mocks: WireMock, msw. Real dependencies: Testcontainers.
- Properties: Hypothesis, fast-check, jqwik, proptest. Load: k6, Locust, Gatling.
- Coverage and mutation: JS/TS (Vitest or Jest coverage, Stryker), Python (pytest-cov, mutmut), JVM and Android (JaCoCo, PIT), Go (go test -cover, Gremlins), Rust (cargo llvm-cov, cargo-mutants), Flutter (flutter test --coverage), Swift (Xcode coverage), C and C++ (gcov or llvm-cov, Mull).
- Hardware links (BLE and similar): an interface and a fake for the logic; host-side firmware tests (GoogleTest, Unity, CppUTest); real-device tests listed for the user unless a device is attached and approved.
