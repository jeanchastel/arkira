// Decides which pending Supabase migrations apply to production now, and whether the
// release may go live (docs/specs/2026-12-27-migration-delivery-design.md). A pending
// list it cannot read fails the run; it never counts as nothing pending.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { classifyMigration } from './classify-migrations.mjs';

const MIGRATION_FILE = /^(\d{14})_.+\.sql$/;

/** Returns the versions that `supabase db push --dry-run --output-format json` lists. Throws on any other output. */
export function parsePending(dryRunOutput) {
  let output;
  try {
    output = JSON.parse(dryRunOutput);
  } catch {
    // The message leaves out the output, which may hold connection details.
    throw new Error('dry run output is not JSON');
  }
  const files = output?.migrations;
  if (output?.dryRun !== true || !Array.isArray(files) || output.upToDate !== (files.length === 0)) {
    throw new Error('dry run output is not a supabase db push --dry-run --output-format json result');
  }
  const versions = files.map((file) => {
    const match = typeof file === 'string' && MIGRATION_FILE.exec(file);
    if (!match) throw new Error(`dry run lists an unrecognized migration file: ${String(file).slice(0, 120)}`);
    return match[1];
  });
  const duplicate = versions.find((version, index) => versions.indexOf(version) !== index);
  if (duplicate) throw new Error(`dry run lists migration version ${duplicate} twice`);
  return versions;
}

/** Splits pending migrations, oldest first, into those to apply now and those awaiting approval. */
export function planDelivery(pending, through) {
  const versions = pending.map((migration) => migration.version);
  let count;
  if (through) {
    count = versions.indexOf(through) + 1;
    if (count === 0) throw new Error(`approved version ${through} is not a pending migration`);
  } else {
    count = pending.findIndex((migration) => migration.class !== 'additive');
    if (count === -1) count = pending.length;
  }
  // Only an after-release migration may wait while the code goes live.
  const pass = pending.slice(count).every((migration) => migration.class === 'after-release');
  return { apply: versions.slice(0, count), pass, awaiting: versions.slice(count) };
}

function summarize(pending, { apply }) {
  if (pending.length === 0) return 'No pending migrations.';
  const lines = pending.map((migration) => {
    const action = apply.includes(migration.version) ? 'applies now' : 'awaits approval';
    return `- ${migration.file}: ${migration.class}, ${action}. ${migration.reason}`;
  });
  const waiting = pending.filter((migration) => !apply.includes(migration.version));
  const firstDrop = waiting.findIndex((migration) => migration.class === 'after-release');
  if (firstDrop !== -1 && waiting.slice(firstDrop).some((migration) => migration.class === 'additive')) {
    lines.push('', 'An additive migration waits behind an after-release one. Split them into two releases, so the after-release migration ships alone.');
  }
  return lines.join('\n');
}

function main(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i += 2) args[argv[i].replace(/^--/, '')] = argv[i + 1];
  if (!args.repo || !args['dry-run-file']) {
    throw new Error('usage: plan-migrations.mjs --repo <dir> --dry-run-file <path> [--through <version>]');
  }
  const dryRunOutput = fs.readFileSync(args['dry-run-file'], 'utf8');
  const versions = parsePending(dryRunOutput);
  const files = JSON.parse(dryRunOutput).migrations;
  const directory = path.join(args.repo, 'supabase', 'migrations');
  // Reads the exact file the dry run listed; a missing one throws ENOENT.
  const pending = versions.map((version, index) => ({
    version,
    file: files[index],
    ...classifyMigration(fs.readFileSync(path.join(directory, files[index]), 'utf8')),
  }));
  const plan = planDelivery(pending, args.through);
  return { ...plan, summary: summarize(pending, plan) };
}

if (process.argv[1] && fs.realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    process.stdout.write(`${JSON.stringify(main(process.argv.slice(2)), null, 2)}\n`);
  } catch (error) {
    process.stderr.write(`plan-migrations: ${error.message}\n`);
    process.exitCode = 1;
  }
}
