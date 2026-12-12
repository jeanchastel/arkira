#!/usr/bin/env bash
set -uo pipefail

ARKIRA_TASK_CONTRACT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
ARKIRA_TASK_CONTRACT_SCHEMA="$ARKIRA_TASK_CONTRACT_DIR/schemas/task-contract.json"
# shellcheck disable=SC1091  # Resolved relative to this runtime at execution.
. "$ARKIRA_TASK_CONTRACT_DIR/role-runtime.sh"
# shellcheck source=ai-engineering/runtime/receipt-lib.sh
. "$ARKIRA_TASK_CONTRACT_DIR/receipt-lib.sh"

# Names the rule arkira_validate_relative_path applied, for the error message.
arkira_task_contract_path_rule() {
  case "$1" in
    '') printf 'empty path' ;;
    /*) printf 'absolute path' ;;
    ..|../*|*/../*|*/..) printf 'parent segment' ;;
    .|./*) printf 'current-directory segment' ;;
    *//*|*/) printf 'empty segment' ;;
    .git|.git/*|*/.git|*/.git/*) printf '.git segment' ;;
    *) printf 'control character' ;;
  esac
}

# Scope entries with one trailing slash dropped, so "src/lib/" matches as "src/lib".
arkira_task_contract_scope() {
  jq -r --arg key "$2" '.scope[$key][] | sub("/$"; "")' "$1"
}

arkira_task_contract_validate() {
  local contract=${1:-} path ui_mode review_url focused_check repo suite_id
  [[ -f "$contract" && ! -L "$contract" ]] || {
    arkira_error 16 "task contract must be a regular non-symlink file"
    return
  }
  jq -e -s 'length == 1 and (.[0] | type) == "object"' "$contract" >/dev/null 2>&1 || {
    arkira_error 16 "task contract must contain one JSON object"
    return
  }
  [[ "$(jq -r '.schema_version // empty' "$contract")" == 2 ]] || {
    arkira_error 16 "new dispatch requires task contract schema version 2"
    return
  }
  # Checked before the schema so the error names the entry. A line break would
  # split one entry into two when a consumer reads scope line by line.
  path="$(jq -r 'first((.scope.allowed, .scope.protected, .scope.adopted) | arrays | .[] | strings
    | select(. == "" or test("[\r\n]")) | "\(@json) (\(if . == "" then "empty path" else "line break" end))") // empty' "$contract")"
  [[ -z "$path" ]] || {
    arkira_error 16 "task contract scope contains an unsafe path: $path"
    return
  }
  while IFS= read -r path; do
    [[ "$path" != *[*?]* ]] || {
      arkira_error 16 "task contract scope entry '$path': scope entries are literal paths or directory prefixes and glob characters are not supported"
      return
    }
  done < <(jq -r '(.scope.allowed, .scope.protected, .scope.adopted) | arrays | .[] | strings' "$contract")
  arkira_validate_json_schema "$ARKIRA_TASK_CONTRACT_SCHEMA" "$contract" || {
    arkira_error 16 "task contract does not match its schema"
    return
  }
  focused_check="$(jq -r '.verification.focused_check' "$contract")"
  case "$focused_check" in
    *run-all-tests.sh*)
      if [[ "$focused_check" =~ run-all-tests\.sh[[:space:]]+--suite[[:space:]]+([^[:space:]]+)[[:space:]]*$ ]]; then
        suite_id="${BASH_REMATCH[1]}"
        repo="$(arkira_repo_root)" || {
          arkira_error 16 "task contract focused_check names a suite but the repository root could not be resolved"
          return
        }
        if [[ ! -f "$repo/scripts/test-suites.tsv" ]] \
          || ! awk -F'\t' -v id="$suite_id" '$1 == id { found = 1 } END { exit !found }' "$repo/scripts/test-suites.tsv"; then
          arkira_error 16 "task contract focused_check names an unregistered suite id; see scripts/test-suites.tsv"
          return
        fi
      else
        arkira_error 16 "task contract focused_check: run-all-tests.sh may appear only once, as the final run-all-tests.sh --suite <id> command naming a suite in scripts/test-suites.tsv; other mentions (for example, file arguments) are not allowed"
        return
      fi
      ;;
  esac
  # One trailing slash on a directory prefix is dropped, as the canonical form does.
  while IFS= read -r path; do
    case "${path%/}" in
      .git|.git/*|*/.git|*/.git/*) ;;
      *) arkira_validate_relative_path "${path%/}" && continue ;;
    esac
    arkira_error 16 "task contract scope contains an unsafe path: \"$path\" ($(arkira_task_contract_path_rule "${path%/}"))"
    return
  done < <(jq -r '.scope.allowed[], .scope.protected[], .scope.adopted[]' "$contract")
  ui_mode="$(jq -r '.ui.mode' "$contract")"
  review_url="$(jq -r '.ui.review_url' "$contract")"
  case "$ui_mode" in
    local-review)
      [[ "$(jq '.ui.dev_command | length' "$contract")" -gt 0 ]] || {
        arkira_error 16 "local review requires a nonempty argv dev command"
        return
      }
      [[ "$review_url" =~ ^http://(localhost|127\.0\.0\.1)(:[1-9][0-9]{0,4})?(/.*)?$ ]] || {
        arkira_error 16 "local review URL must use localhost or 127.0.0.1"
        return
      }
      ;;
    none|inspect)
      [[ "$(jq '.ui.dev_command | length' "$contract")" -eq 0 && -z "$review_url" ]] || {
        arkira_error 16 "non-running UI modes require an empty dev command and review URL"
        return
      }
      ;;
    browser)
      if [[ -n "$review_url" && ! "$review_url" =~ ^http://(localhost|127\.0\.0\.1)(:[1-9][0-9]{0,4})?(/.*)?$ ]]; then
        arkira_error 16 "browser review URL must use localhost or 127.0.0.1"
        return
      fi
      ;;
  esac
}

arkira_task_contract_render() {
  local contract=${1:-}
  arkira_task_contract_validate "$contract" || return
  local writing=${ARKIRA_WRITING_SYSTEM:-$HOME/Workspace/shared/writing-system/WRITING-SYSTEM.md}
  local writing_line=
  if [[ -f "$writing" ]]; then
    writing_line="writing-system: any copy you write (UI text, messages, docs) follows $writing; pick its mode, and run python3 $(dirname -- "$writing")/slop_lint.py --mode <mode> <file> on changed prose files"
  fi
  jq -r --arg writing "$writing_line" '
    "\(.objective)\n\n" +
    "## Accept\n" + (.acceptance | map("- " + .) | join("\n")) + "\n\n" +
    "## Non-goals\n" + (.non_goals | map("- " + .) | join("\n")) + "\n\n" +
    "## Scope\n" +
    "allow: \(.scope.allowed | if length == 0 then "none" else join(", ") end)\n" +
    "protect: \(.scope.protected | if length == 0 then "none" else join(", ") end)\n" +
    "adopt: \(.scope.adopted | if length == 0 then "none" else join(", ") end)\n\n" +
    "## Verify\n" +
    "tier: \(.verification.tier)\n" +
    "check: \(.verification.focused_check)\n" +
    "ui: \(.ui.mode |
      if . == "none" then "none"
      elif . == "inspect" then "inspect, check the rendered journey without a browser pass"
      elif . == "local-review" then "local-review, pause for exact-candidate operator acceptance"
      else "browser, one desktop and one mobile viewport over the changed journey only"
      end)\n" +
    "dev: \(.ui.dev_command | @json)\n" +
    "review: \(.ui.review_url | if length == 0 then "none" else . end)\n\n" +
    "## Run\n" +
    "harness: \(.harness.sha) v\(.harness.version) \(.harness.channel) \(.harness.content_digest)\n" +
    "model: \(.dispatch.model)\n" +
    "effort: \(.dispatch.effort)\n\n" +
    "## Skills\n" +
    (["ponytail"] + (.skills | map(select(. != "ponytail"))) |
      map(
        if . == "ponytail" then
          "ponytail: smallest change that is effective and safe; reuse what exists; no speculative abstraction, option, or edge-case guard without a realistic trigger. When a task answers a review finding, make the smallest change that removes the real risk; prefer deleting code or documenting a known limit over adding a guard."
        elif . == "caveman" then
          "caveman: terse output; no narration; read only what the task needs"
        elif . == "base-ui" then
          "base-ui: Base UI primitives for new interface work; keep an existing design system"
        elif . == "vercel" then
          "vercel: current official Vercel and Next.js documentation for version-specific claims"
        elif . == "impeccable" then
          "impeccable: material UI needs interaction, accessibility, keyboard, loading, empty, error, and responsive states"
        else . end
      ) + ["code-quality: code you write follows code-quality-standard.md and naming-standard.md; cite their rules by section and name"]
      + (if $writing == "" then [] else [$writing] end) | join("\n"))
  ' "$contract"
}

# Bound contracts store scope entries without a trailing slash, so every
# consumer of a loaded contract matches directory prefixes the same way. A scope
# string with a line break has no canonical form, so it cannot be bound.
arkira_task_contract_canonical() {
  jq -S -c 'if any(.scope[][]; test("[\r\n]")) then error("scope entry contains a line break")
    else .scope |= map_values(map(sub("/$"; ""))) end' "${1:-}"
}

arkira_task_contract_digest() {
  arkira_task_contract_canonical "${1:-}" | arkira_receipt_sha256
}

arkira_task_contract_store_dir() {
  [[ "${1:-}" =~ ^[a-f0-9]{64}$ ]] || return 1
  arkira_private_dir "$(arkira_receipt_runtime_root)" "contracts/$1"
}

arkira_task_contract_bind() {
  local repo=${1:-} contract=${2:-} canonical digest identity directory target document
  arkira_task_contract_validate "$contract" || return
  canonical="$(arkira_task_contract_canonical "$contract")" || return 1
  digest="$(printf '%s\n' "$canonical" | arkira_receipt_sha256)" || return 1
  identity="$(arkira_receipt_repo_identity "$repo")" || return 1
  directory="$(arkira_task_contract_store_dir "$identity")" || return 1
  target="$directory/$digest.json"
  [[ ! -L "$target" ]] || return 1
  if [[ -e "$target" ]]; then
    [[ -f "$target" ]] || return 1
    arkira_task_contract_load "$repo" "$digest" >/dev/null || return 1
    printf '%s\n' "$digest"
    return 0
  fi
  document="$(jq -cn --arg repo_identity "$identity" --arg contract_digest "$digest" \
    --argjson contract "$canonical" \
    '{schema_version:1,repo_identity:$repo_identity,contract_digest:$contract_digest,contract:$contract}')" || return 1
  [[ ! -e "$target" && ! -L "$target" ]] || return 1
  arkira_write_json_atomic "$target" "$document" || return 1
  printf '%s\n' "$digest"
}

arkira_task_contract_load() {
  local repo=${1:-} digest=${2:-} identity directory target canonical actual
  [[ "$digest" =~ ^[a-f0-9]{64}$ ]] || return 1
  identity="$(arkira_receipt_repo_identity "$repo")" || return 1
  directory="$(arkira_task_contract_store_dir "$identity")" || return 1
  target="$directory/$digest.json"
  [[ -f "$target" && ! -L "$target" ]] || return 1
  jq -e --arg identity "$identity" --arg digest "$digest" '
    .schema_version == 1 and .repo_identity == $identity and
    .contract_digest == $digest and (.contract | type == "object")
  ' "$target" >/dev/null 2>&1 || return 1
  canonical="$(jq -S -c '.contract' "$target" 2>/dev/null)" || return 1
  actual="$(printf '%s\n' "$canonical" | arkira_receipt_sha256)" || return 1
  [[ "$actual" == "$digest" ]] || return 1
  printf '%s\n' "$canonical"
}

arkira_task_contract_usage() {
  printf 'usage: task-contract.sh validate|render <file> | bind|load <repo> <file-or-digest>\n' >&2
  return 2
}

arkira_task_contract_main() {
  local command=${1:-}
  case "$command" in
    validate) [[ "$#" -eq 2 ]] || { arkira_task_contract_usage; return; }; arkira_task_contract_validate "$2" ;;
    render) [[ "$#" -eq 2 ]] || { arkira_task_contract_usage; return; }; arkira_task_contract_render "$2" ;;
    bind) [[ "$#" -eq 3 ]] || { arkira_task_contract_usage; return; }; arkira_task_contract_bind "$2" "$3" ;;
    load) [[ "$#" -eq 3 ]] || { arkira_task_contract_usage; return; }; arkira_task_contract_load "$2" "$3" ;;
    *) arkira_task_contract_usage ;;
  esac
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then arkira_task_contract_main "$@"; fi
