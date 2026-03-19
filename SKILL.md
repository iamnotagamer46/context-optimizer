---
name: context-optimizer
description: Optimize bootstrap files, reduce context tokens, audit agent files, rewrite SOUL.md/AGENTS.md/MEMORY.md, apply context engineering principles, reduce boot payload, and improve index pattern optimization for OpenClaw agent workspaces.
---

# Context Optimizer

## Quick Start

Use this skill to audit and rewrite bootstrap files that load every agent turn: `SOUL.md`, `AGENTS.md`, `MEMORY.md`, `USER.md`, `TOOLS.md`, and `IDENTITY.md`.
Treat bootstrap context as scarce working memory. Keep only the highest-signal instructions in always-loaded files and move detail into stable reference files.
Start with an audit, plan the cuts, rewrite by file type, then score the result before handing it off.

## When To Read References

- Read [references/anthropic-principles.md](references/anthropic-principles.md) when deciding what to cut, compress, or move.
- Read [references/openai-principles.md](references/openai-principles.md) when enforcing the index pattern and long-running harness behavior.
- Read [references/pantheon-book-model.md](references/pantheon-book-model.md) when deciding what belongs in always-loaded files versus chapters or semantic memory.
- Read [references/audit-rubric.md](references/audit-rubric.md) before scoring or comparing rewrite options.
- Read [references/eval-framework.md](references/eval-framework.md) when checking pass/fail thresholds, file limits, and anti-patterns.
- Read [references/rewrite-patterns.md](references/rewrite-patterns.md) when drafting concrete edits for each bootstrap file.
- Read [references/scoring-system.md](references/scoring-system.md) when calculating CHS and reporting before/after deltas.
- Read [references/update-laws.md](references/update-laws.md) when validating pointers, freshness, and maintenance follow-through.
- Run [scripts/audit-bootstrap.sh](scripts/audit-bootstrap.sh) before and after edits to measure payload, freshness, and anti-patterns.

## The Principles

- Treat the context window as a shared resource. Spend tokens only on content that changes behavior on every turn.
- Optimize for the smallest high-signal token set that still preserves correct behavior.
- Put the most important instructions earliest. Early tokens get more attention than late tokens.
- Prefer index files over encyclopedias. Bootstrap files should teach the agent where to look next, not preload every detail.
- Use progressive disclosure. Keep the boot payload small and move durable detail into referenced files that the agent can read on demand.
- Separate state from reference material. Keep current state slim and relocate durable knowledge into semantic or chapter files.
- Keep personality distinct from operations. Do not mix voice, workflow, and project state in the same file.
- Preserve legibility. If the agent cannot find a fact in the repo with a stable path, the fact is effectively unavailable.
- Maintain freshness metadata. Every bootstrap file should show when it was last verified.
- Favor files as memory over conversation history. Use repo artifacts, not prior turns, as the durable system of record.

## Workflow

1. **Audit**: locate `SOUL.md`, `AGENTS.md`, `MEMORY.md`, `USER.md`, `TOOLS.md`, and `IDENTITY.md`; run `scripts/audit-bootstrap.sh [workspace]`; capture the preliminary size-based CHS and anti-pattern flags.
2. **Plan**: read the bootstrap files, classify lines as keep, move, delete, duplicate, or stale, and rank issues by CHS impact.
3. **Execute**: rewrite one file type at a time, create reference files before removing inline detail, and keep all pointers explicit and stable.
4. **Verify**: re-run the audit, then perform manual or LLM scoring using the CHS rubric to confirm payload reduction without losing access paths.
5. **Report**: show before/after CHS, per-file deltas, unresolved issues, and any remaining files over threshold.

## Rewrite Rules Per File Type

### SOUL.md

- Keep personality, tone, posture, and working style only.
- Remove process, operating rules, tool guidance, escalation logic, routing, and project state.
- Remove any line that points to a procedure or memory workflow unless it directly defines voice.
- Keep this file short. Target `<= 30` lines.
- End with `Last verified`.

### AGENTS.md

- Use this file as the operating index, not the full manual.
- Keep the minimum set of top-level rules that must shape every turn.
- Compress long procedures into short labels with pointers to procedural docs.
- Keep routing tables, boot sequence, and allowed direct actions only if they change behavior on every turn.
- Move detailed checklists, QA rules, reporting formats, and edge-case handling behind explicit links.
- Target `<= 100` lines.

### MEMORY.md

- Keep only the slim state index: active work, memory tiers, critical constraints, and stable pointers.
- Move project details, infrastructure notes, integration specifics, and domain references into `memory/semantic/` or chapter files.
- Avoid mixing current state with long-form explanations.
- Treat this file as a map, not a dump.
- Target `<= 50` lines.

### USER.md

