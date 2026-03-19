# OpenAI Harness Principles

## Purpose

Use these rules to keep agent repositories legible to the harness and cheap to load every turn.

## Index Pattern

- Treat `AGENTS.md` and other bootstrap files as a table of contents, not a knowledge dump.
- Keep the entry layer short enough that it does not crowd out the actual task.
- Point to the system of record in repo files instead of duplicating content in bootstrap files.
- Make the next file obvious. Progressive disclosure only works when retrieval paths are explicit.

## Repository As System Of Record

- Put durable knowledge in the repository, not in chat history or unlogged decisions.
- Keep facts in stable files with stable paths so agents can rehydrate context across sessions.
- Prefer boring, legible structures over clever layouts that make retrieval harder.
- Enforce quality mechanically when possible through scripts, linters, or repeatable checks.

## State Management

- Separate current state from durable reference material.
- Keep active-state files slim so an agent can reorient quickly after a fresh start.
- Store plans, design decisions, quality grades, and architecture notes in dedicated files rather than mixed into bootstrap context.
- Preserve verification status so the harness can tell what is fresh versus speculative.

## Long-Running Harness Behavior

- Expect work to span many sessions. Design bootstrap files for rapid re-entry.
- Optimize the environment for agent legibility, not just human readability.
- Create artifacts that let later runs determine what happened, what is current, and where to continue.
- Favor small entry points plus file reads over giant instructions that try to preload the whole repository.

## Practical Rewrite Rules

- Cut duplicated policy from bootstrap files.
- Replace inline detail with explicit links to `docs/`, `memory/procedural/`, `memory/semantic/`, or `memory/chapters/`.
- Use freshness markers to prevent stale instructions from silently winning.
- Preserve enough context to act immediately, but move everything else behind stable references.
