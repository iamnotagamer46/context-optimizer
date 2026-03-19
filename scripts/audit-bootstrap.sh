#!/usr/bin/env bash

set -euo pipefail

json_mode=0
workspace=""

while (($# > 0)); do
  case "$1" in
    --json)
      json_mode=1
      shift
      ;;
    -h|--help)
      cat <<'EOF'
Usage: audit-bootstrap.sh [--json] [workspace]

Audit bootstrap files:
  SOUL.md AGENTS.md MEMORY.md USER.md TOOLS.md IDENTITY.md

Outputs line/token counts, freshness checks, anti-patterns, and a
preliminary size-based Context Health Score (CHS).
EOF
      exit 0
      ;;
    *)
      if [[ -n "$workspace" ]]; then
        echo "Unexpected argument: $1" >&2
        exit 1
      fi
      workspace="$1"
      shift
      ;;
  esac
done

workspace="${workspace:-$(pwd)}"

if [[ ! -d "$workspace" ]]; then
  echo "Workspace not found: $workspace" >&2
  exit 1
fi

today="$(date -u +%F)"
freshness_limit_days=14
files=(SOUL.md AGENTS.md MEMORY.md USER.md TOOLS.md IDENTITY.md)

declare -A max_lines=(
  [SOUL.md]=35
  [AGENTS.md]=100
  [MEMORY.md]=50
  [USER.md]=40
  [TOOLS.md]=35
  [IDENTITY.md]=10
)

declare -A max_tokens=(
  [SOUL.md]=500
  [AGENTS.md]=1500
  [MEMORY.md]=750
  [USER.md]=600
  [TOOLS.md]=500
  [IDENTITY.md]=150
)

declare -A must_not_patterns=(
  [SOUL.md]='must|always|never|rule|protocol|workflow|step 1'
  [USER.md]='https?://|/root/|/home/|/srv/|/var/|v[0-9]+(\.[0-9]+){1,2}|deploy|deployment|kubernetes|docker|terraform|aws|gcp|azure'
  [MEMORY.md]='```|^\s{2,}[A-Za-z0-9_.-]+\s*:\s*.+|detailed architecture|service map|topology|component diagram|system diagram'
)

declare -A line_counts=()
declare -A token_counts=()
declare -A size_scores=()
declare -A grades=()
declare -A statuses=()
declare -A freshness=()
declare -A verified_dates=()
declare -A file_issue_counts=()

issues=0
present=0
total_lines=0
total_tokens=0
total_size_score=0

json_escape() {
  local s="${1//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/\\r}"
  s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}

line_repeat() {
  local n="$1"
  local s="$2"
  printf '%*s' "$n" '' | tr ' ' "$s"
}

color_for_score() {
  local score="$1"
  if (( score >= 80 )); then
    printf '\033[32m'
  elif (( score >= 70 )); then
    printf '\033[33m'
  else
    printf '\033[31m'
  fi
}

grade_for_score() {
  local score="$1"
  if (( score >= 90 )); then
    printf 'A'
  elif (( score >= 80 )); then
    printf 'B'
  elif (( score >= 70 )); then
    printf 'C'
  elif (( score >= 60 )); then
    printf 'D'
  else
    printf 'F'
  fi
}

print_issue() {
  local file="$1"
  local message="$2"
  if (( json_mode == 0 )); then
    printf '  - %s: %s\n' "$file" "$message"
  fi
  issues=$((issues + 1))
  file_issue_counts["$file"]=$(( ${file_issue_counts["$file"]:-0} + 1 ))
  issue_files+=("$file")
  issue_messages+=("$message")
}

parse_last_verified() {
  local path="$1"
  local value
  value="$(
    sed -n \
      -e 's/^[*[:space:]]*Last verified:[*[:space:]]*\([0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}\).*$/\1/p' \
      -e 's/^[*[:space:]]*Last verified[*[:space:]]*:[*[:space:]]*\([0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}\).*$/\1/p' \
      "$path" | head -n 1
  )"
  printf '%s' "$value"
}

days_since() {
  local from_date="$1"
  local from_epoch now_epoch
  from_epoch="$(date -u -d "$from_date" +%s 2>/dev/null || true)"
  now_epoch="$(date -u -d "$today" +%s)"
  if [[ -z "$from_epoch" ]]; then
    printf '%s' "-1"
    return
  fi
  printf '%s' $(( (now_epoch - from_epoch) / 86400 ))
}

