#!/usr/bin/env bash
# Shared provider-independent role resolution and invocation primitives.

ARKIRA_ROLE_RUNTIME_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
ARKIRA_AI_ENGINEERING_DIR="$(cd -- "$ARKIRA_ROLE_RUNTIME_DIR/.." && pwd -P)"
ARKIRA_ADAPTER_SCHEMA="$ARKIRA_AI_ENGINEERING_DIR/adapters/schema.json"
ARKIRA_ACTIVE_PGID=""
# shellcheck disable=SC1091  # Resolved relative to this runtime at execution.
. "$ARKIRA_AI_ENGINEERING_DIR/bootstrap/lib/file-safety.sh"

arkira_error() {
  local code=$1
  shift
  printf 'Arkira error %s: %s\n' "$code" "$*" >&2
  return "$code"
}

arkira_validate_json_schema() {
  local schema=${1:-} data=${2:-}
  # An absent schema is a packaging fault, not a malformed document. Callers report
  # "does not match its schema", which sends the operator to edit a correct file.
  if [[ ! -e "$schema" ]]; then
    printf 'arkira: schema not found: %s\n' "$schema" >&2
    return 1
  fi
  [[ -f "$schema" && ! -L "$schema" && -f "$data" && ! -L "$data" ]] || return 1
  jq -e . "$schema" >/dev/null 2>&1 || return 1
  jq -e . "$data" >/dev/null 2>&1 || return 1
  jq -n -e --slurpfile schema "$schema" --slurpfile data "$data" '
    def type_ok($want; $value):
      if $want == "object" then ($value | type) == "object"
      elif $want == "array" then ($value | type) == "array"
      elif $want == "string" then ($value | type) == "string"
      elif $want == "integer" then (($value | type) == "number" and ($value | floor) == $value)
      elif $want == "number" then ($value | type) == "number"
      elif $want == "boolean" then ($value | type) == "boolean"
      elif $want == "null" then $value == null
      else false end;
    def check($s; $v; $root):
      if ($s["$ref"]? | type) == "string" then
        ($s["$ref"] | sub("^#/"; "") | split("/") |
          reduce .[] as $part ($root; .[$part])) as $resolved |
        check($resolved; $v; $root)
      else
        (($s.type? == null) or type_ok($s.type; $v)) and
        (($s.enum? == null) or ($s.enum | index($v) != null)) and
        (($s | has("const") | not) or $v == $s.const) and
        (($s.pattern? == null) or (($v | type) != "string") or ($v | test($s.pattern))) and
        (($s.minimum? == null) or (($v | type) == "number" and $v >= $s.minimum)) and
        (($s.maximum? == null) or (($v | type) == "number" and $v <= $s.maximum)) and
        (($s.minLength? == null) or (($v | type) == "string" and ($v | length) >= $s.minLength)) and
        (($s.maxLength? == null) or (($v | type) == "string" and ($v | length) <= $s.maxLength)) and
        (($s.minItems? == null) or (($v | type) == "array" and ($v | length) >= $s.minItems)) and
        (($s.required? == null) or (($v | type) == "object" and
          ([$s.required[] as $key | $v | has($key)] | all))) and
        (($s.properties? == null) or (($v | type) == "object" and
          ([$s.properties | to_entries[] as $entry |
            if $v | has($entry.key) then check($entry.value; $v[$entry.key]; $root)
            else true end] | all))) and
        (($s.additionalProperties? != false) or (($v | type) == "object" and
          (($v | keys) - (($s.properties // {}) | keys) | length) == 0)) and
        (($s.items? == null) or (($v | type) == "array" and
          ([$v[] | check($s.items; .; $root)] | all)))
      end;
    check($schema[0]; $data[0]; $schema[0])
  ' >/dev/null 2>&1
}

arkira_validate_adapter_file() {
  local adapter=${1:-} schema_dir
  [[ -f "$adapter" && ! -L "$adapter" ]] || return 1
  jq -e . "$adapter" >/dev/null 2>&1 || return 1
  schema_dir="${ARKIRA_ADAPTERS_DIR:-$ARKIRA_AI_ENGINEERING_DIR/adapters}"
  if [[ -f "$schema_dir/schema.json" ]]; then
    arkira_validate_json_schema "$schema_dir/schema.json" "$adapter" || return 1
  elif [[ -f "$ARKIRA_ADAPTER_SCHEMA" ]]; then
    arkira_validate_json_schema "$ARKIRA_ADAPTER_SCHEMA" "$adapter" || return 1
  fi
  jq -e '
    def command_object:
      type == "object" and
      (.executable | type == "string" and length > 0) and
      (.args | type == "array" and all(.[]; type == "string"));
    . as $adapter |
    type == "object" and
    (.id | type == "string" and test("^[a-z0-9][a-z0-9-]*$")) and
    (.display_name | type == "string" and length > 0) and
    (.capabilities | type == "array" and length > 0 and
      all(.[]; IN("planning", "repo_reading", "code_editing", "structured_reviewing", "test_execution"))) and
    (.cli_binary | type == "string" and length > 0) and
    (.auth_check_command | command_object) and
    (.invocation | type == "object") and
    (.invocation | to_entries | all(.[];
      (.key as $key | $adapter.capabilities | index($key) != null) and
      (.value | type == "object") and
      (.value.executable | type == "string" and length > 0) and
      (.value.args | type == "array" and all(.[]; type == "string")) and
      ((.value | has("env") | not) or (.value.env | type == "object" and all(to_entries[];
        (.key | test("^[A-Za-z_][A-Za-z0-9_]*$") and (explode | all(. != 0 and . != 10))) and
        (.value | type == "string" and (explode | all(. != 0 and . != 10))) and
        ([.value | scan("\\{[^}]*\\}")] | all(. == "{codex_review_home}"))))) and
      (.value.input == "stdin") and
      ((.value.output | IN("text", "json")) or
        ($adapter.id == "claude-code" and .key == "structured_reviewing" and
         .value.output == "stream-json" and .value.schema_enforced == true)) and
      (.value.schema_enforced | type == "boolean")))
  ' "$adapter" >/dev/null 2>&1 || return 1
  if jq -r '[.auth_check_command.args[], (.invocation[]?.args[]?)] | .[]' "$adapter" 2>/dev/null |
    grep -oE '\{[^}]+\}' | grep -Ev '^\{(model|repo_root|schema_file|output_file|timeout_seconds|executor_sandbox)\}$' |
    grep -q .; then
    return 1
  fi
}

arkira_adapter_dir() {
  printf '%s' "${ARKIRA_ADAPTERS_DIR:-$ARKIRA_AI_ENGINEERING_DIR/adapters}"
}

arkira_adapter_file() {
  local provider=${1:-} file
  [[ "$provider" =~ ^[a-z0-9][a-z0-9-]*$ ]] || return 1
  file="$(arkira_adapter_dir)/$provider.json"
  [[ -f "$file" && ! -L "$file" ]] || return 1
  printf '%s' "$file"
}

arkira_adapter_is_verified_snapshot() {
  local adapter=$1 provider=$2 root manifest version
  local install_record record_entry install_path running_root
  if [[ "${ARKIRA_HARNESS_VERIFIED+x}" == x || "${ARKIRA_HARNESS_ROOT+x}" == x ]]; then
    [[ "${ARKIRA_HARNESS_VERIFIED:-}" == true ]] || return 1
    [[ -n "${ARKIRA_HARNESS_ROOT:-}" && -d "$ARKIRA_HARNESS_ROOT" && ! -L "$ARKIRA_HARNESS_ROOT" ]] || return 1
    root="$(cd -- "$ARKIRA_HARNESS_ROOT" && pwd -P)" || return 1
    version="${ARKIRA_HARNESS_VERSION:-}"
  else
    install_record="${CLAUDE_CONFIG_DIR:-${HOME:-}/.claude}/plugins/installed_plugins.json"
    jq -e '
      .version == 2 and
      (.plugins["arkira@arkira-labs-standards"] | type == "array" and length > 0)
    ' "$install_record" >/dev/null 2>&1 || return 1
    record_entry="$(jq -c '
      .plugins["arkira@arkira-labs-standards"] as $entries |
      (first($entries[] | select(.scope == "user")) // $entries[0])
    ' "$install_record" 2>/dev/null)" || return 1
    install_path="$(jq -r '.installPath // empty' <<<"$record_entry" 2>/dev/null)" || return 1
    [[ -n "$install_path" && -d "$install_path" && -r "$install_path" ]] || return 1
    root="$(cd -- "$install_path" && pwd -P)" || return 1
    running_root="$(cd -- "$ARKIRA_AI_ENGINEERING_DIR/.." && pwd -P)" || return 1
    [[ "$root" == "$running_root" ]] || return 1
    version="$(jq -r '.version // empty' <<<"$record_entry" 2>/dev/null)" || return 1
    [[ -n "$version" ]] || return 1
  fi
  [[ "$ARKIRA_AI_ENGINEERING_DIR" == "$root/ai-engineering" ]] || return 1
  [[ "$adapter" == "$root/ai-engineering/adapters/$provider.json" ]] || return 1
  [[ -f "$adapter" && ! -L "$adapter" ]] || return 1
  manifest="$root/.claude-plugin/plugin.json"
  [[ -f "$manifest" && ! -L "$manifest" && -r "$manifest" ]] || return 1
  jq -e --arg version "$version" \
    '.name == "arkira" and .version == $version' "$manifest" >/dev/null 2>&1 || return 1
  jq -e --arg id "$provider" '.id == $id' "$adapter" >/dev/null 2>&1
}

arkira_adapter_sha_is_trusted() {
  local adapter=$1 provider=$2 relative expected actual registry repo dev common
  [[ -f "$adapter" && ! -L "$adapter" ]] || return 1
  [[ -n "${ARKIRA_ADAPTERS_DIR:-}" ]] && return 0
  arkira_adapter_is_verified_snapshot "$adapter" "$provider" && return 0
  repo="$(arkira_repo_root)" || return 1
  if [[ -f "$repo/.claude-plugin/plugin.json" && ! -L "$repo/.claude-plugin/plugin.json" \
    && "$ARKIRA_AI_ENGINEERING_DIR" == "$repo/ai-engineering" ]]; then
    return 0
  fi
  # A development snapshot captured from the target repository, or from the
  # checkout a linked worktree target belongs to (a swarm unit), runs that
  # checkout's own adapter; trust it when the bytes still match the checkout.
  if [[ -n "${ARKIRA_HOME_DEV:-}" && -d "$ARKIRA_HOME_DEV" && ! -L "$ARKIRA_HOME_DEV" ]]; then
    dev="$(cd -- "$ARKIRA_HOME_DEV" && pwd -P)" || dev=
    common=
    if [[ -n "$dev" && "$dev" != "$repo" ]]; then
      common="$(git -C "$repo" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || common=
      if [[ "$common" == */.git && -d "${common%/.git}" ]]; then
        common="$(cd -- "${common%/.git}" && pwd -P)" || common=
      else
        common=
      fi
    fi
    if [[ -n "$dev" ]] && [[ "$dev" == "$repo" || "$dev" == "$common" ]] \
      && [[ -f "$dev/.claude-plugin/plugin.json" && ! -L "$dev/.claude-plugin/plugin.json" ]] \
      && [[ -f "$dev/ai-engineering/adapters/$provider.json" && ! -L "$dev/ai-engineering/adapters/$provider.json" ]] \
      && cmp -s -- "$adapter" "$dev/ai-engineering/adapters/$provider.json"; then
      return 0
    fi
  fi
  [[ "${ARKIRA_ALLOW_LOCAL_ADAPTER_OVERRIDE:-0}" == 1 ]] && {
    printf 'Arkira warning: local adapter override enabled for %s\n' "$provider" >&2
    return 0
  }
  registry="$repo/.arkira/sync-state.json"
  [[ -f "$registry" && ! -L "$registry" ]] || return 1
  relative="ai-engineering/adapters/$provider.json"
  expected="$(jq -r --arg path "$relative" '.files[$path].baseline_sha // empty' "$registry" 2>/dev/null)"
  [[ "$expected" =~ ^[0-9a-f]{64}$ ]] || return 1
  actual="$(shasum -a 256 "$adapter" | awk '{print $1}')"
  [[ "$actual" == "$expected" ]]
}

arkira_repo_root() {
  if [[ -n "${ARKIRA_REPO_ROOT:-}" ]]; then
    [[ -d "$ARKIRA_REPO_ROOT" && ! -L "$ARKIRA_REPO_ROOT" ]] || return 1
    (cd -- "$ARKIRA_REPO_ROOT" && pwd -P)
  else
    git rev-parse --show-toplevel 2>/dev/null
  fi
}

# The harness owns roles and models. A repository roles.json is no longer read, and skipping it
# silently would let the operator believe it is active, so its presence fails resolution.
arkira_reject_repo_role_config() {
  local repo config
  repo="$(arkira_repo_root)" || return 0
  config="$repo/.arkira/roles.json"
  [[ -e "$config" || -L "$config" ]] || return 0
  arkira_error 16 "$config is no longer read: roles and models come from the harness. Delete it; use /arkira-role set --user for a machine override"
}

# Only the per-machine override exists; without it the catalog applies.
arkira_role_config_file() {
  local user_home
  user_home="${ARKIRA_ROLE_HOME:-$HOME}"
  if [[ -f "$user_home/.arkira/roles.json" || -L "$user_home/.arkira/roles.json" ]]; then
    printf '%s' "$user_home/.arkira/roles.json"
    return 0
  fi
  return 1
}

# ARKIRA_MODEL_CATALOG is a test and development override, the same trust level as
# ARKIRA_ADAPTERS_DIR and ARKIRA_ROLE_HOME: whoever sets the environment already controls dispatch.
arkira_model_catalog_file() {
  printf '%s' "${ARKIRA_MODEL_CATALOG:-$ARKIRA_ROLE_RUNTIME_DIR/model-catalog.json}"
}

# Prints the object named $1 in the machine's models.json as JSON: "adopted" maps a catalog model
# ID to the model adopted in its place, "previous" maps an adopted ID to the one it replaced. The
# file is written only by model-adoption.sh. An absent file prints {}. A symlinked or malformed
# file, or any model ID outside the safe set, prints {} with one warning, so the catalog applies.
arkira_models_map() {
  local name=$1 file map
  file="${ARKIRA_ROLE_HOME:-$HOME}/.arkira/models.json"
  if [[ ! -e "$file" && ! -L "$file" ]]; then
    printf '{}'
    return 0
  fi
  if [[ -f "$file" && ! -L "$file" ]] && map="$(jq -ec --arg name "$name" '
      (.[$name] // {}) | select(type == "object") |
      select(all(.[]; type == "string" and test("^[A-Za-z0-9._-]+$")))' "$file" 2>/dev/null)"; then
    printf '%s' "$map"
    return 0
  fi
  printf 'Arkira warning: ignoring %s: it is a symlink, malformed, or names an unsafe model; using the model catalog\n' \
    "$file" >&2
  printf '{}'
}

# Prints the model adopted in place of catalog model $1, or $1 unchanged.
arkira_adopted_model() {
  jq -r --arg id "${1:-}" '.[$id] // $id' <<<"$(arkira_models_map adopted)"
}

# Prints the model that adopted model $1 replaced, or nothing.
arkira_previous_model() {
  jq -r --arg id "${1:-}" '.[$id] // empty' <<<"$(arkira_models_map previous)"
}

arkira_role_default() {
  jq -er --arg role "$1" --argjson adopted "$(arkira_models_map adopted)" \
    '.roles[$role] | [.provider, ($adopted[.model] // .model)] | @tsv' "$(arkira_model_catalog_file)"
}

arkira_mission_default_json() {
  jq -c --argjson adopted "$(arkira_models_map adopted)" \
    '{schema_version, roles: (.roles | map_values(.model = ($adopted[.model] // .model)))}' \
    "$(arkira_model_catalog_file)"
}

# Prints "<provider>\t<model>" for the reviewer to use when the Verifier's provider authored the
# candidate, or fails when the catalog names none.
arkira_review_alternate() {
  jq -er --arg provider "${1:-}" --argjson adopted "$(arkira_models_map adopted)" '
    .review_alternate[$provider] // empty
    | select((.provider | type == "string" and test("^[a-z0-9][a-z0-9-]*$")) and
             (.model | type == "string" and test("^[A-Za-z0-9._-]+$")))
    | [.provider, ($adopted[.model] // .model)] | @tsv' "$(arkira_model_catalog_file)" 2>/dev/null
}

arkira_role_required_capabilities() {
  case "$1" in
    planner) printf '%s\n' planning repo_reading ;;
    executor) printf '%s\n' code_editing test_execution ;;
    verifier) printf '%s\n' repo_reading structured_reviewing ;;
    *) return 1 ;;
  esac
}

arkira_host_has_capability() {
  case "$1" in planning|repo_reading|structured_reviewing) return 0 ;; *) return 1 ;; esac
}

arkira_validate_role_config_shape() {
  local config=$1
  [[ -f "$config" && ! -L "$config" ]] || return 1
  jq -e '
    . as $root |
    type == "object" and .schema_version == 1 and
    ($root.roles | type == "object") and
    (["planner", "executor", "verifier"] | all(. as $role |
      ($root.roles[$role] | type == "object") and
      ($root.roles[$role].provider | type == "string" and length > 0) and
      (($root.roles[$role].model? == null) or
        ($root.roles[$role].model | type == "string" and test("^[A-Za-z0-9._-]+$"))) and
      (($root.roles[$role].quick_model? == null) or
        ($root.roles[$role].quick_model | type == "string" and test("^[A-Za-z0-9._-]+$")))))
  ' "$config" >/dev/null 2>&1
}

arkira_validate_role_candidate() {
  local config=$1 role provider adapter required model quick_model
  arkira_validate_role_config_shape "$config" || return 16
  for role in planner executor verifier; do
    provider="$(jq -r --arg role "$role" '.roles[$role].provider' "$config")"
    model="$(jq -r --arg role "$role" '.roles[$role].model // empty' "$config")"
    quick_model="$(jq -r --arg role "$role" '.roles[$role].quick_model // empty' "$config")"
    [[ -z "$model" || "$model" =~ ^[A-Za-z0-9._-]+$ ]] || return 16
    [[ -z "$quick_model" || "$quick_model" =~ ^[A-Za-z0-9._-]+$ ]] || return 16
    if [[ "$provider" == host-session ]]; then
      while IFS= read -r required; do
        arkira_host_has_capability "$required" || return 12
      done < <(arkira_role_required_capabilities "$role")
    else
      adapter="$(arkira_adapter_file "$provider")" || return 11
      arkira_validate_adapter_file "$adapter" || return 11
      while IFS= read -r required; do
        jq -e --arg capability "$required" '.capabilities | index($capability) != null' \
          "$adapter" >/dev/null || return 12
      done < <(arkira_role_required_capabilities "$role")
    fi
  done
}

arkira_role_config_error() {
  local config=$1 rc
  if [[ -L "$config" ]]; then printf 'roles.json must not be a symlink'; return; fi
  if ! jq -e . "$config" >/dev/null 2>&1; then printf 'roles.json is malformed JSON'; return; fi
  if [[ "$(jq -r '.schema_version // empty' "$config")" != 1 ]]; then
    printf 'roles.json schema_version must be 1'
    return
  fi
  arkira_validate_role_candidate "$config" >/dev/null 2>&1
  rc=$?
  case "$rc" in
    11) printf 'roles.json references an unknown or invalid provider' ;;
    12) printf 'roles.json assigns a provider without the role capabilities' ;;
    16) printf 'roles.json has an invalid role, provider, or model shape' ;;
    *) printf 'roles.json is invalid' ;;
  esac
}

