# Team operations

## Starting agents

- Claude Code: the orchestrator (the main session that loaded this skill) starts subagents by name, such as vm-analyst, each with a brief. Several started in one message run in parallel. Writers get their own worktree: use the tool's worktree isolation if it offers one, otherwise `git worktree add ../wt-<agent-id> -b vmodel/<date>/<agent-id>`. Agent teams (a shared task list and messaging) are optional and experimental; the files below work without them.
- Cursor: run `bash $SKILL/scripts/make-cursor-agents.sh <repo>` once; start agents from the Agents Window or with /multitask; writers use worktrees.
- No subagent support: solo, with the same files and the roles in sequence.

## Ownership

OWNERSHIP.md maps path globs to exactly one owner. Area coders own their area; the architect owns contracts and schemas; the orchestrator owns root build files, lockfiles and CI config. Specialists change area code only through a claim on BOARD.md for one task.

```
| Paths                                | Owner        | Notes                         |
| app/android/**                       | g1 (android) |                               |
| server/**                            | g2 (server)  |                               |
| contracts/**, proto/**, openapi.yaml | architect    | changes need an approved CHG  |
| *.lock, root build files, .github/** | orchestrator |                               |
```

## Parallel rules

- Read-only agents run side by side, limited by the machine; emulators and databases are heavy.
- One writer per file at a time through ownership and claims; one worktree and branch per writer; at most 4 writers.
- Tasks stay under about 300 changed lines.
- Each agent gets its own ports, emulator serials and database, listed under Resources on BOARD.md.

## Coordination files

All in $SWARM, one absolute path for every worktree. Each file has one writer, except CHANGES.md.

| File | Writer | Content |
|---|---|---|
| CONTEXT.md | planner | facts every agent needs |
| OWNERSHIP.md | planner | paths to owners |
| BOARD.md | planner | tasks, status, dependencies, claims, branches, resources |
| CHANGES.md | everyone, append only | changes others must consider, plus requests, questions, decisions |
| DIGEST.md | summarizer | current state, under 80 lines |
| findings/<agent-id>.md | that agent | findings with draft specs |
| reports/<agent-id>.md | that agent | task report |
| reviews/<task-id>.md | the reviewer | verdict |
| logs/, bench/ | logs, tester, perf | redacted logs, signature tables, benchmark results |

## CHANGES.md

Types: api, schema, config, behavior, removal, security, perf, map (code map correction), request, question, decision, status, digest.

Who writes: coders and specialists propose before they change anything another group uses; the planner records planned changes and ownership decisions; reviewers record interface changes they find in a diff without an entry (marked unflagged) and block the merge; the architect rules on api and schema proposals; the orchestrator approves or rejects; the summarizer adds digest markers.

How: append only, one write per entry, for example `cat >> "$SWARM/CHANGES.md" <<'EOF'` then the entry then `EOF` (PowerShell: Add-Content). Never edit or delete an entry; a status change is a new entry with the same ID. IDs are CHG-<agent-id>-<n>.

```
## CHG-g2-coder-3 | api | proposed | 2026-11-15T19:40Z
From: g2-coder (server) | Task: T-014 | Finding: F-012
Affects: POST /reports; g1 SyncClient, g3 ReportForm
Change: optional header Idempotency-Key (UUID); a repeat returns the stored response
Evidence: server/api/reports.ts:41; test reports.idem.test.ts
Compatibility: additive; requests without the header still accepted
Action for others: g1 and g3 send the header (T-021, T-022)
Needs: architect ruling, orchestrator approval, acks from g1 and g3

## CHG-g2-coder-3 decision | approved | 2026-11-15T19:52Z | orchestrator | additive, wave 3
## CHG-g2-coder-3 ack | 2026-11-15T20:05Z | g1-coder | in T-021
## CHG-g2-coder-3 status | merged | 2026-11-15T21:10Z | orchestrator | 4f2a9c1
```

Rules: implement shared changes only after approval, and breaking ones also need the user; prefer additive and versioned changes; read DIGEST.md and every entry after the last digest marker at task start, before each commit and whenever a test fails in code that talks to another group; ack or question entries that affect your task.

## DIGEST.md

