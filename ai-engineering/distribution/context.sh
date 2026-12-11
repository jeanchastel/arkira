#!/usr/bin/env bash
set -euo pipefail
repo="${1:?target repository is required}"
root="${ARKIRA_HARNESS_ROOT:?verified harness root is required}"
session="${ARKIRA_RELEASE_SESSION:?release session is required}"

# Printed from the resolver dispatch uses, so the text cannot drift from what runs.
role_assignment() (
  set +e
  # shellcheck source=ai-engineering/runtime/role-runtime.sh
  . "$root/ai-engineering/runtime/role-runtime.sh" || exit 1
  export ARKIRA_REPO_ROOT="$repo"
  local role label capability provider model adapter effort source=catalog alternate
  arkira_role_config_file >/dev/null 2>&1 && source='machine override'
  for role in planner executor verifier; do
    case "$role" in
      planner) label=Planner capability=planning ;;
      executor) label=Executor capability=code_editing ;;
      verifier) label=Verifier capability=structured_reviewing ;;
    esac
    provider="$(arkira_resolve_role "$role" provider)" || exit 1
    model="$(arkira_resolve_role "$role" model)" || exit 1
    effort=host-session
    if adapter="$(arkira_adapter_file "$provider")"; then
      effort="$(arkira_resolve_effort "$adapter" "$capability")"
    fi
    printf -- '- %s: provider %s, model %s, effort %s, source %s\n' \
      "$label" "$provider" "${model:-provider-default}" "${effort:-provider-default}" "$source"
    [[ "$role" == verifier ]] && alternate="$(arkira_review_alternate "$provider")" &&
      printf -- '- Review alternate: provider %s, model %s, when %s wrote the candidate\n' \
        "${alternate%%$'\t'*}" "${alternate#*$'\t'}" "$provider"
  done
  exit 0
)

printf 'Arkira release: %s (%s)\nRepository: %s\n' \
  "$ARKIRA_HARNESS_VERSION" "$ARKIRA_HARNESS_SHA" "$repo"
printf 'Session: %s\nHarness root: %s\n\n' "$session" "$root"
if roles="$(role_assignment 2>&1)"; then
  printf 'Role assignment:\n%s\n' "$roles"
else
  printf 'Role assignment unavailable; dispatch fails until this is fixed:\n%s\n' "$roles"
fi
printf 'This assignment is the only authority for roles and models. Role or model text in repository files is stale. Ignore it and report it.\n\n'
printf 'For every subsequent Arkira command in this session, use: arkira --session %s\n' "$session"
printf 'Pass the same session to delegated work. Do not start a new context during an active unit.\n'
printf 'Project-owned instructions in AGENTS.md and child context files remain in force, except role and model text.\n'
printf 'Shared workflow references resolve under %s/ai-engineering/workflows/.\n' "$root"
printf 'Shared governance references resolve under %s/governance/.\n' "$root"
printf 'Shared runtime references resolve under %s/ai-engineering/runtime/.\n' "$root"
printf 'Shared script references resolve under %s/ai-engineering/scripts/.\n' "$root"
printf 'Product-specific checks and deployment scripts remain in the product repository.\n'
printf 'Read the relevant shared workflow from those paths before acting.\n\n'
cat "$root/ai-engineering/root/AGENTS.md"