- Keep behavioral observations that improve interaction quality.
- Remove project state, current tasks, tool instructions, and environment details.
- Focus on how the human decides, communicates, verifies, and reacts to failure.
- Keep frustration triggers and quality expectations if they consistently shape agent behavior.
- Target `<= 40` lines.

### TOOLS.md

- Keep environment-specific facts only: binaries, shell quirks, host constraints, and local gotchas.
- Remove duplicated rules that belong in `AGENTS.md` or coding guides.
- Remove general process instructions unless they depend on this exact environment.
- Prefer crisp usage notes over long tutorials.
- Target `<= 35` lines.

### IDENTITY.md

- Keep schema-only metadata if the harness truly loads and uses it.
- Delete the file if it duplicates `SOUL.md` or `AGENTS.md` without adding unique machine-consumed value.
- If retained, keep it minimal: name, model, avatar, or other required identity fields only.
- Target `<= 10` lines.

## Progressive Disclosure Pattern

- Keep bootstrap files responsible for orientation, not exhaustiveness.
- Move detailed procedures into `memory/procedural/`.
- Move durable facts, infrastructure notes, and project references into `memory/semantic/`.
- Move curated domain knowledge into `memory/chapters/` and keep chapters under about 200 lines.
- Use explicit pointers with stable paths so the agent can load detail just in time.
- Preserve retrieval quality when moving detail:
  - keep headings descriptive
  - keep one concept per file where practical
  - avoid circular reference chains
  - avoid requiring multi-hop scavenger hunts to recover critical facts
- Prefer this shape:
  - bootstrap file says what matters now
  - reference file says how or why
  - searchable memory helps recover the rest

## QA Rubric

Score every file on:

1. Token Efficiency
2. Index Pattern Compliance
3. Signal-to-Noise Ratio
4. Information Completeness
5. Actionability
6. Cross-File Consistency
7. Freshness Metadata

Use [references/audit-rubric.md](references/audit-rubric.md) for full scoring guidance, range definitions, and red flags.
Do not approve a rewrite that cuts tokens by deleting necessary access paths. A smaller file that loses retrieval coverage is a failed optimization.

## Evaluation & Scoring

Use `Context Health Score (CHS)` to measure whether the bootstrap set is actually better, not just shorter. The audit script gives a preliminary size-based CHS; full CHS combines size, index compliance, signal, completeness, separation, consistency, and freshness. Target `CHS >= 80` for any optimized workspace.
See [references/scoring-system.md](references/scoring-system.md) for the full rubric and weighted formula.
See [references/eval-framework.md](references/eval-framework.md) for per-file pass/fail criteria and anti-pattern checks.
Evaluation flow: audit -> score -> rewrite -> re-score -> report delta.

## Update Laws

- Run a freshness sweep on every touched bootstrap file and update `Last verified: YYYY-MM-DD`.
- When moving detail into a reference file, verify the target exists and is not stale.
- After each rewrite, validate every `->`, `See:`, and markdown link pointer target.
- Scan bootstrap files for duplicate facts and collapse them to a single source of truth.
- Update downstream pointers when content moves to a new reference location.
- Verify `MEMORY.md` still matches actual `memory/procedural/`, `memory/semantic/`, and `memory/chapters/` tiers.
- If the workspace is a git repo, stage and commit with `chore: context-optimizer run — CHS {before}→{after}`.
- Use [references/update-laws.md](references/update-laws.md) for the detailed checks, commands, and edge cases.

## Maintenance Schedule

- Run the audit monthly or after major project changes.
- Set a cron for audit-only runs with `bash scripts/audit-bootstrap.sh --json [workspace]`.
- If CHS trends below `70` for two consecutive runs, make optimization mandatory.
- Re-run after major bootstrap rewrites, memory tier changes, or large new reference files.
- Treat stale `Last verified` dates as maintenance debt, not cosmetic drift.

## Common Anti-Patterns

- Packing procedures into `AGENTS.md` instead of indexing them.
- Packing infrastructure or project detail into `MEMORY.md` instead of pointing to semantic files.
- Packing tool policy into `TOOLS.md` that already exists elsewhere.
- Mixing personality with operations in `SOUL.md`.
- Mixing user behavior with project state in `USER.md`.
- Keeping `IDENTITY.md` when it only repeats facts already present in other bootstrap files.
- Leaving stale facts inline without `Last verified`.
- Repeating the same constraint across multiple bootstrap files, then letting them drift.
- Moving detail out of bootstrap files without leaving a stable pointer behind.
- Optimizing for line count alone while making retrieval harder.

## Execution Notes

- Keep `SKILL.md` as the workflow and navigation layer.
- Load references only when the current rewrite decision needs them.
- Prefer editing or creating supporting reference files before shrinking bootstrap content that depends on them.
- Use the audit script to create a before/after record for the handoff.
