# Patterns and solutions

Check the problem table first; most findings map to a row. Then use the catalog. Prefer the simplest option that solves the recorded problem, built on a library from reuse.md where one exists.

## Problem table

| Problem | Solution | Library or product |
|---|---|---|
| Duplicate processing after retries | Idempotency key plus dedupe store or unique constraint (idempotent receiver) | database unique index |
| Lost update when two devices edit one record | Optimistic concurrency (version column, reject stale writes, then merge or ask); CRDT for collaborative data | Yjs, Automerge |
| Device events ordered by device clocks | Server sequence or version; Lamport or hybrid logical clocks | |
| Offline writes lost | Persistent outbox, replay with backoff, server dedupes | Room, SQLDelight, GRDB; WorkManager, BGTaskScheduler |
| Full resync slow or costly | Delta sync with a server cursor; tombstones for deletes | PowerSync, ElectricSQL, CouchDB replication |
| Reconnect storm after an outage | Exponential backoff with full jitter, capped | p-retry, tenacity, Resilience4j, cenkalti/backoff |
| Slow dependency drags everything down | Timeout, circuit breaker, bulkhead | Resilience4j, opossum, sony/gobreaker |
| Server overload | Token-bucket rate limit, load shedding, backpressure | gateway, Bucket4j, golang.org/x/time/rate |
| Repeated slow reads | Cache-aside with TTL and explicit invalidation | Caffeine, Valkey or Redis |
| N+1 queries | Join, eager loading or a batch loader | ORM includes, DataLoader |
| Deep pages slow | Keyset (cursor) pagination | |
| Long work inside a request | Queue plus workers; return a job ID and a status endpoint | BullMQ, Celery, River, Temporal |
| DB write and event publish must both happen | Transactional outbox with a relay | Debezium outbox router |
| Business transaction across services | Saga with compensating actions | Temporal |
| Broker delivers a message twice | Inbox table, dedupe by message ID | |
| Message that always fails | Retry limit, then dead letter queue | broker DLQ |
| Schema change without downtime | Expand, migrate, contract | Flyway, Liquibase, Alembic, Atlas |
| Replace a legacy module | Strangler fig behind a facade, anti-corruption layer | |
| Third-party API shape leaks into domain code | Adapter or anti-corruption layer | |
| Same switch on type in many places | Strategy or polymorphism | |
| Object with many optional parts | Builder | |
| Hidden global state | Dependency injection | Hilt, Koin, Spring |
| Many parts react to one change | Observer, event bus, reactive streams | Kotlin Flow, RxJS |
| Undo, redo or queued actions | Command, plus memento for undo | |
| Connection or sync lifecycle bugs | Explicit state machine with tested transitions | XState |
| UI freezes | I/O and CPU work off the main thread; debounce input | coroutines, async/await |
| Long lists stutter | Virtualized lists with stable keys | RecyclerView, LazyColumn, TanStack Virtual |
| Large payloads | Pagination, compression, field selection, delta sync | gzip or brotli at the server |
| Polling drains battery | Push to trigger sync; WebSocket or SSE while open | FCM, APNs |
| Token expires mid-flight | One shared refresh for all waiting calls (single-flight), retry once | AppAuth, OkHttp Authenticator |
| Secrets in code | Secrets manager or platform keystore; rotate the leaked one | OpenBao, Vault, Keystore, Keychain |
| Mass assignment | Explicit input DTOs or allow-lists | zod, pydantic |
| User reads another user's data (IDOR) | Object-level authorization on every access | framework policies |
| Tests flaky on time | Injectable clock, fake timers | |
| Tests flaky on network | Testcontainers, WireMock or msw, Toxiproxy for faults | |
| O(n²) membership checks | Hash set or map | standard library |
| Repeated expensive pure computation | Memoize with a bounded cache | functools.lru_cache, Caffeine |
| CPU-bound batch | Data decomposition over a worker pool | Rayon, ForkJoinPool, concurrent.futures, Piscina |
| Multi-stage processing | Pipeline with bounded queues | channels, Kafka Streams |
| Aggregation over large data | Map-reduce, columnar engines | DuckDB, Polars, Spark |
| Behavior differs per environment | Config from the environment; feature flags | OpenFeature with Unleash or Flagsmith |
| Bug crosses devices and services | Correlation IDs and distributed tracing | OpenTelemetry |
| Time zone bugs | Store UTC, convert at the edges, use a time zone library | java.time, zoneinfo, Temporal |

## Design patterns

Creational
- Factory Method: subclasses or config decide the concrete type. Not for one concrete type.
- Abstract Factory: families of objects that must match (per platform or theme).
- Builder: many optional parts or step-wise construction with an immutable result.
- Prototype: cloning a configured object is cheaper than building it.
- Singleton: one instance is a real invariant; let the DI container own it, never as hidden global state.
- Object Pool: expensive objects reused (connections, buffers); bound the pool, reset objects.

