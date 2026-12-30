#!/usr/bin/env bash
# Adopts a newer Opus or Astra model after a three-day wait and a passing test.
#
#   model-adoption.sh run              detect, wait, test, decide (the daily job)
#   model-adoption.sh approve <model>  adopt a candidate that asks first
#   model-adoption.sh reject <model>   reject a candidate that asks first
#   model-adoption.sh status           print adopted, waiting, rejected and ask entries
#
# State is ${ARKIRA_ROLE_HOME:-$HOME}/.arkira/models.json; role resolution reads its adopted map.
# The decision comes from pass counts the eval prints, never from model text. Test overrides:
# ARKIRA_MODEL_ADOPTION_NOW (YYYY-MM-DD), ARKIRA_MODEL_EVAL (eval command), ARKIRA_NOTIFY
# (notifier command).
set -uo pipefail

runtime_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=ai-engineering/runtime/role-runtime.sh
. "$runtime_dir/role-runtime.sh"
# shellcheck source=ai-engineering/runtime/receipt-lib.sh
. "$runtime_dir/receipt-lib.sh"

adoption_home="${ARKIRA_ROLE_HOME:-$HOME}/.arkira"
models_file="$adoption_home/models.json"
lock_dir="$adoption_home/models.lock"
eval_command="${ARKIRA_MODEL_EVAL:-$runtime_dir/../evals/model-adoption/run-eval.sh}"
wait_days=3
unfinished_limit=3
probe_timeout_seconds=300
# Three Executor cases at 30 minutes or seven Verifier cases at 15, with room to spare.
eval_timeout_seconds=14400
state=''

usage() {
  printf 'usage: model-adoption.sh run | approve <model> | reject <model> | status\n' >&2
  return 2
}

die() {
  printf 'model adoption: %s\n' "$*" >&2
  exit 1
}

