# Evaluation Framework

## File Criteria

| File | Max Lines | Max Tokens | Must Not Contain | Must Contain |
|---|---:|---:|---|---|
| `SOUL.md` | 35 | 500 | operational procedures, process steps, tool instructions, `must`, `always`, `never`, `protocol`, `workflow` | personality voice, communication style, constraints |
| `AGENTS.md` | 100 | 1500 | full rule text, project-specific detail | rule index with file pointers, delegation matrix, boot sequence |
| `MEMORY.md` | 50 | 750 | full architecture writeups, code blocks, multi-line configs | `memory/semantic/` pointers, active constraints, system tier table |
| `USER.md` | 40 | 600 | project state, task lists, URLs, repo paths, version numbers | name, timezone, preferences, communication style |
| `TOOLS.md` | 35 | 500 | duplicated docs, coding agent detail | environment-specific notes only |
| `IDENTITY.md` | 10 | 150 | paragraphs, explanations | name, role, model, team schema fields only |

Pass if the file stays within both size limits, contains its required content, avoids its forbidden content, and ends with `Last verified: YYYY-MM-DD`.
Fail if any size cap is exceeded, role purity breaks, or freshness metadata is missing or stale.

## Anti-Pattern Checks

1. Operational bleed in `SOUL.md`
   `grep -Ei 'must|always|never|rule|protocol|workflow|step 1' SOUL.md`
2. Project state in `USER.md`
   `grep -En 'https?://|/root/|/home/|v[0-9]+\.[0-9]+|deploy|deployment' USER.md`
3. Encyclopedia `MEMORY.md`
   `grep -En '```|^[[:space:]]{2,}[A-Za-z0-9_.-]+:|architecture|service map|topology' MEMORY.md`
4. Duplicate information across bootstrap files
   Detect repeated facts in 2+ files; collapse to one source file and point to it.
5. Stale freshness
   `Last verified` older than 14 days fails.
6. Missing pointers
   Any rule or detailed block longer than 3 lines must include `See:` or an explicit file link.
7. Large inline tables
   Tables over 5 data rows belong in a reference file, not a bootstrap file.

## Improvement Targets

- Total boot payload under 300 lines and under 4500 estimated tokens.
- Every line is actionable or a pointer.
- Zero duplicated facts across bootstrap files.
- 100% of detail longer than 3 lines has a reference pointer.
- All bootstrap files have `Last verified` within 14 days.

## Pass/Fail Reading Guide

- `SOUL.md` passes when it sounds like a person, not a playbook.
- `AGENTS.md` passes when it indexes rules and destinations instead of inlining them.
- `MEMORY.md` passes when it is a map of memory tiers and current constraints, not a second wiki.
- `USER.md` passes when it improves interaction quality without carrying project state.
- `TOOLS.md` passes when every line depends on this exact environment.
- `IDENTITY.md` passes when it is pure schema or is deleted because the harness does not need it.

## Review Sequence

1. Run the audit script for raw metrics and anti-pattern flags.
2. Read each bootstrap file and compare it against its lane above.
3. Mark every failing line as oversize, wrong-file, duplicate, stale, or missing-pointer.
4. Rewrite by impact: remove duplication first, then move detail to references, then trim wording.
5. Re-audit and confirm the file now passes its own threshold, not just the total payload target.

Last verified: 2026-03-19