Structural
- Adapter: make an existing interface fit the one you need (SDKs, legacy code).
- Bridge: two dimensions vary independently (abstraction and platform).
- Composite: trees treated uniformly (UI trees, menus, file trees).
- Decorator: add behavior (logging, caching, retry) around an object without subclassing.
- Facade: one simple entry point to a complex subsystem.
- Flyweight: many similar objects share their immutable part.
- Proxy: control access (lazy loading, remote calls, caching, permissions).

Behavioral
- Chain of Responsibility: a request passes through handlers (middleware).
- Command: actions as objects for queues, undo, retry and offline outboxes.
- Interpreter: a small grammar; a parser library is usually simpler.
- Iterator: traversal without exposing structure; built into most languages.
- Mediator: components talk through one coordinator instead of to each other.
- Memento: snapshots for undo without exposing internals.
- Observer: subscribers react to changes.
- State: behavior depends on an explicit state with defined transitions.
- Strategy: interchangeable algorithms chosen at runtime.
- Template Method: fixed algorithm with overridable steps; prefer Strategy when composition works.
- Visitor: new operations over a stable structure (syntax trees).
- Null Object: a do-nothing default instead of null checks.

## Architecture

- Layered (presentation, domain, data): simple default; watch for logic leaking into the UI.
- Ports and adapters (hexagonal) or clean architecture: domain in the middle, I/O behind interfaces; makes sync and messaging testable.
- MVVM or MVI with unidirectional data flow for mobile and web UI state.
- Modular monolith: default for small teams. Microservices only for independent deployment, scaling or ownership; they cost network failure handling, observability and consistency work.
- Event-driven (publish-subscribe): loose coupling; needs idempotent consumers and tracing.
- CQRS: separate read and write models when their shapes or loads differ a lot.
- Event sourcing: state rebuilt from an event log when history is the product; high complexity, use rarely.
- Pipes and filters; plugin (microkernel); backend for frontend per client type; API gateway; strangler fig; anti-corruption layer; sidecar.

## Distributed and resilience

- Timeout on every remote call, with deadlines propagated.
- Retry with exponential backoff and jitter, only for idempotent or keyed operations.
- Circuit breaker; bulkhead; token- or leaky-bucket rate limiting; load shedding; backpressure.
- Idempotent receiver; inbox for dedupe; transactional outbox.
- Saga (orchestrated or choreographed) instead of distributed transactions; no two-phase commit across services.
- Competing consumers; publish-subscribe; request-reply with correlation ID; dead letter queue.
- Liveness and readiness checks; heartbeats.
- Leader election and locks from a proven store (etcd, ZooKeeper, database advisory locks), never home-made.
- Cache-aside, read-through, write-through, write-behind, with explicit invalidation.
- Leader-follower replication, quorum reads and writes, sharding, consistent hashing.
- Distributed tracing with W3C Trace Context.

## Offline-first and multi-device

- The local database is the UI's source of truth; the network updates it.
- Outbox for local writes, replay with backoff, server dedupes by ID.
- Delta sync with a per-device cursor; tombstones for deletes.
- A conflict policy per data type: last-write-wins on server time, field merge, CRDT, or ask the user.
- Optimistic UI with rollback on rejection.
- Background sync through the platform scheduler (WorkManager, BGTaskScheduler); push wakes the sync.
- Per-device identity and credentials, revocable per device.
- Versioned protocol with tolerant readers and a deprecation window for old clients.

## Concurrency and parallel

- Task decomposition: split the system by function into logically independent tasks that can run at the same time.
- Data decomposition: split a large data set and run the same step on each chunk in parallel (SIMD, threads, cluster).
- Fork-join: split into parallel subtasks, then join the results.
- Pipeline: stages connected by bounded queues; each stage works on a different item at the same time.
- Map-reduce: process in parallel (map), then aggregate the partial results (reduce).
- Master-worker (manager-worker): a coordinator hands tasks to a worker pool and collects results; work stealing balances load.
- Scatter-gather: ask many, combine the replies within a deadline.
- Producer-consumer: a bounded queue decouples rates.
- Barrier: every thread or process waits at a point until all arrive, then all continue.
- Thread pools and executors, futures and promises, async/await, structured concurrency (scopes that cancel their children).
- Actor model: state owned by one actor and changed only by messages.
- Synchronization: mutex, reader-writer lock, semaphore, condition variable, atomics. Avoid races with confinement, immutability and message passing first; avoid deadlocks with one global lock order and timeouts; keep critical sections short.
- Lock-free structures only with measured contention and a proven library. Double-checked locking only with correct memory semantics; prefer lazy-init helpers.

## Relational database patterns

