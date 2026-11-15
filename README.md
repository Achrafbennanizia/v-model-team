# V-model engineering team

A skill and a team of 17 agents for Claude Code and Cursor that build, audit, fix and improve software along the V-model. It was made for apps where several devices talk to each other (phones, web clients, servers, sensors), and it works on any codebase.

The agents ask their questions before they write code, share one map of the code instead of each exploring it, plan every change down to files and tests, and check their work with one automated gate. You get a branch of small, tested commits and a short written record of what was decided and why.

## What it does

- Builds new programs: asks the requirement questions up front, chooses the architecture and stack with you, creates the project with official generators, then implements and verifies it.
- Audits existing code: requirements, architecture, API design, communication between devices, logs, security, data, dead code, structure, speed and usability.
- Fixes what it finds, one finding per commit, each with a test that failed before the fix.
- Refactors without changing behavior, after asking what may change.
- Backs every result with real command output, and stops when something can't be checked.

## How it works

Each design step on the left of the V has a test level on the right that checks it:

```
Requirements (1) ....................... Acceptance tests (6)
  Architecture (2) ................... System tests (6)
    Interfaces and modules (3) ..... Integration and unit tests (6)
      Analysis (4), task specs, implementation (5)
```

| Phase | What happens | Written to docs/vmodel/ |
|---|---|---|
| 0 Setup | branch, baseline build and tests, the quiet gate script, the code map | STATUS.md, CODEMAP.md |
| 1 Requirements | one question round, then requirements with acceptance criteria and test cases | 00-decisions.md, 01-requirements.md |
| 2 Architecture | the current structure, or a new design with stack and ADRs | 02-architecture.md, adr/ |
| 3 Interfaces | a contract per link between parts, the API checklist, module notes | 03-design.md |
| 4 Analysis | all tracks in parallel, findings, a task spec per finding | 04-findings.md |
| 5 Implementation | coders execute the specs in their own worktrees | commits |
| 6 Verification | every test level, security re-scan, benchmarks | 05-rtm.md |
| 7 Report | quality gates, before and after metrics | 06-quality-report.md |

You approve at three points: the answers and requirements after phase 1, the fix plan after phase 4, and anything on the ask-first list (breaking APIs, migrations, removing features, large new dependencies, real hardware, production systems).

| Mode | Use it for |
|---|---|
| full | finding and fixing problems in existing code (default) |
| audit | analysis and a fix plan, no code changes |
| build | a new program, from the questions to tested code |
| resume | continuing a run in a new session |

Tracks run in parallel during analysis: code, API, multi-device, logs, security, data, dead code, refactoring, performance and usability. You can ask for only some of them.

```mermaid
flowchart TB
  W0[Wave 0 setup: cartographer, tester] --> W1[Wave 1 specify: questions, requirements, architect or designer]
  W1 --> W2[Wave 2 analyze in parallel: analysts, logs, security, data, dead code, refactor, perf, ux]
  W2 --> PL[Planner writes the task specs]
  PL --> W3[Wave 3 contracts]
  W3 --> W4[Wave 4 fixes: one coder per area, in parallel]
  W4 --> W5[Wave 5 improvements: dead code, refactoring, performance]
  W5 --> W6[Wave 6 verification]
  W6 --> W7[Wave 7 report]
```

## Questions first

Before a new program, a refactoring or a stack choice, the orchestrator sends all open questions in one numbered message, each with a proposed default. You answer only what differs, for example "defaults ok, except 6: Android and iOS; 10: EU hosting". Every answer goes into docs/vmodel/00-decisions.md, and the code follows it. The question sets are in references/questions.md: new program (22 questions), refactoring (10), architecture and stack (9), audit kickoff (5).

## The team

| Agent | Model | Job |
|---|---|---|
| orchestrator (your main session) | your choice | runs the question rounds, holds the gates, approves interface changes, merges |
| vm-planner | opus | turns findings into task specs, ownership and the task board |
| vm-designer | opus | chooses architecture style, modules and tech stack for new programs or a re-architecture |
| vm-architect | opus | recovers the current architecture, writes contracts and ADRs, rules on API changes |
| vm-requirements | sonnet | question lists, requirements, acceptance and traceability |
| vm-cartographer | sonnet | builds and updates the code map |
| vm-analyst | sonnet | finds bugs and smells in one area (one per area) |
| vm-coder | sonnet | executes one task spec in its own worktree (one per area) |
| vm-tester | sonnet | test harness, multi-device runs, fault injection, coverage and mutation tests |
| vm-logs | sonnet | groups logs into error signatures and traces each one to the code that writes it |
| vm-security | opus | threat model, scans, security tests, independent check of every security fix |
| vm-data | sonnet | schemas, queries, indexes, migrations and data pipelines |
| vm-deadcode | sonnet | finds unused code and proves nothing uses it |
| vm-refactor | sonnet | complexity and duplication, step-by-step refactoring specs |
| vm-perf | sonnet | performance budgets, benchmarks, profiling, faster algorithms |
| vm-ux | sonnet | usability heuristics and accessibility on real screens |
| vm-reviewer | opus | reviews risky diffs against their task spec |
| vm-summarizer | haiku | keeps the digest, the status and the final report short and true |

Agents start only when the work needs them. A small repo runs in one session with the same files and no subagents.

## Shared files