```
# Digest up to CHG-planner-31 | wave 4
In effect: approved or merged changes, one line each with ID
Waiting: proposals missing approval or acks, and who blocks
Blocked: task, reason, owner
Decisions since last digest:
Conflicts: two agents on one interface or file
Metrics: tests passing, coverage, open findings by severity (copied from reports)
Next: what the planner scheduled
```
Every line traces to an entry ID or a report. After writing it, the summarizer appends `## DIGEST up to <last ID> | <time>` to CHANGES.md.

## CONTEXT.md

Project summary; targets, languages and frameworks with versions from the lockfiles; a pointer to CODEMAP.md and OWNERSHIP.md; commands with run times (install, build per target, lint, type check, tests per level, coverage, scripts/vm-gate.sh per area, start each runtime role, start N instances); environment (OS, tool versions, emulator images, what is unavailable); conventions (style, commit format, branch names, test names); glossary; the ask-first list.

## BOARD.md

```
| Task  | Findings | Owner    | Status      | Depends on | Tier | Claims                 | Branch                     |
| T-014 | F-012    | g2-coder | in progress | T-009      | C    | server/api/reports.ts  | vmodel/2026-11-15/g2-coder |
| T-021 | F-012    | g1-coder | ready       | T-014      | B    | app/sync/SyncClient.kt | vmodel/2026-11-15/g1-coder |

| Agent    | Ports     | Emulators                    | Database |
| g1-coder | 8101-8109 | emulator-5554                | vm_g1    |
| tester   | 8201-8209 | emulator-5556, emulator-5558 | vm_test  |
```
Statuses: open, ready (spec complete), in progress, review, merged, blocked. Agents report status through CHANGES.md; only the planner edits the board.

## Brief template

Under 40 lines. Agents start without this conversation; the brief and the files it names are all they know.

```
You are <agent-id>, <agent name> for <area or track> in a V-model run.
SKILL=<absolute path>  SWARM=<absolute path>  REPO=<absolute path>
Worktree: <path> on branch <branch> (or: read-only)
Read first: $SWARM/CONTEXT.md, $SWARM/DIGEST.md, CHANGES.md after the last digest marker, CODEMAP section <name>.
Goal: <one sentence>
Tasks: <IDs with one line each, or the full task spec>
Write only: <globs>. Never edit: <shared files>.
Resources: <ports, emulator serials, database>
Ask-first items that apply: <list>
Done when: <criteria>. Output: $SWARM/reports/<agent-id>.md (template in team.md), reply of at most 10 lines.
```

## Report template

At most 25 lines, written as you go so an interrupted agent leaves its progress.

```
# <agent-id> | <tasks> | done, partial or blocked
Commits: <hash> <message>
Gate: <the GATE PASS or GATE FAIL line, copied>
Findings: <ID> | severity | confidence | evidence
Changes: <CHG IDs proposed, acked or affected>
Questions and blockers:
Deviations from the spec:
```

## Reviews and merging

- Tier B and C diffs get vm-reviewer, preferably not from the same area. The reviewer reads the diff against the spec and doesn't re-run the gate, which runs again after merge.
- Tier C also needs the specialist's verification: security re-test, benchmark or contract tests.
- Merge order: contracts, then producers (servers, libraries), then consumers (clients). Run the gate on the work branch after each merge. The orchestrator resolves mechanical conflicts; semantic ones go back to the owner with a question entry. Remove merged worktrees; the cartographer updates the map sections for the changed files.

## Failures

- Spec mismatch: the coder stops; the planner fixes the spec.
- The same step fails twice: stop and escalate.
- An agent dies: inspect its branch and partial report before reassigning the task.
- Agents disagree: the orchestrator decides from the evidence and records a decision entry.
- Context running out: write the report and STATUS.md first; a fresh agent resumes from them.

## Token budget

- Briefs under 40 lines, replies under 10, reports under 25, DIGEST under 80.
- Agents read CONTEXT.md, DIGEST.md, their map section and the files in their spec, and nothing else unless the spec is wrong.
- Tool output goes to files; only summaries and failure tails enter the context.
- The orchestrator reads DIGEST.md and report headers, not raw findings or logs.
- Strong models (opus) plan, design, secure and review; sonnet analyzes and codes; haiku summarizes.
