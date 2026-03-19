# Context Optimizer

An AgentSkill that audits, scores, and optimizes AI agent bootstrap files using context engineering principles from Anthropic, OpenAI, and the Pantheon Book Model.

## What It Does

Bootstrap files (`SOUL.md`, `AGENTS.md`, `MEMORY.md`, `USER.md`, `TOOLS.md`, `IDENTITY.md`) load every agent turn. This skill:

1. **Audits** — Measures line counts, token estimates, freshness, and anti-patterns
2. **Scores** — Rates each file on 7 dimensions (Context Health Score, 0-100)
3. **Rewrites** — Applies index-not-encyclopedia pattern to minimize boot payload
4. **Maintains** — 7 Update Laws ensure files stay optimized over time

## Context Health Score (CHS)

| Dimension | Weight |
|-----------|--------|
| Token Efficiency | 20% |
| Index Pattern Compliance | 20% |
| Signal-to-Noise Ratio | 15% |
| Information Completeness | 15% |
| Separation of Concerns | 10% |
| Cross-File Consistency | 10% |
| Freshness & Maintenance | 10% |

**Grades:** A (90+), B (80-89), C (70-79), D (60-69), F (<60)

## Quick Start

### Audit only (no changes)
```bash
bash scripts/audit-bootstrap.sh /path/to/workspace
```

### JSON output
```bash
bash scripts/audit-bootstrap.sh --json /path/to/workspace
```

### Full optimization
Point your agent at `SKILL.md` and trigger with: "optimize bootstrap files" or "audit agent files" or "reduce context tokens"

## File Structure

```
SKILL.md                          # Main skill workflow (173 lines)
references/
  anthropic-principles.md         # Context engineering principles
  openai-principles.md            # Index pattern + harness engineering
  pantheon-book-model.md          # Book Model architecture
  audit-rubric.md                 # 7-dimension scoring rubric
  eval-framework.md               # Pass/fail thresholds + anti-patterns
  scoring-system.md               # CHS calculation method
  rewrite-patterns.md             # Before/after examples
  update-laws.md                   # 7 maintenance laws
scripts/
  audit-bootstrap.sh              # CLI audit tool (511 lines)
```

## Principles

- **Index, not encyclopedia** — Bootstrap files teach the agent where to look, not everything it needs to know
- **Progressive disclosure** — Detail lives in reference files loaded on demand
- **Separation of concerns** — Personality in SOUL, rules in AGENTS, state in MEMORY
- **Files as memory** — Repo artifacts are the system of record, not conversation history
- **Freshness metadata** — Every file shows when it was last verified

## Works With

Designed for [OpenClaw](https://github.com/openclaw/openclaw) agent workspaces but applicable to any LLM agent using markdown bootstrap files.

## License

MIT
