# Version Alignment Standard

Status: canonical. Adopted 2026-12-28 with release 0.137.12.

## Rule

Every dependency, GitHub Action, plugin, skill, CLI and MCP server runs its current stable release.
Two mechanisms move versions. Neither one takes a release until it is 7 days old.

## Repository pins: Renovate

Self-hosted Renovate updates the versions that a repository pins in its files. It reads npm
manifests, GitHub Actions references, and `npm install --global <name>@<version>` lines in workflow
files.

- One global configuration in the standards repository holds every setting. A product repository
  needs no Renovate file and gets no onboarding pull request.
- Renovate runs every 6 hours. It opens pull requests before 6 a.m. UTC on Mondays only.
- Renovate groups updates per ecosystem. A repository gets one npm pull request and one GitHub
  Actions pull request.
- Minor, patch and digest updates merge through GitHub auto-merge after `validate` passes.
- `supabase` and `@playwright/test` also merge major updates. Other major updates wait for the
  operator.
- Renovate does not move the Arkira central workflow references. A repin moves them.
- Renovate does not change Node, `packageManager`, `engines`, or container images.
- Renovate opens security fix pull requests from the OSV database, an experimental Renovate
  feature. OSV covers direct dependencies only. `arkira fleet audit`, run weekly on the operator's
  Mac, reports transitive critical and high advisories. Dependabot alerts and security updates are
  not required.

The operator runbook is `docs/runbooks/renovate.md` in the standards repository.

## Installed tools: the updater script

`ai-engineering/scripts/cli-freshness-check.sh` keeps the tools installed on the operator's
machine current. The scheduled updater, its 7-day wait and its health check arrive in a later
release.

## Hold a broken upgrade

Before you hold an upgrade, confirm that it breaks the repository. Then add a `renovate.json` at the
repository root with one package rule for the upgrade. Give the date and the reason in the
`description` field:

```json
{
  "packageRules": [
    {
      "description": "2026-12-28: example-pkg 5.x drops Node 24, see PR 123",
      "matchPackageNames": ["example-pkg"],
      "allowedVersions": "<5"
    }
  ]
}
```

Remove the rule when the repository can take the upgrade. A hold with no date or reason is drift.

A repository that still has an edited `.github/dependabot.yml` keeps it after a repin. Move any
`ignore` entry in it to `renovate.json` this way, then delete the file.
