# Scoring System

## Context Health Score

`Context Health Score (CHS)` is a `0-100` weighted score for the full bootstrap set.
Use it to compare before and after states, prioritize rewrites, and decide whether the workspace is healthy enough to leave alone.
The shell audit produces a preliminary size-based CHS. Full CHS still requires manual or LLM line classification.

## Dimensions

| # | Dimension | Weight | Measures |
|---|---|---:|---|
| 1 | Token Efficiency | 20% | Lines and token estimates versus file limits; each 10% over costs 10 points |
| 2 | Index Pattern Compliance | 20% | Detailed content moved behind explicit pointers instead of inline |
| 3 | Signal-to-Noise Ratio | 15% | Every line is actionable instruction or pointer, not filler |
| 4 | Information Completeness | 15% | Original meaning still exists somewhere after rewrite |
| 5 | Separation of Concerns | 10% | Each file stays in its lane |
| 6 | Cross-File Consistency | 10% | No contradictions or drift across bootstrap files |
| 7 | Freshness & Maintenance | 10% | `Last verified` dates and pointers are current |

## Grade Bands

| Range | Grade | Meaning |
|---|---|---|
| 90-100 | A | Excellent: minimal payload, clean separation, no bloat |
| 80-89 | B | Good: minor issues only; target for optimized workspaces |
| 70-79 | C | Acceptable: functional but still bloated |
| 60-69 | D | Needs work: mixed concerns and poor indexing |
| below 60 | F | Critical: encyclopedia-style bootstrap set |

## Per-File Scoring

Score each bootstrap file on four sub-scores:

1. Size score: under both limits = `100`; over = `100 - overage%`, floor `0`.
2. Content score: percentage of lines that are actionable or pointers.
3. Separation score: percentage of lines that belong in that file.
4. Pointer score: percentage of detail longer than 3 lines that has `See:` or a file link.

`File score = average(size, content, separation, pointer)`

## CHS Calculation

1. Run `bash scripts/audit-bootstrap.sh [workspace]` for raw size and freshness metrics.
2. For each file, classify lines as actionable, pointer, filler, wrong-file, or duplicate.
3. Compute the four per-file sub-scores.
4. Aggregate the seven dimensions above into one weighted CHS.
5. Report the overall CHS, per-file scores, top five issues, and highest-leverage rewrites.

## Reporting Rules

- If `CHS < 70`, mark the workspace `needs immediate optimization`.
- After any rewrite, re-score and report the delta as `before -> after`.
- Call out uncertainty when completeness or duplicate checks require judgment.
- Do not report a higher CHS if payload shrank by deleting retrievable information.

## Minimum Output Shape

- Overall CHS and grade
- Preliminary size-based CHS from the script
- Per-file score table
- Top 5 issues by score impact
- Remaining risks or unresolved stale references

Last verified: 2026-03-19