file_mtime() {
  local path="$1"
  if stat -c '%y' "$path" >/dev/null 2>&1; then
    stat -c '%y' "$path" | head -n 1 | cut -d'.' -f1
  else
    stat -f '%Sm' -t '%Y-%m-%d %H:%M:%S' "$path"
  fi
}

size_score_for_file() {
  local file="$1"
  local lines="$2"
  local tokens="$3"
  local line_limit="${max_lines[$file]}"
  local token_limit="${max_tokens[$file]}"
  local over_line=0
  local over_token=0
  local over_pct=0

  if (( lines > line_limit )); then
    over_line=$(( ((lines - line_limit) * 100 + line_limit - 1) / line_limit ))
  fi
  if (( tokens > token_limit )); then
    over_token=$(( ((tokens - token_limit) * 100 + token_limit - 1) / token_limit ))
  fi
  over_pct="$over_line"
  if (( over_token > over_pct )); then
    over_pct="$over_token"
  fi

  if (( over_pct <= 0 )); then
    printf '100'
  elif (( over_pct >= 100 )); then
    printf '0'
  else
    printf '%s' $(( 100 - over_pct ))
  fi
}

check_operational_bleed() {
  local path="$1"
  [[ -f "$path" ]] || return 0
  rg -n -i "${must_not_patterns[SOUL.md]}" "$path" >/dev/null
}

check_project_state_user() {
  local path="$1"
  [[ -f "$path" ]] || return 0
  rg -n -i "${must_not_patterns[USER.md]}" "$path" >/dev/null
}

check_memory_encyclopedia() {
  local path="$1"
  [[ -f "$path" ]] || return 0
  rg -n -i "${must_not_patterns[MEMORY.md]}" "$path" >/dev/null
}

