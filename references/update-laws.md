# Update Laws

Apply these checks every time the skill runs.

## Priority Order

1. Validate pointers first.
2. Move or rewrite content second.
3. Refresh `Last verified` dates last.

## Laws

1. Freshness sweep
   Command: `for f in SOUL.md AGENTS.md MEMORY.md USER.md TOOLS.md IDENTITY.md; do ...; done`
   Action: update `Last verified: YYYY-MM-DD` on every touched bootstrap file.
2. Reference file sync
   Check: if content moved into a reference file, confirm the target exists and is not older than 14 days.
   Action: refresh stale targets before closing the run.
3. Pointer validation
   Command: `rg -n '→|See:|\\[[^]]+\\]\\([^)]+\\)' SOUL.md AGENTS.md MEMORY.md USER.md TOOLS.md IDENTITY.md`
   Action: verify each referenced path exists; flag broken pointers and fix them before scoring.
4. Cross-file dedup check
   Command: compare bootstrap files for repeated facts or copied rule text.
   Action: keep one source of truth and replace duplicates with pointers.
5. Downstream update cascade
   Check: if content moved from one bootstrap file to a reference, inspect other bootstrap files for links or summaries that point at the old location.
   Action: update those pointers in the same run.
6. Memory tier consistency
   Check: `MEMORY.md` tier table must match what exists in `memory/procedural/`, `memory/semantic/`, and `memory/chapters/`.
   Action: add missing tiers, remove stale ones, and fix labels that no longer match repo structure.
7. Commit checkpoint
   Command: if `git rev-parse --is-inside-work-tree` succeeds, stage and commit.
   Message: `chore: context-optimizer run — CHS {before}→{after}`

## Violation Handling

- Broken pointer: fix the path or restore the missing file before any scoring.
- Duplicate fact: choose one source file, delete repeats, add a pointer where needed.
- Stale reference: refresh the reference content and stamp the new date.
- Oversized reference target: split it once it exceeds 200 lines; keep an index file or add sibling references.
- Missing freshness stamp: add it after content changes are complete.

## Edge Cases

- If a moved block would push a reference file over 200 lines, split by topic, not by arbitrary size.
- If the workspace is not a git repo, skip the commit checkpoint and note that in the report.
- If a file is intentionally deleted, remove all incoming pointers to it in the same run.

Last verified: 2026-03-19
