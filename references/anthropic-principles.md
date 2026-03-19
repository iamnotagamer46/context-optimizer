# Anthropic Principles

## Purpose

Use these rules to decide what belongs in always-loaded bootstrap files and what belongs in on-demand references.

## Core Rules

- Treat context as a finite shared resource with diminishing returns.
- Optimize for the smallest set of tokens that still produces the intended behavior.
- Assume attention is scarce. Put the highest-value instructions early and cut low-value tail content.
- Write clear, direct instructions at the right altitude: specific enough to steer behavior, not so rigid that the file becomes brittle.
- Prefer a minimal viable tool and file surface. Ambiguity in where to look wastes tokens and attention.
- Use runtime retrieval instead of preloading exhaustive detail whenever the task allows it.
- Use a hybrid model when needed: preload core orientation, retrieve specifics just in time.

## Progressive Disclosure

- Keep the always-loaded layer small and stable.
- Put durable detail in reference files that can be read on demand.
- Use explicit headings and stable paths so the agent can find the next document without guesswork.
- Avoid loading giant instruction blocks that try to cover every case up front.

## Long-Running Agent Implications

- Do not rely on conversation history as the main memory system.
- Leave durable artifacts in files that later sessions can read quickly.
- Preserve continuity with compact notes, progress files, and clear state markers.
- Favor incremental progress over one-shot completion attempts.
- Leave the environment in a clean, resumable state after each session.
- Verify before claiming completion. Agents over-report success when verification paths are vague.

## Prompting Implications

- Assume the model is competent. Do not over-explain basics it already knows.
- Externalize intent clearly. Write what the model needs to do, what matters most, and how success is judged.
- Iterate against failure modes instead of front-loading every possible instruction.
- Prefer concise structure over clever phrasing. Clear sections beat ornamental prose.

## Bootstrap File Guidance

- Put personality in `SOUL.md`, not operations.
- Put core operating constraints in `AGENTS.md`, not full procedures.
- Put current-state orientation in `MEMORY.md`, not durable domain detail.
- Put human behavior notes in `USER.md`, not project state.
- Put environment-specific facts in `TOOLS.md`, not general policy.
- Remove or minimize `IDENTITY.md` unless the harness consumes it directly.
