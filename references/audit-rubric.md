# Audit Rubric

## Scoring Method

- Score each dimension from `0` to `100`.
- Average the seven dimensions for the file score.
- Average file scores for the workspace score.
- Record both the number and the reason. A score without rationale is not useful.

## Score Bands

- `90-100`: strong, lean, and reliable; the file behaves like a clean bootstrap index.
- `70-89`: good but still carrying some avoidable detail, ambiguity, or drift risk.
- `40-69`: mixed-quality bootstrap file; wrong content types still load every turn.
- `0-39`: severe mismatch; the file is mostly overhead, stale, or structurally wrong.

## 1. Token Efficiency

- Measure how much recurring token cost the file imposes relative to its value.
- High score: nearly every line changes behavior or protects retrieval quality.
- Low score: long explanations, duplicated policy, stale examples, or decorative prose.
- Red flags: repeated rules across files, line-heavy tables with low behavioral value, paragraphs that can become pointers.

## 2. Index Pattern Compliance

- Measure whether the file acts as a map to deeper references instead of an encyclopedia.
- High score: core rules plus stable pointers to detail.
- Low score: inline procedures, mixed domains, hidden reference paths, or unclear next reads.
- Red flags: giant bootstrap files, multi-hop pointer chains, missing destination files.

## 3. Signal-to-Noise Ratio

- Measure how much of the file is actionable signal versus commentary, framing, or filler.
- High score: terse, direct, behavior-shaping content.
- Low score: throat-clearing, repeated warnings, excessive tone-setting, or irrelevant context.
- Red flags: rhetorical flourishes, duplicated examples, personality text that restates rules.

## 4. Information Completeness

- Measure whether the rewrite preserves access to everything materially needed.
- High score: moved detail still exists and remains easy to retrieve.
- Low score: optimization deletes required facts, procedures, or recovery paths.
- Red flags: removed detail without replacement, missing procedural references, broken links.

## 5. Actionability

- Measure whether the file helps an agent decide what to do next.
- High score: clear constraints, obvious next files, explicit execution guidance.
- Low score: vague aspirations, implied workflows, or content that describes without steering.
- Red flags: “be careful” language without an instruction, broad values without operational effect.

## 6. Cross-File Consistency

- Measure whether bootstrap files agree on roles, rules, and pointers.
- High score: no drift, no contradictory rules, no duplicate ownership.
- Low score: conflicting limits, redundant policy, or multiple files claiming the same purpose.
- Red flags: `IDENTITY.md` repeating `SOUL.md`, `TOOLS.md` repeating `AGENTS.md`, stale limits.

## 7. Freshness Metadata

- Measure whether the file advertises and supports freshness.
- High score: explicit `Last verified` metadata and visible maintenance discipline.
- Low score: undated operational facts or unverifiable status claims.
- Red flags: no date, old date on rapidly changing environment notes, version numbers without verification.

## Known Red Flags From The 2026-03-19 Rewrite

- Operational language left in `SOUL.md`.
- `IDENTITY.md` retained despite duplication concerns.
- Missing deletion of obsolete bootstrap content after moving detail elsewhere.
- Brittle operational facts left inline without a clearer reference owner.
- QA score mismatch across planning and final QA artifacts; treat disputed historical scores as a documentation issue, not as proof of quality.