- CODEMAP.md: modules, entry points, data, dependencies, hot spots and reusable code. Every agent reads it instead of searching the repo.
- 00-decisions.md: every answer from the question rounds, with its source.
- docs/vmodel/swarm/ (kept out of git) coordinates a team run: CONTEXT.md holds facts and commands, OWNERSHIP.md says who may edit which paths, BOARD.md lists tasks, claims, ports and emulators, CHANGES.md is an append-only log of every change others must know about (APIs, schemas, config, removals, security, performance), and DIGEST.md gives the current state in under 80 lines.

## How it keeps token use low

- One code map instead of every agent exploring the repo.
- Task specs hold every decision (files, line ranges, solution, library, tests, commit message), so coders neither explore nor redesign.
- Lookup tables for patterns, API rules, architecture styles and libraries replace long deliberation.
- One quiet gate script that prints PASS lines and only the tail of a failure.
- Low-risk changes are checked by the gate alone; reviewers see only risky diffs.
- Reference files load one section at a time; SKILL.md stays near 250 lines.
- Strong models only where judgment matters (planning, design, security, review), a small model for summaries.
- Short replies and reports, and a stop after two failed attempts at the same step.

## How it avoids invented answers

- Every claim cites a file and line, a command and its output, or the locked library version.
- Findings are labeled confirmed, likely or suspected; only confirmed ones get fixed.
- Functions, flags and packages are checked before use. Package names are verified in the official registry, because code models invent them: in a 2024 study, 19.7% of the packages the tested models suggested didn't exist.
- Log lines are explained from the code that writes them.
- Unknowns are written down as questions instead of guessed.

## Checks

| Tier | Change | Checks |
|---|---|---|
| A | tests, docs, renames, dead-code removal backed by tool evidence | gate |
| B | bug fix or refactor inside one module | gate and a reviewer |
| C | API or schema change, migration, security fix, concurrency, algorithm change, large diff | gate, reviewer and the specialist's verification |

Default end gates, unless your repo sets its own: all tests pass and none flip across 3 runs; line coverage 80% and branch coverage 70% on code in scope, 90% on changed lines; mutation score 60% on core logic; no open Critical or High security findings; performance budgets met.

## Install

Per repo, for Claude Code and Cursor:

```
bash install.sh /path/to/your/repo
cat CLAUDE.snippet.md >> /path/to/your/repo/CLAUDE.md
```

install.sh copies .claude/ and .cursor/ into the repo and keeps any file that already exists there.

For all your projects in Claude Code:

```
mkdir -p ~/.claude/skills ~/.claude/agents
cp -R .claude/skills/v-model-engineering ~/.claude/skills/
cp .claude/agents/vm-*.md ~/.claude/agents/
bash ~/.claude/skills/v-model-engineering/scripts/make-cursor-agents.sh ~   # Cursor copies in ~/.cursor/agents
```

Cursor reads skills from .claude/skills/ and agents from .cursor/agents/. The Cursor rules stay per repo in .cursor/rules/. Optional tools that make the code map richer: lizard (`pip install lizard`), universal-ctags and tokei.

## Use

Ask in plain language; the skill picks the mode.

- "Build an app for shared shopping lists on Android and web with the v-model skill." You get one list of questions with defaults, then a design, a scaffold and the implementation.
- "Audit server/ and app/ with the v-model skill, don't change code yet."
- "Run the v-model pass in team mode on app/android and server/."
- "Refactor app/sync with the v-model skill." It asks the refactoring questions first.
- "Only the security and API tracks on server/api."
- "Resume the v-model run."

In Claude Code you can also type /v-model-engineering followed by the request.

## What you get

- A branch vmodel/<date> with one commit per finding, each message carrying the finding and requirement IDs.
- docs/vmodel/ with the map, the decisions, requirements, architecture, findings, traceability and a quality report with before and after metrics.
- scripts/vm-gate.sh, the one command that decides whether work is done.

## Customize

- scripts/vm-gate.sh: your real build, lint and test commands per area.
- Models: the model line in .claude/agents/vm-*.md; run make-cursor-agents.sh again for Cursor afterwards.
- Thresholds: the repo's own CI thresholds override the defaults.
- Rules: .cursor/rules/vm-*.mdc load by file type or topic; vm-core.mdc is always on, so keep it short.

## Folder layout

```
v-model-team/
├── README.md
├── CLAUDE.snippet.md
├── install.sh
├── .claude/
│   ├── skills/v-model-engineering/
│   │   ├── SKILL.md       workflow, rules, task spec, team, situations
│   │   ├── references/    api, architecture, codemap, links, patterns, principles, questions, reuse, team, tracks
│   │   └── scripts/       codemap-collect.sh, gate-template.sh, log_signatures.py, make-cursor-agents.sh
│   └── agents/            17 vm-*.md agents
└── .cursor/
    ├── agents/            the same 17 agents for Cursor (model: inherit)
    └── rules/             9 vm-*.mdc rules
```

## Limits

- Agents work from what they can run. Tests on real hardware (BLE, sensors, firmware) need your devices; the skill lists them for you.
- Team runs cost tokens roughly in proportion to the number of agents. Start with an audit to see how big the work is.
- Agent teams in Claude Code are experimental and optional; normal subagents are enough.
- Standards (ISO, OWASP) are used as checklists. Running the skill doesn't make a project compliant.
- The scripts are generic and the gate script needs your commands. It hasn't been tried on every stack yet.

## Sources

references/links.md lists the standards, guides and tools the skill builds on.
# v-model-team
