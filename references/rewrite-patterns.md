# Rewrite Patterns

## How To Use These Examples

- Treat these as patterns, not templates.
- Reuse the structure and the reasoning.
- Adapt the exact cuts to the target workspace.

## AGENTS.md

### Before

- `283` lines.
- Mixed top-level rules, routing, reporting instructions, verification policy, overnight process, and detailed operating guidance in one always-loaded file.

### After

- `73` lines.
- Kept: core rules, routing table, allowed direct actions, boot sequence, and an index to `memory/procedural/*`, `docs/topic-routing.md`, and `memory/semantic/coding-agents.md`.
- Moved: completion rules, progress reporting, overnight protocol, spawn details, and QA workflow into procedural references.

### Why It Works

- Preserve behavior-shaping constraints.
- Replace procedural bulk with stable pointers.
- Turn the file into an operating index instead of an encyclopedia.

### Principle

- Index pattern.
- Progressive disclosure.
- Minimal viable bootstrap set.

## MEMORY.md

### Before

- `107` lines.
- Mixed active project state, infrastructure setup, proxy notes, webhook detail, coding-agent setup, and platform constraints in one file.

### After

- `45` lines.
- Kept: memory tiers, active project pointer, architecture summary, infrastructure index, and critical recurring constraints.
- Moved: durable implementation detail into `memory/semantic/*`.

### Why It Works

- Preserve re-entry context while removing durable reference bulk from the boot path.
- Make the file a map to memory, not a second knowledge base.

### Principle

- Slim state index.
- Files as memory.
- State separated from reference material.

## SOUL.md

### Before

- `77` lines in the original rewrite target.
- Mixed personality with operational identity and process behavior.

### After

- `21` lines in the local rewrite result.
- Kept: tone, posture, bluntness, quality standards.
- Should have removed: process cues like “same mistake twice” references and any operational guidance.

### Why The Intended Change Works

- Personality steers voice cheaply when it stays role-pure.
- Operational lines dilute the file and belong elsewhere.

### Principle

- Personality only.
- Early-token attention budget.

## USER.md

### Before

- `43` lines with more mixed user profile detail.

### After

- `30` lines.
- Kept: behavior, values, frustration triggers, communication style, verification bias.
- Removed: project state and operational detail.

### Why It Works

- Bias interaction quality without paying recurring cost for task-specific or ephemeral state.

### Principle

- High-signal behavioral context only.

## TOOLS.md

### Before

- `66` lines.
- Mixed environment notes with broader process guidance and duplicated operational rules.

### After

- `28` lines.
- Kept: binaries, search commands, shell quirks, host constraints, VPS gotchas.
- Removed: rules that belong in `AGENTS.md` or procedural docs.

### Why It Works

- Keep only what depends on the current environment and cannot be inferred elsewhere.

### Principle

- Environment-specific bootstrap only.
- Avoid duplicated policy.

## IDENTITY.md

### Before

- `13` lines.
- Carried sparse identity metadata while overlapping with `SOUL.md` and `AGENTS.md`.

### After

- `8` lines in the local rewrite result, though the stronger pattern was deletion if the harness did not require it.

### Why It Works When Deleted Or Minimized

- Redundant identity files add recurring token cost without adding actionability.
- If the harness requires identity metadata, keep only strict schema fields.

### Principle

- Remove redundant bootstrap files.
- Keep schema-only fields if required.

## Results To Cite Carefully

- Local rewrite counts: `586 -> 205` total lines.
- Claimed savings: about `4,500` tokens per turn.
- Historical QA reporting is inconsistent in the workspace artifacts: one source cites `83%`, while the later QA document scores the current set at `74%`.
- When documenting prior results, call out the discrepancy instead of normalizing it away.