arkira_backup_invalid_role_config() {
  local repo=$1 current="$1/.arkira/roles.json"
  [[ -f "$current" && ! -L "$current" ]] || return 1
  arkira_atomic_copy "$repo" ".arkira/roles.json.corrupt" "$current"
}

arkira_write_role_config() {
  local repo=$1 source=$2 target="$1/.arkira/roles.json"
  [[ -f "$source" && ! -L "$source" ]] || return 1
  chmod 600 "$source" || return 1
  if [[ -e "$target" || -L "$target" ]]; then
    arkira_atomic_copy "$repo" ".arkira/roles.json" "$source"
  else
    arkira_atomic_copy_new_with_identity "$repo" ".arkira/roles.json" "$source" >/dev/null
  fi
}

arkira_resolve_role() {
  local role=${1:-} field=${2:-provider} config provider model quick_model='' adapter='' required
  case "$role" in planner|executor|verifier) ;; *) arkira_error 16 "unknown role; use planner, executor, or verifier"; return ;; esac
  arkira_reject_repo_role_config || return
  if config="$(arkira_role_config_file 2>/dev/null)"; then
    arkira_validate_role_config_shape "$config" || {
      arkira_error 16 "invalid $config; run arkira-role doctor or reset --user"
      return
    }
    provider="$(jq -r --arg role "$role" '.roles[$role].provider' "$config")"
    model="$(jq -r --arg role "$role" '.roles[$role].model // empty' "$config")"
    quick_model="$(jq -r --arg role "$role" '.roles[$role].quick_model // empty' "$config")"
  else
    IFS=$'\t' read -r provider model <<<"$(arkira_role_default "$role")"
  fi
  if [[ "$provider" == host-session ]]; then
    while IFS= read -r required; do
      arkira_host_has_capability "$required" || {
        arkira_error 12 "host-session lacks $required for $role; choose a capable provider"
        return
      }
    done < <(arkira_role_required_capabilities "$role")
    model=""
    quick_model=""
  else
    adapter="$(arkira_adapter_file "$provider")" || {
      arkira_error 11 "unknown provider $provider; install or configure a known adapter"
      return
    }
    arkira_validate_adapter_file "$adapter" || {
      arkira_error 11 "invalid adapter $provider; restore the canonical adapter"
      return
    }
    while IFS= read -r required; do
      jq -e --arg capability "$required" '.capabilities | index($capability) != null' "$adapter" >/dev/null || {
        arkira_error 12 "$provider lacks $required for $role; choose a capable provider"
        return
      }
    done < <(arkira_role_required_capabilities "$role")
    if [[ -z "$model" ]]; then
      model="$(jq -r '.default_model // empty' "$adapter")"
    fi
    if [[ -z "$quick_model" ]]; then quick_model=$model; fi
    [[ -z "$model" || "$model" =~ ^[A-Za-z0-9._-]+$ ]] \
      && [[ -z "$quick_model" || "$quick_model" =~ ^[A-Za-z0-9._-]+$ ]] || {
      arkira_error 16 "unsafe model in roles.json; use letters, digits, dot, underscore, or hyphen"
      return
    }
  fi
  case "$field" in
    provider) printf '%s' "$provider" ;;
    model) printf '%s' "$model" ;;
    quick_model) printf '%s' "$quick_model" ;;
    snapshot)
      adapter=${adapter//%/%25}
      adapter=${adapter//$'\t'/%09}
      adapter=${adapter//$'\n'/%0A}
      printf 'x%s\tx%s\tx%s' "$provider" "$model" "$adapter"
      ;;
    *) arkira_error 16 "unknown role field $field; use provider, model, or quick_model" ;;
  esac
}

arkira_resolve_effort() {
  local adapter=${1:-} capability=${2:-}
  [[ -f "$adapter" && ! -L "$adapter" ]] || return 1
  jq -r --arg capability "$capability" '
    (.invocation[$capability].args // []) as $args |
    ($args | index("--effort")) as $flag |
    if $flag != null and ($args[$flag + 1] | type) == "string" then $args[$flag + 1]
    else
      ([range(0; $args | length) as $index |
        select($args[$index] == "-c") | $args[$index + 1] |
        select(type == "string" and startswith("model_reasoning_effort="))][0] // "") |
      sub("^model_reasoning_effort=\\\"?"; "") | sub("\\\"?$"; "")
    end
  ' "$adapter"
}

arkira_effort_supported() {
  local adapter=${1:-} effort=${2:-}
  [[ -f "$adapter" && ! -L "$adapter" && -n "$effort" ]] || return 1
  jq -e --arg effort "$effort" '
    (.supported_efforts | type == "array" and length > 0) and
    (.supported_efforts | index($effort) != null)
  ' "$adapter" >/dev/null 2>&1
}

# shellcheck disable=SC1091  # Resolved relative to this runtime at execution.
. "$ARKIRA_ROLE_RUNTIME_DIR/tier-routing.sh"

# Optional NAME=value arguments after the adapter are the invocation env, applied to this check only.
arkira_auth_preflight() {
  local adapter=$1 executable arg
  shift
  local -a command_args=() prefix=()
  [[ "$#" -eq 0 ]] || prefix=(env "$@")
  executable="$(jq -r '.auth_check_command.executable' "$adapter")"
  command -v "$executable" >/dev/null 2>&1 || {
    arkira_error 13 "provider binary $executable is missing; install it and retry"
    return
  }
  while IFS= read -r arg; do command_args+=("$arg"); done < <(jq -r '.auth_check_command.args[]' "$adapter")
  if [[ "${#command_args[@]}" -gt 0 ]]; then
    ${prefix[@]+"${prefix[@]}"} "$executable" "${command_args[@]}" >/dev/null 2>&1
  else
    ${prefix[@]+"${prefix[@]}"} "$executable" >/dev/null 2>&1
  fi || {
    arkira_error 10 "provider is not authenticated; complete its login flow and retry"
    return
  }
}

# The Verifier's CODEX_HOME, so a review loads none of the operator's Codex context. Its only
# managed entry is auth.json, a symlink to the operator's auth; tokens are never copied, and a
# link that something replaced fails closed rather than being repaired. Needs receipt-lib.sh.
arkira_codex_review_home() {
  local source="${CODEX_HOME:-$HOME/.codex}/auth.json" home link target
  # Callers run from different directories, so a relative CODEX_HOME is ambiguous and fails closed.
  [[ -z "${CODEX_HOME:-}" || "$CODEX_HOME" == /* ]] && [[ -f "$source" ]] || {
    arkira_error 10 "provider is not authenticated; complete its login flow and retry"
    return
  }
  home="$(arkira_private_dir "$(arkira_receipt_runtime_root)" codex-review-home)" || return 1
  link="$home/auth.json"
  # A concurrent review may win the ln race, so the link is always verified afterwards.
  [[ -e "$link" || -L "$link" ]] || ln -s "$source" "$link" 2>/dev/null || true
  # The x sentinel keeps the trailing newlines that $(...) would strip from the link target.
  target="$(readlink "$link" 2>/dev/null; printf x)"
  if [[ ! -L "$link" || "$target" != "$source"$'\nx' || ! "$link" -ef "$source" ]]; then
    arkira_error 10 "Codex review home auth is no longer linked to $source; remove $link and run the review again."
    return
  fi
  printf '%s' "$home"
}

# Prints invocation.<capability>.env as NUL-separated NAME=value with placeholders resolved.
# Validation keeps newline and NUL out of env, so one entry is one jq line. On failure nothing prints.
arkira_build_env() (
  # A subshell keeps the shopt local. Bash 5.2 patsub_replacement treats & in the replacement
  # as the match, and bash 3.2 keeps quotes in a quoted replacement literally, so it stays bare.
  shopt -u patsub_replacement 2>/dev/null || true
  local adapter=$1 capability=$2 lines entry home=''
  lines="$(jq -r --arg c "$capability" '.invocation[$c].env // {} | to_entries[] | "\(.key)=\(.value)"' "$adapter")" || return 1
  if [[ "$lines" == *'{codex_review_home}'* ]]; then
    home="$(arkira_codex_review_home)" || return
  fi
  [[ -z "$lines" ]] || while IFS= read -r entry; do
    printf '%s\0' "${entry//\{codex_review_home\}/$home}"
  done <<< "$lines"
)

# Claude Code settings that confine a code-writing provider to the checkout: OS sandbox with no
# unsandboxed retry, no network, and no writes to any git directory the checkout uses. A linked
# worktree has two, and Claude Code otherwise allows the shared one so that commits work. Hooks
# run outside the sandbox, so they are off; the adapter also loads no setting files, so a
# repository cannot add hooks, directories, or allow rules. pnpm would switch to the repo's pinned
# version, which needs a lock in its global store; the env keeps it on the installed pnpm.
arkira_executor_sandbox_settings() {
  local repo_root=$1 git_dir common_dir pointer='' routing tmp_dir darwin_tmp=''
  # Bash suites mktemp under TMPDIR; the sandbox denies it unless it is listed by physical path.
  # macOS mktemp without a template ignores TMPDIR and uses the per-user temp dir, so allow both.
  tmp_dir="$(cd -- "${TMPDIR:-/tmp}" && pwd -P)" || return 1
  darwin_tmp="$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null)" &&
    darwin_tmp="$(cd -- "$darwin_tmp" 2>/dev/null && pwd -P)" || darwin_tmp=''
  git_dir="$(git -C "$repo_root" rev-parse --absolute-git-dir 2>/dev/null)" || return 1
  common_dir="$(git -C "$repo_root" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 1
  git_dir="$(cd -- "$git_dir" && pwd -P)" || return 1
  common_dir="$(cd -- "$common_dir" && pwd -P)" || return 1
  # A linked worktree's .git is a pointer file naming its git directory; rewriting it would
  # redirect which repository the checkout belongs to.
  if [[ -f "$repo_root/.git" && ! -L "$repo_root/.git" ]]; then
    pointer="$(cd -- "$repo_root" && pwd -P)/.git" || return 1
  fi
  # Role routing is operator-owned; an Executor that rewrote it would choose its own Verifier.
  routing="$(cd -- "$repo_root" && pwd -P)/.arkira/roles.json" || return 1
  jq -nc --arg a "$git_dir" --arg b "$common_dir" --arg p "$pointer" --arg r "$routing" \
    --arg t "$tmp_dir" --arg u "$darwin_tmp" '
    ([$a, $b] | unique) as $dirs | ([$p] | map(select(length > 0)) + [$r]) as $files |
    ([$t] + ([$u] | map(select(length > 0 and . != $t)))) as $tmps |
    {disableAllHooks:true,
     env:{npm_config_manage_package_manager_versions:"false"},
     sandbox:{enabled:true, allowUnsandboxedCommands:false, failIfUnavailable:true,
      autoAllowBashIfSandboxed:true,
      network:{allowedDomains:[], strictAllowlist:true, allowLocalBinding:true},
      filesystem:{allowWrite:$tmps,denyWrite:($dirs + $files)}},
     permissions:{deny:([$dirs[] | ("Edit(/" + . + "/**)")] + [$files[] | ("Edit(/" + . + ")")])}}'
}

arkira_build_command() {
  local adapter=$1 capability=$2 model=$3 repo_root=$4 schema_file=$5 output_file=$6 timeout=$7
  local executable arg previous="" skip_model_value=0 provider schema_value sandbox_settings
  provider="$(jq -r '.id' "$adapter")"
  schema_value=$schema_file
  if [[ "$provider" == claude-code && -n "$schema_file" ]]; then
    schema_value="$(jq -c . "$schema_file")" || return 1
  fi
  executable="$(jq -r --arg capability "$capability" '.invocation[$capability].executable // empty' "$adapter")"
  [[ -n "$executable" ]] || return 1
  printf '%s\0' "$executable"
  while IFS= read -r arg; do
    if [[ -z "$model" && "$arg" == "{model}" && ( "$previous" == -m || "$previous" == --model ) ]]; then
      skip_model_value=1
      previous=$arg
      continue
    fi
    if [[ -z "$model" && ( "$arg" == -m || "$arg" == --model ) ]]; then
      previous=$arg
      continue
    fi
    if [[ "$skip_model_value" -eq 1 ]]; then skip_model_value=0; fi
    arg="${arg//\{model\}/$model}"
    arg="${arg//\{repo_root\}/$repo_root}"
    arg="${arg//\{schema_file\}/$schema_value}"
    arg="${arg//\{output_file\}/$output_file}"
    arg="${arg//\{timeout_seconds\}/$timeout}"
    if [[ "$arg" == *'{executor_sandbox}'* ]]; then
      sandbox_settings="$(arkira_executor_sandbox_settings "$repo_root")" || return 1
      arg="${arg//\{executor_sandbox\}/$sandbox_settings}"
    fi
    printf '%s\0' "$arg"
    previous=$arg
  done < <(jq -r --arg capability "$capability" '.invocation[$capability].args[]' "$adapter")
}

# Normalize provider token usage out of the raw provider envelope before the envelope is discarded.
# Two shapes are handled: Anthropic-style input_tokens/output_tokens and OpenAI-style
# prompt_tokens/completion_tokens. A provider that reports nothing is recorded as reporting nothing.
# Counts are never estimated, derived, or synthesized.
# Cache fields are carried through because a provider that caches its prompt reports a tiny
# input_tokens; recording that alone would understate real cost in a qualification report.
arkira_extract_usage() {
  local raw=${1:-}
  local unreported='{"status":"not_reported_by_provider","input_tokens":null,"output_tokens":null,"cache_read_input_tokens":null,"cache_creation_input_tokens":null}'
  local normalized=""
  [[ -f "$raw" && -s "$raw" ]] || { printf '%s' "$unreported"; return 0; }
  # Codex --json emits one turn.completed per turn. Its input_tokens includes cached input, so
  # input_tokens is stored net of cached_input_tokens to keep the Anthropic meaning.
  normalized="$(jq -c -s '
    def number_or_null($value): if ($value | type) == "number" then $value else null end;
    def sum_or_null($values): ($values | map(numbers)) as $n | if ($n | length) == 0 then null else ($n | add) end;
    [.[] | select(type == "object" and .type == "turn.completed" and (.usage | type) == "object") | .usage]
      as $turns |
    if ($turns | length) > 0 then
      sum_or_null($turns | map(.input_tokens)) as $turn_input |
      sum_or_null($turns | map(.cached_input_tokens)) as $turn_cached |
      sum_or_null($turns | map(.output_tokens)) as $turn_output |
      (if $turn_input == null then null else $turn_input - ($turn_cached // 0) end) as $input |
      if $input == null and $turn_output == null and $turn_cached == null
      then {status:"not_reported_by_provider",input_tokens:null,output_tokens:null,
        cache_read_input_tokens:null,cache_creation_input_tokens:null}
      else {status:"reported",input_tokens:$input,output_tokens:$turn_output,
        cache_read_input_tokens:$turn_cached,cache_creation_input_tokens:null} end
    else
    (.[0] // {}) as $envelope |
    (if ($envelope | type) == "object" then $envelope else {} end) as $root |
    ($root.usage // $root.response.usage // $root.message.usage // {}) as $raw_usage |
    (if ($raw_usage | type) == "object" then $raw_usage else {} end) as $usage |
    (if ($usage.input_tokens | type) == "number" then $usage.input_tokens
     elif ($usage.prompt_tokens | type) == "number" then $usage.prompt_tokens
     else null end) as $input |
    (if ($usage.output_tokens | type) == "number" then $usage.output_tokens
     elif ($usage.completion_tokens | type) == "number" then $usage.completion_tokens
     else null end) as $output |
    number_or_null($usage.cache_read_input_tokens) as $cache_read |
    number_or_null($usage.cache_creation_input_tokens) as $cache_creation |
    if $input == null and $output == null and $cache_read == null and $cache_creation == null
    then {status:"not_reported_by_provider",input_tokens:null,output_tokens:null,
      cache_read_input_tokens:null,cache_creation_input_tokens:null}
    else {status:"reported",input_tokens:$input,output_tokens:$output,
      cache_read_input_tokens:$cache_read,cache_creation_input_tokens:$cache_creation} end
    end
  ' "$raw" 2>/dev/null)" || normalized=""
  if printf '%s' "$normalized" | jq -e -s \
    'length == 1 and (.[0] | type) == "object"' >/dev/null 2>&1; then
    printf '%s' "$normalized"
  else
    printf '%s' "$unreported"
  fi
}

# Emits the timeout watcher program. Extracted so the owning suite can start the real watcher
# against an owner it is not a child of, which is how the startup race is tested.
arkira_timeout_watcher_program() {
  cat <<'PERL'
use strict;
use warnings;
my ($seconds, $pgid, $marker_path, $owner) = @ARGV;
my $deadline = time + $seconds;
while (1) {
  exit 0 if getppid() != $owner;
  # Provider leader reaped: nothing to time out, so do not depend on the owner's kill.
  exit 0 unless kill 0, $pgid;
  my $left = $deadline - time;
  last if $left <= 0;
  sleep($left > 1 ? 1 : $left);
}
exit 0 if getppid() != $owner;
open my $handle, ">", $marker_path or exit 1;
close $handle;
kill "TERM", -$pgid;
select undef, undef, undef, 1;
kill "KILL", -$pgid;
PERL
}

arkira_run_with_timeout() {
  local stdout_path=$1 stderr_path=$2 timeout_seconds=$3 stdin_path=$4 pid watcher status marker owner program
  local attempts=0 job_control=+m
  shift 4
  marker="$(mktemp "${TMPDIR:-/tmp}/arkira-timeout.XXXXXX")" || return 1
  rm -f -- "$marker"
  # Under set -m the job leads its own group, so util-linux setsid forks and exits
  # and $! names a dead PID (issue #463). Job control stays off until $! is read.
  [[ $- == *m* ]] && job_control=-m
  set +m
  if type -P setsid >/dev/null 2>&1; then
    command setsid "$@" < "$stdin_path" > "$stdout_path" 2> "$stderr_path" &
  elif command -v perl >/dev/null 2>&1; then
    perl -MPOSIX -e 'POSIX::setsid() or die "setsid failed: $!"; exec @ARGV' -- \
      "$@" < "$stdin_path" > "$stdout_path" 2> "$stderr_path" &
  else
    printf 'Arkira error 13: setsid or perl is required for process isolation\n' >&2
    set "$job_control"
    return 13
  fi
  pid=$!
  set "$job_control"
  ARKIRA_ACTIVE_PGID=$pid
  # Bash 3.2 has no BASHPID. exec avoids a second fork that could report the ephemeral
  # command-substitution shell instead of the owning shell.
  owner=$(exec sh -c 'echo $PPID')
  program="$(arkira_timeout_watcher_program)"
  (
    trap - EXIT
    exec perl -e "$program" \
      "$timeout_seconds" "$pid" "$marker" "$owner"
  ) &
  watcher=$!
  if wait "$pid"; then status=0; else status=$?; fi
  # The provider's own children (a dev server, say) outlive it in its group.
  kill -TERM "-$pid" 2>/dev/null || true
  kill "$watcher" 2>/dev/null || true
  wait "$watcher" 2>/dev/null || true
  while kill -0 "-$pid" 2>/dev/null && [[ "$attempts" -lt 20 ]]; do
    sleep 0.1
    attempts=$((attempts + 1))
  done
  kill -KILL "-$pid" 2>/dev/null || true
  ARKIRA_ACTIVE_PGID=""
  if [[ -e "$marker" ]]; then
    rm -f -- "$marker"
    return 14
  fi
  rm -f -- "$marker"
  return "$status"
}

arkira_stop_active_process_group() {
  if [[ "$ARKIRA_ACTIVE_PGID" =~ ^[1-9][0-9]*$ ]]; then
    kill -TERM "-$ARKIRA_ACTIVE_PGID" 2>/dev/null || true
    sleep 1
    kill -KILL "-$ARKIRA_ACTIVE_PGID" 2>/dev/null || true
    ARKIRA_ACTIVE_PGID=""
  fi
}