today() {
  local now="${ARKIRA_MODEL_ADOPTION_NOW:-$(date +%F)}"
  [[ "$now" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || die "ARKIRA_MODEL_ADOPTION_NOW must be YYYY-MM-DD"
  printf '%s' "$now"
}

notify() {
  printf 'model adoption: %s\n' "$1"
  if [[ -n "${ARKIRA_NOTIFY:-}" ]]; then
    "$ARKIRA_NOTIFY" "$1" || true
  else
    osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "Arkira model adoption"' \
      -e 'end run' "$1" >/dev/null 2>&1 || true
  fi
}

# A lock whose owner died is taken over; a lock without an owner yet counts as held.
take_lock() {
  local owner
  mkdir -p -- "$adoption_home" || return 1
  if ! mkdir -- "$lock_dir" 2>/dev/null; then
    owner="$(cat -- "$lock_dir/pid" 2>/dev/null)" || return 1
    [[ "$owner" =~ ^[1-9][0-9]*$ ]] && ! kill -0 "$owner" 2>/dev/null || return 1
    rm -rf -- "$lock_dir"
    mkdir -- "$lock_dir" 2>/dev/null || return 1
  fi
  printf '%s\n' "$$" > "$lock_dir/pid"
  trap 'rm -rf -- "$lock_dir"' EXIT
}

load_state() {
  if [[ ! -e "$models_file" && ! -L "$models_file" ]]; then
    state='{"schema_version":1,"adopted":{},"previous":{},"candidates":{}}'
    return 0
  fi
  if [[ ! -f "$models_file" || -L "$models_file" ]] || ! state="$(jq -ce '
    select(type == "object" and .schema_version == 1) |
    .adopted //= {} | .previous //= {} | .candidates //= {}' "$models_file" 2>/dev/null)"; then
    die "$models_file is a symlink or malformed; fix or delete it"
  fi
}

save_state() {
  arkira_write_json_atomic "$models_file" "$(jq . <<<"$state")" || die "cannot write $models_file"
}

field() {
  jq -r --arg model "$1" --arg name "$2" '.candidates[$model][$name] // empty' <<<"$state"
}

current_model() {
  jq -r --arg id "$1" '.adopted[$id] // $id' <<<"$state"
}

# Prints the opus alias's model ID when it is a higher claude-opus version than $1.
detect_claude() {
  local current=$1 work status=0
  work="$(mktemp -d)" || return 1
  printf 'Reply with one word.\n' > "$work/prompt"
  # The probe runs in an empty directory so that no project instructions load.
  (cd -- "$work" && arkira_run_with_timeout "$work/out" "$work/err" "$probe_timeout_seconds" "$work/prompt" \
    claude -p --model opus --output-format json) || status=$?
  if (( status != 0 )); then
    printf 'model adoption: claude probe failed (exit %s): %s\n' "$status" "$(tail -c 500 "$work/err")" >&2
    rm -rf -- "$work"
    return 1
  fi
  jq -r --arg current "$current" '
    def version: [scan("[0-9]+") | tonumber];
    [.modelUsage // {} | keys[] | select(test("^claude-opus-[0-9]+(-[0-9]+)*$"))] | first // empty |
    select(version > ($current | version))' "$work/out" 2>/dev/null
  rm -rf -- "$work"
}

# Prints the highest gpt-X.Y-astra in model/list above $1, compared as versions.
detect_codex() {
  local current=$1 work status=0
  work="$(mktemp -d)" || return 1
  arkira_run_with_timeout "$work/out" "$work/err" "$probe_timeout_seconds" /dev/null \
    node "$runtime_dir/models.mjs" || status=$?
  if (( status != 0 )); then
    printf 'model adoption: codex model/list failed (exit %s): %s\n' "$status" "$(tail -c 500 "$work/err")" >&2
    rm -rf -- "$work"
    return 1
  fi
  jq -r --arg current "$current" '
    def version: [scan("[0-9]+") | tonumber];
    [.models[] | (.id // .model) | strings | select(test("^gpt-[0-9]+\\.[0-9]+-astra$")) |
      select(version > ($current | version))] | max_by(version) // empty' "$work/out" 2>/dev/null
  rm -rf -- "$work"
}

# Records a newer model per tested role. The planner shares the Executor's catalog ID.
detect() {
  local role provider catalog_id current found now
  now="$(today)"
  for role in executor verifier; do
    IFS=$'\t' read -r provider catalog_id < <(jq -r --arg role "$role" \
      '.roles[$role] | [.provider, .model] | @tsv' "$(arkira_model_catalog_file)")
    current="$(current_model "$catalog_id")"
    case "$provider" in
      claude-code) found="$(detect_claude "$current")" || continue ;;
      codex-cli) found="$(detect_codex "$current")" || continue ;;
      *) continue ;;
    esac
    [[ -n "$found" && -z "$(field "$found" status)" ]] || continue
    state="$(jq -c --arg model "$found" --arg replaces "$catalog_id" --arg role "$role" --arg now "$now" \
      '.candidates[$model] = {replaces:$replaces, role:$role, first_seen:$now, status:"waiting",
        failures:0, results:{}}' <<<"$state")"
    printf 'model adoption: %s replaces %s for the %s after %s days\n' "$found" "$catalog_id" "$role" "$wait_days"
  done
}

# Prints the eval's result JSON for one model, or fails when the run could not finish.
run_eval() {
  local role=$1 model=$2 work status=0
  work="$(mktemp -d)" || return 1
  arkira_run_with_timeout "$work/out" "$work/err" "$eval_timeout_seconds" /dev/null \
    "$eval_command" "$role" "$model" || status=$?
  if (( status == 0 )) && jq -ce '
      select(type == "object" and
        ([.passed, .total, .false_alarms, .seconds, .tokens] | all(type == "number")) and
        (.cost_usd == null or (.cost_usd | type) == "number"))' "$work/out" 2>/dev/null; then
    rm -rf -- "$work"
    return 0
  fi
  printf 'model adoption: %s eval of %s did not finish (exit %s): %s\n' "$role" "$model" "$status" \
    "$(tail -c 500 "$work/err")" >&2
  rm -rf -- "$work"
  return 1
}

