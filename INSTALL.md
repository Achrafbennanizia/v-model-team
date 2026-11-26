# V-model engineering team for Claude Code and Cursor

## Contents

```
plugins/v-model-team/skills/v-model-engineering/   the skill: SKILL.md (workflow), references/, scripts/
plugins/v-model-team/agents/vm-*.md   16 agents for Claude Code
.cursor/agents/vm-*.md                the same agents for Cursor (model: inherit)
.cursor/rules/vm-*.mdc                7 Cursor rules: core (always on), data, tests, security, ui (by file type), concurrency, team (on demand)
CLAUDE.snippet.md                     5 lines to add to the repo's CLAUDE.md
install.sh                            copies everything into a repo without overwriting existing files
```

## Install into a repo

```
bash install.sh /path/to/repo
cat CLAUDE.snippet.md >> /path/to/repo/CLAUDE.md
```

Cursor reads .claude/skills/ and .cursor/agents/ too, so one install serves both tools.

## Install for all your projects (Claude Code)

```
mkdir -p ~/.claude/skills ~/.claude/agents
cp -R plugins/v-model-team/skills/v-model-engineering ~/.claude/skills/
cp plugins/v-model-team/agents/vm-*.md ~/.claude/agents/
bash ~/.claude/skills/v-model-engineering/scripts/make-cursor-agents.sh ~   # Cursor copies in ~/.cursor/agents
```

Cursor rules stay per repo (.cursor/rules/).

## Use

- Claude Code: `/v-model-engineering audit, scope server/` or "run the v-model pass in team mode on app/ and server/".
- Cursor: ask the agent to use the v-model-engineering skill; agents are available as /vm-analyst and so on.
- After editing an agent in .claude/agents/, re-run scripts/make-cursor-agents.sh for Cursor.

The first run creates docs/vmodel/ (map, requirements, findings, reports) and scripts/vm-gate.sh on a vmodel/<date> branch. docs/vmodel/swarm/ stays out of git.

## As a Claude Code plugin

```
/plugin marketplace add Achrafbennanizia/v-model-team
/plugin install v-model-team@v-model-team
```
