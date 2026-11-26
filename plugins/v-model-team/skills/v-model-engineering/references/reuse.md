# Reuse before writing

## Reuse ladder

Go down the list and stop at the first step that fits. Record the step in the task spec ("Reuse:").
1. Code already in the repo: the CODEMAP reuse index, then grep.
2. The language's standard library or the platform SDK.
3. A dependency already in the lockfile.
4. A maintained open-source library.
5. An off-the-shelf product or managed service, when running it costs less than building and maintaining the feature.
6. New code, kept minimal, with the reason in the spec.

## Library check

Two minutes, not a research project:
- Exists: the exact name is in the official registry (npm, PyPI, Maven Central, crates.io, pub.dev, the Go proxy) and links to the expected repository and publisher.
- License: MIT, BSD, Apache-2.0, ISC, MPL-2.0 are fine; LGPL usually fine (ask for mobile apps); GPL and AGPL need the user's approval. Check with license-checker (npm), pip-licenses, go-licenses, cargo-deny or a Gradle license report.
- Alive: a release within about 12 months, or a small and finished scope.
- Used widely: downloads and dependents.
- Safe: no unpatched high or critical advisories (osv-scanner).
- Fits: covers the need without a wrapper bigger than about 50 lines; size acceptable on mobile.
Tie-break: the one already in the dependency tree, then the most widely used. Pin the version.

## Don't build these yourself

Cryptography, password hashing, OAuth and OIDC flows, sessions and JWT handling, date, time and time zones, parsers for standard formats (JSON, CSV, XML, YAML, URLs, email addresses), HTTP clients, retry, backoff and circuit breakers, ORMs and migrations, job queues and schedulers, sync engines and CRDTs, caches, logging, metrics and tracing, feature flags, internationalization, rich-text editors, PDF generation, image processing, search engines, payments, rate limiters, validation frameworks.

## Libraries and products by need

Order per row: JS/TS | Python | JVM and Android | iOS | Go | Rust. A dash means use the platform default or the cross-stack option.

- HTTP client: fetch, ky, axios | httpx, requests | OkHttp, Retrofit, Ktor | URLSession, Alamofire | net/http | reqwest
- Retry and backoff: p-retry | tenacity | Resilience4j | - | cenkalti/backoff | backon
- Circuit breaker: opossum | pybreaker | Resilience4j | - | sony/gobreaker | -
- Validation: zod, valibot | pydantic | Hibernate Validator, Konform | - | go-playground/validator | validator, garde
- Contracts and serialization: OpenAPI with openapi-generator or openapi-typescript; Protocol Buffers with buf; JSON Schema | pydantic | kotlinx.serialization, Jackson | Codable, swift-protobuf | encoding/json, protobuf | serde, prost
- OAuth and OIDC clients: oidc-client-ts, Auth.js | Authlib | AppAuth-Android, Spring Security | AppAuth-iOS | golang.org/x/oauth2, coreos/go-oidc | openidconnect
- Identity provider: Keycloak, Authentik or ZITADEL self-hosted; Auth0, Okta, Cognito, Firebase Auth or Supabase Auth managed.
- Password hashing (Argon2id or bcrypt): argon2 | argon2-cffi | Spring Security Argon2PasswordEncoder | - | golang.org/x/crypto/argon2 | argon2
- Cryptography: libsodium bindings | cryptography, PyNaCl | Tink | CryptoKit | crypto/*, golang.org/x/crypto | RustCrypto, ring
- Secrets: OpenBao or HashiCorp Vault, cloud secret managers, SOPS for encrypted files; Android Keystore and iOS Keychain on devices.
- Local database: Dexie or RxDB (IndexedDB) | sqlite3 | Room, SQLDelight | GRDB, SwiftData | modernc.org/sqlite | rusqlite, SQLx
- Sync engines and CRDTs: PowerSync, ElectricSQL, CouchDB with PouchDB, Firestore offline persistence; Yjs, Automerge. Don't start new work on Realm or Atlas Device Sync, which MongoDB deprecated in 2024.
- Brokers: Eclipse Mosquitto or EMQX (MQTT), RabbitMQ, Apache Kafka, NATS, Valkey or Redis streams; MQTT clients: Eclipse Paho, MQTT.js, HiveMQ MQTT Client.
- Background jobs and workflows: BullMQ | Celery, RQ, Dramatiq | Quartz, Spring Batch, WorkManager (Android) | BGTaskScheduler | River, asynq | -; Temporal for durable workflows in any stack.
- Realtime: ws, Socket.IO | websockets | OkHttp WebSocket, Ktor | URLSessionWebSocketTask | coder/websocket, gorilla/websocket | tokio-tungstenite; product: Centrifugo.
- Caching: lru-cache | functools.lru_cache, cachetools | Caffeine | NSCache | ristretto | moka; shared: Valkey or Redis (check the license), Memcached.
- Feature flags: OpenFeature SDKs with Unleash, Flagsmith or GrowthBook.
- Observability: OpenTelemetry SDKs; Prometheus and Grafana; Loki; Jaeger or Tempo; crash reports with Sentry or Firebase Crashlytics.
- Logging: pino | structlog, logging | SLF4J with Logback, Timber (Android) | Logger (OSLog) | log/slog | tracing
- Migrations: Prisma Migrate, Drizzle Kit, Knex | Alembic, Django migrations | Flyway, Liquibase, Room migrations | GRDB migrations | golang-migrate, goose, Atlas | sqlx migrate, refinery
- Data access: Prisma, Drizzle, Kysely | SQLAlchemy, Django ORM | jOOQ, Hibernate, Exposed | GRDB | sqlc, sqlx, GORM | SQLx, Diesel, SeaORM
- Date and time: Temporal (polyfill), date-fns | datetime, zoneinfo | java.time, kotlinx-datetime | Foundation | time | chrono, jiff
- Testing: Vitest or Jest, Playwright, msw | pytest, Hypothesis | JUnit 5, Kotest, MockK, Espresso | XCTest, XCUITest | testing, testify | cargo test, proptest; any stack: Testcontainers, WireMock, Toxiproxy, Pact, k6, Maestro.
- Parallelism: worker_threads, Piscina | concurrent.futures, multiprocessing, asyncio; Ray or Dask for clusters | ExecutorService, virtual threads, ForkJoinPool, Kotlin coroutines | Swift concurrency, TaskGroup | goroutines, errgroup | Rayon, Tokio; C and C++: OpenMP, oneTBB.
- Rate limiting: rate-limiter-flexible, express-rate-limit | limits, slowapi | Bucket4j, Resilience4j | - | golang.org/x/time/rate | governor; at the edge: NGINX, Envoy, Traefik, Kong.
- Search: PostgreSQL full-text search first; then Meilisearch, Typesense or OpenSearch.
- State machines: XState | transitions | Spring Statemachine | - | looplab/fsm | -
- Dependency injection: tsyringe, InversifyJS | dependency-injector | Hilt, Koin, Spring | - | wire, fx | -
- UI performance: TanStack Virtual, react-window | - | RecyclerView, LazyColumn; Coil or Glide for images | Kingfisher or SDWebImage | - | -
- Data engineering: dbt; Airflow, Dagster or Prefect; Spark, Flink, Kafka Streams; DuckDB and Polars for local or medium data; Debezium for change data capture; Airbyte or dlt for ingestion; Great Expectations, Soda or dbt tests for quality; Parquet, Iceberg, Delta Lake; OpenLineage; Trino.
- Architecture rules in CI: dependency-cruiser | import-linter | ArchUnit, Konsist | - | go-arch-lint | -
