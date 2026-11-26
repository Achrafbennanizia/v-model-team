---
name: v-model-engineering
description: "Audit, fix and improve an app along the V-model with an agent team that shares a code map: requirements, architecture, multi-device communication, logs, security, data, dead code, refactoring, performance, usability and tests, with risk-based checks. Use for end-to-end code audits, bug hunts, security, cleanup or speed passes."
---

# V-model engineering

Take an existing codebase through the V-model with as few tokens as the work allows: map the code once, plan every change down to files, symbols and tests, let coders execute the plans, and verify each level on the way back up. One session can run it alone. For larger scopes the session becomes the orchestrator of an agent team that works in parallel groups.

```
Requirements (1) ....................... Acceptance tests (6)
  Architecture (2) ................... System tests (6)
    Interfaces and modules (3) ..... Integration and unit tests (6)
      Analysis (4), task specs, implementation (5)
```

$SKILL is this skill's folder (.claude/skills/v-model-engineering in the repo or in your home folder). $SWARM is the absolute path of docs/vmodel/swarm/.

## Files

Read this file fully. Open a reference only when a step points to it, and only the section you need (`grep -n '^## ' <file>` lists them). If a reference is missing, continue with this file and note the gap in STATUS.md.

| File | Open when |
|---|---|
| references/codemap.md | building or updating the code map |
| references/tracks.md | running a track or writing tests: test case design, multi-device, logs, security, data, dead code, refactoring, performance, usability, tools |
| references/patterns.md | choosing a solution: problem table first, then GoF, architecture, distributed, offline, concurrency and parallel, database, data engineering, security, anti-patterns |
| references/principles.md | judging a design: KISS, DRY, YAGNI, separation of concerns, modularity, abstraction, SOLID, usability, security principles, parallel computing basics |
| references/reuse.md | before writing non-trivial code: reuse ladder, library check, libraries and products by need |
| references/team.md | running a team: starting agents, ownership, coordination files, briefs, reports, reviews, merging |
| references/links.md | looking up a standard or a source |
| scripts/codemap-collect.sh | raw facts for the code map |
| scripts/gate-template.sh | template for the repo's one-command gate |
| scripts/log_signatures.py | grouping log lines into error signatures |
| scripts/make-cursor-agents.sh | Cursor copies of the agent files |

## Operating rules

Safety
- Work on a branch (vmodel/<date>; team writers on vmodel/<date>/<agent-id>), one finding per commit. No push, force-push or history rewrite unless asked.
- Ask first: breaking an API, protocol or data format others rely on; database migrations; removing features or public API; large or copyleft dependencies; real hardware or firmware; production systems, real user data, secrets.
- Scanners, fuzzers and load tests only against what this run started or the user named.
- Never delete, skip or loosen a test, or exclude code from coverage, to pass a gate.

Evidence
- Every claim cites a file:line you opened, a command you ran with its output, or the locked version's docs. Numbers are copied from tool output.
- Findings are confirmed (reproduced or failing test), likely (traced, not run) or suspected (pattern or scanner hit). Only confirmed findings get a fix spec; likely ones get a reproduction task.
- Before using a symbol, flag, config key or endpoint, find its definition. Before adding a package, check the exact name in the official registry, its publisher and license, and pin it.
- A log line is explained from the code that writes it. Unknown stays "unknown" with a question. Agents share no memory: what others need goes in a file.

