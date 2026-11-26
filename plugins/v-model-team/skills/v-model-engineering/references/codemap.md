# Code map

docs/vmodel/CODEMAP.md is the shared picture of the code. Agents read it instead of exploring, which saves more tokens than anything else in this skill. It tells an agent where to look; the agent still opens the lines it cites or changes.

## Build

1. Raw facts: `bash $SKILL/scripts/codemap-collect.sh <repo> docs/vmodel/codemap-raw`. It writes files, directories, lines of code, 12-month churn, complexity warnings, symbols, manifests, entry points, data files and tests. It uses tokei or cloc, lizard and universal-ctags when they are installed and skips them otherwise.
2. Stack facts, only for the stacks in the repo:

| Stack | Dependencies | Entry points and contracts |
|---|---|---|
| JS/TS | `npx depcruise src --output-type mermaid`; `npx madge --circular src` | route files of the framework, `grep -rn "router\.\(get\|post\|put\|delete\)"`, OpenAPI files |
| Python | `pydeps <pkg> --show-deps --no-output`; import-linter for layer rules | `flask routes`; `python manage.py show_urls` (django-extensions); FastAPI `app.openapi()` |
| Go | `go list -f '{{.ImportPath}}: {{join .Imports " "}}' ./...` | `grep -rn "HandleFunc\|\.GET(\|\.POST("`; main packages |
| JVM, Android | `./gradlew dependencies`; `jdeps -summary` | AndroidManifest.xml components, res/navigation, `@*Mapping` annotations |
| Swift | `swift package show-dependencies` | `@main`, AppDelegate or SceneDelegate, Info.plist URL types |
| Rust | `cargo tree`; `cargo modules structure` (cargo-modules) | main.rs, bin targets, route macros |
| C, C++ | `cmake --graphviz=deps.dot .` | `main()`, CMake targets |
| Data | `pg_dump --schema-only`, `sqlite3 <db> .schema`, ORM models | migrations folder, pipeline DAGs |
| Messaging | grep publish and subscribe calls and topic strings | proto, AsyncAPI or topic docs |

3. Write CODEMAP.md from the template. Write only what tools or opened files show and mark gaps "unknown". Keep the index under about 150 lines; give big areas their own CODEMAP-<area>.md linked from the index.

## Template

```
# Code map | commit <sha> | <date>

## Index
System: <two sentences>. Runtime roles: <server, android, web, ...>.
Stack: <languages and frameworks with versions from the lockfiles>.
| Area | Path | Owner | Purpose | Section |

## <area>
| Module | Path | Responsibility | Public interface | Depends on | Used by | Tests | Coverage |

## Entry points
| Kind (route, handler, job, CLI, screen, platform component) | Name | file:line | Area |

## Data
Stores; tables or collections with keys and indexes; migrations path;
flows (source, transform, sink); sensitive fields.

## Communication
Pointer to the matrix in 02-architecture.md; external services; protocols, topics, contract files.

## Dependency graph
Mermaid graph of areas and main modules; list of cycles.

## Hot spots
| File | Churn 12 mo | Max complexity | LOC | Fan-in | Findings | Why it matters |

## Reuse index
| Need | Existing code (file:symbol) | Notes |

## Conventions
Errors, logging, config, dependency injection, naming, test layout.

## Glossary
```

## Update

After each merge: `git diff --name-only <old>..<new>`, then rewrite only the sections for those modules, add new reuse entries and bump the header commit. An agent that finds the map wrong appends a CHANGES entry of type map with the correction; the cartographer applies it.

## Reading rules

Read the index and your area's section. Line numbers in the map are hints; open the file before you cite it. Don't load the whole map when one section answers the question.