# Prints "adopted", "rejected", "rerun" or "ask <reason>" for the results in $1.
judge() {
  jq -r --arg role "$2" --argjson rounds "$3" '
    def rose($new; $old): $old > 0 and $new > 1.25 * $old;
    def percent($new; $old): (($new / $old - 1) * 100 | round);
    .current as $c | .candidate as $n |
    ([$c.passed - $n.passed] + (if $role == "verifier" then [$n.false_alarms - $c.false_alarms - 1] else [] end)
      | max) as $shortfall |
    if $shortfall > 0 then (if $shortfall == 1 and $rounds == 1 then "rerun" else "rejected" end)
    elif $role == "executor" and rose($n.seconds; $c.seconds) then
      "ask time rose \(percent($n.seconds; $c.seconds))%"
    elif $role == "executor" and rose($n.tokens; $c.tokens) then
      "ask tokens rose \(percent($n.tokens; $c.tokens))%"
    elif ($c.cost_usd | type) == "number" and ($n.cost_usd | type) == "number" and $c.cost_usd > 0 and
      $c.tokens > 0 and $n.tokens > 0 and ($n.cost_usd / $n.tokens) > 1.10 * ($c.cost_usd / $c.tokens) then
      "ask cost per token rose \(percent($n.cost_usd / $n.tokens; $c.cost_usd / $c.tokens))%"
    else "adopted" end' <<<"$1"
}

summary() {
  jq -r --arg model "$1" '.candidates[$model] | .role as $role | .results |
    "passed \(.candidate.passed)/\(.candidate.total), current \(.current.passed)/\(.current.total)" +
    (if $role == "verifier" then
      ", false alarms \(.candidate.false_alarms), current \(.current.false_alarms)" else "" end)' <<<"$state"
}

adopt() {
  local model=$1 replaces current
  replaces="$(field "$model" replaces)"
  current="$(current_model "$replaces")"
  state="$(jq -c --arg model "$model" --arg replaces "$replaces" --arg current "$current" --arg now "$(today)" '
    .adopted[$replaces] = $model | .previous[$model] = $current |
    .candidates[$model] += {status:"adopted", decided:$now} | del(.candidates[$model].reason)' <<<"$state")"
  save_state
  notify "Adopted $model in place of $current ($(summary "$model"))"
}

decide() {
  local model=$1 status=$2 reason=${3:-}
  state="$(jq -c --arg model "$model" --arg status "$status" --arg reason "$reason" --arg now "$(today)" '
    .candidates[$model] += {status:$status, decided:$now} |
    if $reason == "" then del(.candidates[$model].reason) else .candidates[$model].reason = $reason end' <<<"$state")"
  save_state
  case "$status" in
    rejected) notify "Rejected $model ($(summary "$model")); delete its entry in models.json to test it again" ;;
    ask) notify "$model asks first: $reason. Answer with arkira-role approve $model or arkira-role reject $model" ;;
  esac
}