- Normalize to third normal form; denormalize only for a measured read path, and document how copies stay in sync.
- Keys: surrogate keys (bigint identity, or UUIDv7 for distributed IDs); natural keys as unique constraints; composite keys (several columns identify a row) for junction tables.
- Many-to-many through a junction table with a composite primary key and indexes on both columns.
- Single table inheritance: one table for related types with a type column; simple, sparse columns.
- Class table inheritance: one table per class linked by foreign keys; normalized, more joins.
- Concrete table inheritance: one table per concrete class; no joins, duplicated columns.
- Entity-attribute-value (flexible attributes as rows): avoid; use real columns, or an indexed JSON column for truly dynamic attributes.
- Multipart (composite) indexes: equality columns first, then range; covering indexes for hot queries; partial indexes for sparse conditions; drop unused ones.
- Materialized views: stored results of expensive queries, refreshed on a schedule or on change.
- Caching in front of the database, invalidated on write.
- Queueing in the database (SELECT ... FOR UPDATE SKIP LOCKED) for small volumes; a broker beyond that.
- Audit log: who did what and when, append-only.
- Versioning: history or temporal tables so earlier states can be restored.
- Soft delete only with partial unique indexes and filtered queries; otherwise archive tables.
- Optimistic locking (version column) for user edits; pessimistic locking (SELECT ... FOR UPDATE) for short hot sections.
- Upsert (INSERT ... ON CONFLICT or MERGE) for idempotent writes; keyset pagination for large tables.
- Read replicas for read load; partition large tables by time; shard only when one node can't cope.
- Access code: repository, unit of work, data mapper or active record (one style per codebase); identity map; lazy loading with care (N+1).
- Migrations: expand and contract, each step compatible with the running app, batched backfills.

## Data engineering patterns

- ETL (transform, then load) vs ELT (load raw, transform in the warehouse with dbt).
- Batch vs streaming; lambda (batch plus stream) vs kappa (stream only).
- Medallion layers: bronze (raw), silver (cleaned), gold (business-ready).
- Change data capture from the database log (Debezium) instead of polling.
- Incremental loads with watermarks; idempotent loads (partition overwrite or MERGE) so reruns are safe.
- Slowly changing dimensions: type 1 overwrites, type 2 keeps history rows with validity dates.
- Star or snowflake schemas (Kimball); data vault (hubs, links, satellites) for auditable integration.
- Event time vs processing time; watermarks for late data; tumbling, sliding and session windows.
- Exactly-once results through idempotent sinks plus deduplication.
- Schema registry and data contracts; additive schema evolution.
- Quality gates at layer boundaries: counts, nulls, uniqueness, ranges, freshness.
- Dead letters for bad records; backfills as rerunnable jobs.
- Columnar files (Parquet) and table formats (Iceberg, Delta Lake, Hudi); partition pruning; compact small files.
- Lineage (OpenLineage); masking or tokenizing personal data; a feature store when ML training and serving share features.

## Security patterns

- Central identity provider with OIDC; short-lived access tokens and refresh tokens; PKCE for mobile and other public clients.
- mTLS for service and device identity; per-device credentials with revocation.
- Gatekeeper: validate and sanitize requests at an isolated edge.
- Valet key: scoped, time-limited tokens for direct storage access.
- Federated identity; role- or attribute-based access control enforced on the server.
- Input validation at every trust boundary, output encoding per context, parameterized queries.
- Secrets manager with rotation; envelope encryption at rest.
- Signed firmware and app updates verified before install.
- Throttling and bulkheads for availability; audit trail; secure sessions; Content Security Policy.
- Certificate pinning only with a rotation plan.

## Anti-patterns and fixes

| Anti-pattern | Fix |
|---|---|
| Spaghetti code (tangled, changes break unrelated parts) | Split by responsibility behind interfaces, characterization tests first |
| Golden hammer (one tool for every problem) | Pick per problem from this file |
| Boat anchor (unused code kept for later) | Delete (YAGNI); git keeps the history |
| Dead code | The dead-code track |
| God object | Split by responsibility (SRP) |
| Copy-paste programming | Extract once the copies must change together |
| Lava flow (nobody dares touch it) | Characterization tests, then small refactorings |
| Big ball of mud | Module boundaries enforced by rules (dependency-cruiser, import-linter, ArchUnit) |
| Magic numbers and strings | Named constants or config |
| Hard-coded environment values | Config from the environment |
| Premature optimization | Measure first |
| Cargo cult code | Remove what nobody can explain, or document why it stays |
| Shotgun surgery | Gather the concern in one module |
| Feature envy | Move the method to the data it uses |
| Primitive obsession | Value types |
| Singleton as global state | Dependency injection |
| Callback hell | async/await or structured concurrency |
| Busy waiting | Events, blocking queues or condition variables |
| Reinventing the wheel | reuse.md |
| Distributed monolith | Merge services, or fix boundaries and contracts |
| Chatty interfaces | Batch or aggregate calls |
| Database shared between services | APIs or events, one owner per table |
| Swallowed exceptions | Handle with context, or propagate |
| Stringly typed code | Enums and types |
| Interface with one implementation "for later" | Inline it (YAGNI) |

Links: https://sourcemaking.com/design_patterns, https://refactoring.guru/design-patterns, https://martinfowler.com/eaaCatalog/, https://microservices.io/patterns/, https://learn.microsoft.com/en-us/azure/architecture/patterns/, https://www.geeksforgeeks.org/system-design/design-patterns-for-relational-databases/, https://www.geeksforgeeks.org/blogs/types-of-anti-patterns-to-avoid-in-software-development/, https://www.geeksforgeeks.org/system-design/distributed-system-patterns/, https://w3.cs.jmu.edu/kirkpams/OpenCSF/Books/csf/html/ParallelDesign.html