check_duplicate_information() {
  local tmp_file="$1"
  awk '
    FNR==1 {
      file=FILENAME
      sub(/^.*\//, "", file)
    }
    {
      line=$0
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", line)
      low=tolower(line)
      if (length(low) < 24) next
      if (low ~ /^#/) next
      gsub(/[*_`]/, "", low)
      if (low ~ /^last verified[[:space:]]*:/) next
      if (low ~ /^[|:-]+$/) next
      if (!(low in first)) {
        first[low]=file
      } else if (first[low] != file) {
        print first[low] "\t" file "\t" line
      }
    }
  ' "$workspace"/SOUL.md "$workspace"/AGENTS.md "$workspace"/MEMORY.md "$workspace"/USER.md "$workspace"/TOOLS.md "$workspace"/IDENTITY.md \
    2>/dev/null | head -n 10 > "$tmp_file"
  [[ -s "$tmp_file" ]]
}

check_missing_pointers() {
  local path="$1"
  [[ -f "$path" ]] || return 1
  awk '
    function looks_detailed(text) {
      return text ~ /see:|->|→|\[[^]]+\]\([^)]+\)/ ? 0 :
             (text ~ /rule|policy|workflow|protocol|procedure|checklist|boot|verify|report|routing|memory tier|constraints|preferences|environment/ ? 1 : 0)
    }
    {
      line=$0
      trimmed=line
      sub(/^[[:space:]-]+/, "", trimmed)
      if (trimmed == "" || trimmed ~ /^#|^Last verified:/) {
        if (run > 3) found=1
        run=0
        next
      }
      if (looks_detailed(trimmed)) {
        run++
      } else {
        if (run > 3) found=1
        run=0
      }
    }
    END {
      if (run > 3) found=1
      exit(found ? 0 : 1)
    }
  ' "$path"
}

check_large_inline_table() {
  local path="$1"
  [[ -f "$path" ]] || return 1
  awk '
    /^\|/ {rows++; next}
    {if (rows > max) max=rows; rows=0}
    END {
      if (rows > max) max=rows
      exit(max > 7 ? 0 : 1)
    }
  ' "$path"
}

issue_files=()
issue_messages=()
dup_tmp="$(mktemp)"
trap 'rm -f "$dup_tmp"' EXIT

for file in "${files[@]}"; do
  path="$workspace/$file"
  if [[ ! -f "$path" ]]; then
    statuses["$file"]="missing"
    freshness["$file"]="missing"
    verified_dates["$file"]=""
    line_counts["$file"]=0
    token_counts["$file"]=0
    size_scores["$file"]=0
    grades["$file"]="F"
    continue
  fi

  present=$((present + 1))
  lines="$(wc -l < "$path" | tr -d ' ')"
  tokens=$((lines * 15))
  line_counts["$file"]="$lines"
  token_counts["$file"]="$tokens"
  total_lines=$((total_lines + lines))
  total_tokens=$((total_tokens + tokens))

  score="$(size_score_for_file "$file" "$lines" "$tokens")"
  size_scores["$file"]="$score"
  grades["$file"]="$(grade_for_score "$score")"
  total_size_score=$((total_size_score + score))

  if (( lines > max_lines[$file] || tokens > max_tokens[$file] )); then
    statuses["$file"]="over"
  else
    statuses["$file"]="ok"
  fi

  verified="$(parse_last_verified "$path")"
  verified_dates["$file"]="$verified"
  if [[ -z "$verified" ]]; then
    freshness["$file"]="missing"
  else
    age="$(days_since "$verified")"
    if (( age < 0 )); then
      freshness["$file"]="invalid"
    elif (( age > freshness_limit_days )); then
      freshness["$file"]="stale"
    else
      freshness["$file"]="fresh"
    fi
  fi
done

if (( json_mode == 0 )); then
  printf 'Bootstrap audit: %s\n' "$workspace"
  printf 'Run date: %s\n\n' "$today"
  printf '%-12s %-7s %-8s %-10s %-10s %-8s %-7s\n' \
    "File" "Lines" "Tokens" "Limit" "Freshness" "Score" "Grade"
  line_repeat 76 '-'
  printf '\n'
fi

for file in "${files[@]}"; do
  path="$workspace/$file"
  score="${size_scores[$file]}"
  grade="${grades[$file]}"
  if (( json_mode == 0 )); then
    color="$(color_for_score "$score")"
    reset=$'\033[0m'
    if [[ -f "$path" ]]; then
      printf '%-12s %-7s %-8s %-10s %-10s %b%-8s%b %-7s\n' \
        "$file" \
        "${line_counts[$file]}" \
        "${token_counts[$file]}" \
        "${max_lines[$file]}/${max_tokens[$file]}" \
        "${freshness[$file]}" \
        "$color" \
        "$score" \
        "$reset" \
        "$grade"
    else
      printf '%-12s %-7s %-8s %-10s %-10s %b%-8s%b %-7s\n' \
        "$file" "-" "-" "${max_lines[$file]}/${max_tokens[$file]}" "missing" "$color" "0" "$reset" "F"
    fi
  fi
done

if (( json_mode == 0 )); then
  printf '\nRecommended limit violations\n'
  line_repeat 27 '-'
  printf '\n'
fi
for file in "${files[@]}"; do
  path="$workspace/$file"
  [[ -f "$path" ]] || continue
  if (( line_counts[$file] > max_lines[$file] )); then
    print_issue "$file" "line count ${line_counts[$file]} exceeds limit ${max_lines[$file]}"
  fi
  if (( token_counts[$file] > max_tokens[$file] )); then
    print_issue "$file" "token estimate ${token_counts[$file]} exceeds limit ${max_tokens[$file]}"
  fi
done

if (( json_mode == 0 )); then
  printf '\nAnti-pattern checks\n'
  line_repeat 19 '-'
  printf '\n'
fi

soul="$workspace/SOUL.md"
user="$workspace/USER.md"
memory="$workspace/MEMORY.md"

if check_operational_bleed "$soul"; then
  print_issue "SOUL.md" 'operational bleed detected ("must/always/never/rule/protocol/workflow/step 1")'
fi
if check_project_state_user "$user"; then
  print_issue "USER.md" "project state or technical details detected"
fi
if check_memory_encyclopedia "$memory"; then
  print_issue "MEMORY.md" "encyclopedia pattern detected (code blocks/config/architecture detail)"
fi
if check_duplicate_information "$dup_tmp"; then
  while IFS=$'\t' read -r left right line; do
    [[ -n "$left" ]] || continue
    print_issue "$left" "possible duplicate fact also appears in $right: $line"
  done < "$dup_tmp"
fi

for file in "${files[@]}"; do
  path="$workspace/$file"
  [[ -f "$path" ]] || continue
  if [[ "${freshness[$file]}" == "missing" ]]; then
    print_issue "$file" "missing Last verified date"
  elif [[ "${freshness[$file]}" == "invalid" ]]; then
    print_issue "$file" "invalid Last verified date"
  elif [[ "${freshness[$file]}" == "stale" ]]; then
    print_issue "$file" "Last verified is older than ${freshness_limit_days} days (${verified_dates[$file]})"
  fi
  if check_missing_pointers "$path"; then
    print_issue "$file" 'detailed content appears inline without a "See:" or link pointer'
  fi
  if check_large_inline_table "$path"; then
    print_issue "$file" "inline table exceeds 5 data rows"
  fi
done

if (( present > 0 )); then
  preliminary_chs=$(( total_size_score / present ))
else
  preliminary_chs=0
fi

preliminary_grade="$(grade_for_score "$preliminary_chs")"

if (( json_mode == 0 )); then
  printf '\nTotals\n'
  line_repeat 6 '-'
  printf '\n'
  printf 'Files present: %d/%d\n' "$present" "${#files[@]}"
  printf 'Total lines: %d\n' "$total_lines"
  printf 'Estimated tokens: %d\n' "$total_tokens"
  printf 'Target payload: <300 lines, <4500 tokens\n'
  printf 'Issues flagged: %d\n' "$issues"
  printf 'Preliminary CHS: %d/100 (size-based only)\n' "$preliminary_chs"
  printf 'Full CHS requires manual/LLM scoring for content, pointers, completeness, and consistency.\n'
fi

if (( json_mode == 1 )); then
  printf '{\n'
  printf '  "workspace": "%s",\n' "$(json_escape "$workspace")"
  printf '  "run_date": "%s",\n' "$today"
  printf '  "targets": {\n'
  printf '    "total_lines": 300,\n'
  printf '    "total_tokens": 4500,\n'
  printf '    "freshness_days": %d\n' "$freshness_limit_days"
  printf '  },\n'
  printf '  "files": [\n'
  first_file=1
  for file in "${files[@]}"; do
    (( first_file )) || printf ',\n'
    first_file=0
    printf '    {\n'
    printf '      "file": "%s",\n' "$file"
    printf '      "present": %s,\n' "$([[ -f "$workspace/$file" ]] && echo true || echo false)"
    printf '      "lines": %d,\n' "${line_counts[$file]}"
    printf '      "tokens_est": %d,\n' "${token_counts[$file]}"
    printf '      "max_lines": %d,\n' "${max_lines[$file]}"
    printf '      "max_tokens": %d,\n' "${max_tokens[$file]}"
    printf '      "status": "%s",\n' "${statuses[$file]}"
    printf '      "size_score": %d,\n' "${size_scores[$file]}"
    printf '      "grade": "%s",\n' "${grades[$file]}"
    printf '      "freshness": "%s",\n' "${freshness[$file]}"
    printf '      "last_verified": "%s",\n' "$(json_escape "${verified_dates[$file]}")"
    printf '      "issues": %d\n' "${file_issue_counts[$file]:-0}"
    printf '    }'
  done
  printf '\n  ],\n'
  printf '  "issues": [\n'
  for i in "${!issue_messages[@]}"; do
    (( i == 0 )) || printf ',\n'
    printf '    {"file":"%s","message":"%s"}' \
      "$(json_escape "${issue_files[$i]}")" \
      "$(json_escape "${issue_messages[$i]}")"
  done
  printf '\n  ],\n'
  printf '  "totals": {\n'
  printf '    "files_present": %d,\n' "$present"
  printf '    "files_expected": %d,\n' "${#files[@]}"
  printf '    "lines": %d,\n' "$total_lines"
  printf '    "tokens_est": %d,\n' "$total_tokens"
  printf '    "issues": %d\n' "$issues"
  printf '  },\n'
  printf '  "preliminary_chs": {\n'
  printf '    "score": %d,\n' "$preliminary_chs"
  printf '    "grade": "%s",\n' "$preliminary_grade"
  printf '    "basis": "size-based only"\n'
  printf '  }\n'
  printf '}\n'
fi