# Runs the current model and the candidate on the same set. A run that cannot finish counts a
# failure and leaves the candidate waiting; the third failure asks.
test_candidate() {
  local model=$1 role replaces current rounds=1 results='' current_result candidate_result verdict failures
  role="$(field "$model" role)"
  replaces="$(field "$model" replaces)"
  current="$(current_model "$replaces")"
  while :; do
    if ! current_result="$(run_eval "$role" "$current")" ||
      ! candidate_result="$(run_eval "$role" "$model")"; then
      failures=$(( $(field "$model" failures || true) + 1 ))
      state="$(jq -c --arg model "$model" --argjson failures "$failures" \
        '.candidates[$model].failures = $failures' <<<"$state")"
      if (( failures >= unfinished_limit )); then
        decide "$model" ask "$failures test runs could not finish"
      else
        save_state
      fi
      return 0
    fi
    results="$(jq -c --argjson c "$current_result" --argjson n "$candidate_result" --argjson rounds "$rounds" '
      def add_result($a; $b): ($a | with_entries(.value += $b[.key])) +
        {cost_usd: (if ($a.cost_usd | type) == "number" and ($b.cost_usd | type) == "number"
          then $a.cost_usd + $b.cost_usd else null end)};
      if . == null then {current:$c, candidate:$n, rounds:1}
      else {current:add_result(.current; $c), candidate:add_result(.candidate; $n), rounds:$rounds} end' \
      <<<"${results:-null}")"
    verdict="$(judge "$results" "$role" "$rounds")"
    [[ "$verdict" == rerun ]] || break
    rounds=$((rounds + 1))
  done
  state="$(jq -c --arg model "$model" --argjson results "$results" '.candidates[$model].results = $results' <<<"$state")"
  case "$verdict" in
    adopted) adopt "$model" ;;
    rejected) decide "$model" rejected ;;
    ask\ *) decide "$model" ask "${verdict#ask }" ;;
  esac
}

command_run() {
  local initial model role replaces first_seen age now
  take_lock || { printf 'model adoption: another run holds %s; exiting\n' "$lock_dir"; return 0; }
  load_state
  initial=$state
  now="$(today)"
  detect
  [[ "$state" == "$initial" ]] || save_state
  while IFS= read -r model; do
    [[ -n "$model" ]] || continue
    role="$(field "$model" role)"
    replaces="$(field "$model" replaces)"
    first_seen="$(field "$model" first_seen)"
    # A release that moved the catalog ID leaves this candidate for a model no role uses.
    [[ "$(jq -r --arg role "$role" '.roles[$role].model // empty' "$(arkira_model_catalog_file)")" == "$replaces" ]] ||
      continue
    age="$(jq -nr --arg now "$now" --arg first "$first_seen" \
      '(($now + "T00:00:00Z" | fromdate) - ($first + "T00:00:00Z" | fromdate)) / 86400 | floor' 2>/dev/null)" ||
      continue
    (( age >= wait_days )) || continue
    test_candidate "$model"
  done < <(jq -r '.candidates | to_entries[] | select(.value.status == "waiting") | .key' <<<"$state")
}

command_answer() {
  local action=$1 model=${2:-} status
  [[ "$model" =~ ^[A-Za-z0-9._-]+$ ]] || usage || exit
  take_lock || die "a model adoption run is in progress; retry later"
  load_state
  status="$(field "$model" status)"
  [[ -n "$status" ]] || die "unknown model $model; arkira-role status lists the candidates"
  [[ "$status" == ask ]] || die "$model is $status, not waiting for an answer"
  if [[ "$action" == approve ]]; then
    adopt "$model"
  else
    decide "$model" rejected
  fi
}

command_status() {
  load_state
  jq -r '.candidates | to_entries[] | .key as $model | .value |
    (if (.results.candidate | type) == "object" then
      " (passed \(.results.candidate.passed)/\(.results.candidate.total), current \(.results.current.passed)/\(.results.current.total)" +
      (if .role == "verifier" then
        ", false alarms \(.results.candidate.false_alarms), current \(.results.current.false_alarms)" else "" end) + ")"
     else "" end) as $results |
    if .status == "adopted" then "adopted \(.replaces) -> \($model)\($results)"
    elif .status == "waiting" then "waiting \($model) replaces \(.replaces), first seen \(.first_seen)"
    elif .status == "rejected" then "rejected \($model) replaces \(.replaces)\($results)"
    elif .status == "ask" then "ask \($model) replaces \(.replaces): \(.reason // "")\($results)"
    else empty end' <<<"$state"
}

case "${1:-}" in
  run) command_run ;;
  approve | reject) command_answer "$1" "${2:-}" ;;
  status) command_status ;;
  *) usage ;;
esac