Efficiency
- Read CODEMAP.md before exploring, then grep, then read only the line ranges you need.
- Decide with the tables in patterns.md and reuse.md. Deliberate only where no table answers: architecture, security, concurrency, data migrations.
- Reuse before writing: repo code (the map's reuse index), standard library, an existing dependency, a maintained open-source library, an off-the-shelf product, and new code last.
- Run checks through scripts/vm-gate.sh, which prints PASS lines and failure tails only. Large outputs go to files; quote the lines that matter.
- Start an agent only when it saves time or context: independent areas, parallel analysis, a fresh reviewer. At most 4 writers at once.
- Briefs and task specs carry everything an agent needs. Replies are at most 10 lines, reports at most 25.
- Two failed attempts at one step: stop and report.

Engineering
- KISS, DRY, YAGNI, separation of concerns, SOLID (principles.md). A pattern only when a finding needs it.
- The smallest change that fixes the root cause. Behavior changes, refactors, deletions and performance changes go in separate commits.
- Interface changes are additive and versioned where possible; deprecate before removing.
- STATUS.md is the resume point; keep it current.

## Modes and tracks

- Modes: full (phases 0 to 7, default); audit (0 to 4, no source changes); resume (read STATUS.md, DIGEST.md and 04-findings.md, re-run the gate, continue).
- Tracks, all by default or the ones the user names: code, multi-device, logs, security, data, dead code, refactoring, performance, usability.
- Solo for one module, a small repo or no subagent support; team when the scope spans several apps, services or packages, or when the user asks.
- Stay inside the scope the user names. For a big repo without one, propose a scope in phase 0. A single bug skips the V: one finding, one spec, phase 5.
- Gates marked (approval) wait for the user if present. If the user said not to stop, record the decision in STATUS.md and continue, except for ask-first items.

## Workflow

Artifacts: docs/vmodel/ holds STATUS.md, CODEMAP.md, 01-requirements.md, 02-architecture.md, 03-design.md, 04-findings.md, 05-rtm.md, 06-quality-report.md and adr/. Team files live in $SWARM, kept out of git with .git/info/exclude.

Phase 0: setup, baseline, code map
1. Create the branch. Read the README, build files and CI config.
2. Install the declared dependencies; run build, lint, type check, tests and coverage; record commands and results in STATUS.md.
3. Copy scripts/gate-template.sh to scripts/vm-gate.sh on the work branch and fill in the repo's real commands per area. Every later check uses it.
4. Build CODEMAP.md with references/codemap.md: scripts/codemap-collect.sh first, then modules, entry points, data, communication, dependency graph, hot spots and the reuse index.
5. Start the app; list each runtime role and how to start several instances of it; note roles that need real hardware.
6. Choose solo or team. For a team, write CONTEXT.md, OWNERSHIP.md and BOARD.md (team.md).
7. A build or app that doesn't run is F-001; ask if fixing it needs secrets, services or hardware.
Gate: baseline recorded, gate script runs, map written.

Phase 1: requirements
Collect requirements from docs, issues, code and the user; infer missing ones and mark them inferred with the file that shows the behavior. Each has an ID, an EARS sentence ("When <trigger>, the <system> shall <response>"), acceptance criteria and its test cases (tracks.md, Test case design). Cover the ISO/IEC 25010 qualities, multi-device behavior (offline, sync latency, conflicts, ordering, version mismatch), the ASVS level (level 2 for most apps with sensitive data) and MASVS for mobile, performance budgets and usability goals.
Gate (approval): the user confirms inferred requirements, priorities, security level and budgets. Contradictions become questions.

Phase 2: architecture
From code, not docs: Mermaid context and container views; a communication matrix (from, to, channel, mode, format, auth, trust boundary, on failure); where sensitive data lives and travels; sequence diagrams for cross-device flows; weaknesses against the requirements. Structural problems get a to-be design and ADRs, reached in small steps. Write the system test spec.
Gate: every requirement maps to a component, and every link has a failure behavior or a finding.

Phase 3: interfaces and modules
A contract per link (schema, version, errors, timeout, retry, idempotency, ordering, limits), checked against the code. Module notes come from the map. I/O sits behind interfaces (ports and adapters), or that is a finding. Write the integration and unit test specs.
Gate: each contract matches the code or has a finding.

Phase 4: analysis and task specs
1. Run the tracks (tracks.md). In a team, analysts run in parallel and each writes $SWARM/findings/<agent-id>.md with a draft spec per finding.
2. Merge into 04-findings.md: global ID, track, severity, confidence, evidence, root cause. One root cause, one finding.
3. Pick each solution from patterns.md and reuse.md, and write a task spec for every confirmed finding (format below). A spec is complete when a coder needs nothing outside it.
4. Give each spec a risk tier and order the plan: enabling fixes (testability), Critical security, then severity; within an area, dead code before refactoring before performance.
Gate (approval): the user approves the plan. Audit mode stops here.

Severity: Critical (data loss or corruption, security hole, crash in a main flow); High (wrong result in a main flow, devices diverge, budget badly missed); Medium (edge case, missing error handling, structure that blocks testing); Low (naming, style, cleanup).

Phase 5: implementation
For each spec in order: write its tests (bug fixes: watch them fail), make the change, run the gate, commit with the spec's message, update the finding, RTM and STATUS.md. A coder who finds the spec wrong stops with "spec mismatch" instead of improvising. After each merge the orchestrator re-runs the gate on the work branch and has the map sections for the changed files updated.

Phase 6: verification
Run each level against its spec: unit; integration (contracts, several instances); system (cross-device scenarios, fault injection, load if budgets exist); acceptance (each requirement passed, failed or not verifiable here, in the RTM); security re-scan and regression tests; benchmarks against baseline and budgets. Failures become findings and go back to phase 4.

Phase 7: gates and report
Defaults unless the repo sets its own:
- All tests pass, and none flip across 3 runs (5 for multi-device suites).
- Coverage on code in scope: line 80%, branch 70%; changed lines 90%. Mutation score 60% on core logic.
- No new warnings, no unrecorded high or critical dependency vulnerabilities, no open Critical or High security findings.
- Budgets met or listed as risks; no benchmark slower than baseline beyond noise.
- Every requirement traces to a passing test or an open risk; every CHANGES entry is merged, rejected or superseded.
Write 06-quality-report.md (before/after table, fixed and open findings, risks, untested items) and give the user a short summary with the branch name.

## Task spec

The planner writes one per confirmed finding. It holds every decision, so the coder only executes.

```
### T-014 Drop duplicate reports on reconnect | F-012, REQ-007 | risk C | track code
Files: server/api/reports.ts (edit), server/db/migrations/20261115_idem.sql (new), server/api/reports.idem.test.ts (new)
Read: CODEMAP "server/api"; server/api/reports.ts:20-80
Solution: idempotent receiver (patterns.md); keep key and response 24 h; a repeat returns the stored response
Reuse: transaction helper in server/lib/db.ts; no new dependency
Interface: CHG-planner-7 (approved): optional header Idempotency-Key
Steps: 1 migration adds idempotency_keys(key primary key, response jsonb, created_at); 2 read the header in reports.ts:31; 3 store, or return the stored response
Tests: first call 201; same key 200 with the same body; same key with a different body 422; no key still accepted
Gate: scripts/vm-gate.sh server
Commit: fix(api): idempotent POST /reports (F-012, REQ-007)
Done when: gate passes; status entry in CHANGES.md
```

## Risk tiers

The gate is the check. A second check is added only where the gate can't see the risk.

| Tier | Typical change | Checks |
|---|---|---|
| A | tests, docs, renames inside a module, dead-code removal backed by tool evidence, formatting | gate only |
| B | bug fix or refactor inside one module | gate, and a reviewer reads the diff (no re-run: the gate runs again after merge) |
| C | interface or schema change, migration, security fix, concurrency, algorithm change, more than 300 changed lines | gate, reviewer, and the specialist's verification (security re-test, benchmark, contract tests) |

## Team

The main session is the orchestrator: it talks to the user, holds the gates, approves interface changes and merges, and in small runs also plans and summarizes. Agent prompts live in .claude/agents/; Claude Code reads that folder, and Cursor reads .cursor/agents/ copies made by scripts/make-cursor-agents.sh. Start agents as team.md describes.

| Agent | Model | Waves | Writes |
|---|---|---|---|
| vm-cartographer | sonnet | 0, after merges | CODEMAP.md |
| vm-requirements | sonnet | 1, 6 | requirements, RTM |
| vm-architect | opus | 1 to 3 | architecture, design, contracts, ADRs, rulings |
| vm-analyst (per area) | sonnet | 2 | findings with draft specs |
| vm-logs | sonnet | 2 | log signatures, findings |
| vm-security | opus | 2, 4, 6 | findings, security tests, verification |
| vm-data | sonnet | 2 | findings |
| vm-deadcode | sonnet | 2 | findings with removal evidence |
| vm-refactor | sonnet | 2 | findings with refactoring steps |
| vm-perf | sonnet | 2, 6 | budgets, benchmarks, findings, verification |
| vm-ux | sonnet | 2 | findings |
| vm-tester | sonnet | 0, 1, 4, 6 | tests, harness, results |
| vm-planner | opus | 2 to 5 | 04-findings, task specs, BOARD, OWNERSHIP, CONTEXT |
| vm-coder (per area) | sonnet | 3 to 5 | code in its own worktree |
| vm-reviewer | opus | 3 to 5 | reviews of tiers B and C |
| vm-summarizer | haiku | after each wave | DIGEST, STATUS, quality report |

Waves (agents in one wave run in parallel):
0. Setup: orchestrator, cartographer, tester (baseline).
1. Specify: requirements, architect, tester (multi-instance harness). Gate.
2. Analyze, read-only: architect (contracts), analysts, logs, security, data, deadcode, refactor, perf, ux, tester (scenarios and fault runs). Then the planner. Gate.
3. Contracts: the architect or one coder applies approved interface changes; reviewer.
4. Fixes: coders per area; security verifies security fixes; reviewers for tiers B and C.
5. Improvements: per area dead code, then refactoring, then performance; areas in parallel.
6. Verify: tester, security, perf, requirements.
7. Report: summarizer, then orchestrator.

Coordination in $SWARM (details in team.md): CONTEXT.md (facts and commands), OWNERSHIP.md (paths to owners), BOARD.md (tasks, claims, resources), CHANGES.md (append-only log of every api, schema, config, behavior, removal, security or perf change, with requests, questions and decisions), DIGEST.md (current state, under 80 lines). The planner, reviewers and summarizer record interface-affecting changes there; an agent that needs to change a shared interface proposes it there and waits for approval. Agents read DIGEST.md and newer CHANGES entries at task start and before they finish.

## Situations

| Situation | Do |
|---|---|
| No tests | Harness first as an enabling finding; characterization tests on risky flows |
| No docs | Infer requirements, mark them inferred, confirm at gate 1 |
| Docs and code disagree | A question for the user |
| Build fails | F-001; fix environment issues, ask for secrets or services |
| Services or credentials missing | Fakes, Testcontainers, recorded responses; list what stays untested |
| Hardware needed | Interface plus fake; host-side firmware tests; a hardware test list for the user |
| Monorepo | One area per package; root build files belong to the orchestrator |
| Generated or vendored code | Don't edit; change the generator input or propose an upgrade |
| Flaky tests | A finding each; fix the time, ordering or shared state; quarantine only with approval |
| Secrets found | Report the location only; the user rotates; history rewrite is their call |
| Tool unavailable | Next option in tracks.md; record the skipped check |
| Spec mismatch | Back to the planner; no improvised design |
| Gain within noise | Revert and record "no gain" |
| Context running out | Write the report and STATUS.md; a fresh agent resumes |
| No subagents | Solo with the same files; review tier C diffs in a separate pass |

## Finding format

```
### F-012 Reports duplicated after reconnect (High)
Track: multi-device | Confidence: confirmed | Found by: g1-analyst
Requirement: REQ-007 | Where: app/sync/SyncWorker.kt:88
Evidence: SyncWorkerTest.reconnectUploadsOnce fails; log signature S-03, 42 times
Root cause: retry resends the batch without an idempotency key
Draft: idempotent receiver plus client report IDs (patterns.md); specs T-014, T-021 | Status: open
```

## STATUS.md format

```
# V-model status
Mode: full | Tracks: all | Execution: team, 9 agents | Branch: vmodel/2026-11-15
Scope: app/android, server/api, web | Phase: 5, wave 4
Baseline: 212 tests, 3 failing, 2 flaky; line 54%, branch 41%; POST /reports p95 480 ms
Done: F-001, F-002, F-005 | Next: T-014 (g2-coder)
Waiting on user: REQ-011 conflict policy
Assumptions: Android 10+ only (minSdk 29) | Untestable here: BLE pairing (needs the sensor)
```
