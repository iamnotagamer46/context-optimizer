# Pantheon Book Model

## Architecture

- Split memory into three access modes:
  - always loaded
  - loaded on demand
  - searchable
- Keep the always-loaded layer close to a small boot payload instead of the full repository.
- Use the bootstrap set as the opening pages of a book:
  - `SOUL.md`
  - `USER.md`
  - `AGENTS.md`
  - `INDEX.md`
  - `MEMORY.md`
- Put durable knowledge into chapters and semantic files that load only when needed.

## Boot Cost Rule

- Full context can be thousands of lines; the boot layer should be a small fraction of that.
- The reference model reports boot-cost reductions on the order of 97% when detail is moved out of always-loaded files.
- Optimize for minimal recurring cost per turn, not for maximal preload convenience.

## Chapter Design

- Keep chapters under about 200 lines.
- Split or archive chapters that keep growing.
- Use chapters for curated domain knowledge, not append-only session noise.
- Keep chapter names and headings specific enough for fast retrieval.

## Memory Flow

- Treat daily logs as raw material, not as the final system of record.
- Promote stable insights from logs into refined chapter or semantic files.
- Keep append-only logs separate from curated references.
- Use sleep/wake handoffs so a later agent can resume work without replaying the entire conversation.

## 3-Layer Compaction Defense

- Save milestones so progress survives context loss.
- Use recovery scripts or recovery artifacts so an agent can restore execution context quickly.
- Treat files themselves as durable memory, not just as outputs.

## Health Metrics

- Track staleness.
- Track size velocity.
- Track orphan entities.
- Track contradictions.
- Track cross-fleet divergence.
- Track graph density.
- Track duplicate headings.
- Track chapter coupling.

## Bootstrap Rewrite Implications

- Keep always-loaded files short and role-pure.
- Move detailed operational knowledge into chapters or semantic files.
- Preserve searchability after every move.
- Prefer a clean table of contents plus retrievable chapters over a bloated bootstrap pack.
