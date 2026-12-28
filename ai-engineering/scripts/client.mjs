#!/usr/bin/env node
// arkira client sync|check|exec: run Vercel, Supabase and Clerk with the account that
// .arkira/client.json names, or stop. See docs/specs/2026-12-27-client-logins-design.md.
import { spawnSync } from 'node:child_process';
import {
  chmodSync, closeSync, existsSync, mkdirSync, openSync, readFileSync, renameSync, rmSync, writeSync,
} from 'node:fs';
import { constants, homedir } from 'node:os';
import { basename, join, resolve } from 'node:path';

const USAGE = 'usage: arkira client sync <repo> | arkira client check <repo> | arkira client exec <repo> -- <command> [args...]';
const ERROR_STATUS = 2;
const SIGNAL_STATUS_BASE = 128;
const SLUG = /^[a-z0-9][a-z0-9-]{0,63}$/;
const ENV_NAME = /^[A-Z_][A-Z0-9_]*$/;
const TOOL_NAME = /^[A-Za-z0-9._-]+$/;
const TOKEN_BY_CLI = Object.freeze({
  vercel: 'VERCEL_TOKEN',
  supabase: 'SUPABASE_ACCESS_TOKEN',
  clerk: 'CLERK_PLATFORM_API_KEY',
});
// The Clerk Platform API is in private beta, so an account can lack its key. Only a clerk command needs it.
const REQUIRED_TOKENS = [TOKEN_BY_CLI.vercel, TOKEN_BY_CLI.supabase];
const OPTIONAL_NAMES = [TOKEN_BY_CLI.clerk, 'SUPABASE_DB_PASSWORD'];
const PROVIDER_VARIABLE = /^(VERCEL|SUPABASE|CLERK)_/;
const OVERRIDE_FLAGS = ['--token', '--scope', '--team', '-Q', '--global-config', '--profile', '--db-url'];
const VERCEL_SHORT_OVERRIDES = ['-t', '-S', '-T'];
const PACKAGE_RUNNERS = new Set(['npx', 'bunx', 'pnpm', 'yarn']);
const RUNNER_SUBCOMMANDS = new Set(['exec', 'dlx']);

class ClientError extends Error {}

function fail(message) {
  throw new ClientError(message);
}

function readManifest(repo) {
  const path = join(repo, '.arkira', 'client.json');
  let manifest;
  try {
    manifest = JSON.parse(readFileSync(path, 'utf8'));
  } catch (error) {
    throw new ClientError(`cannot read ${path}: ${error.message}`, { cause: error });
  }
  const { client, op_item: opItem, vercel_team_id: vercelTeamId, supabase_project_refs: refs, tools = {} } = manifest ?? {};
  if (typeof client !== 'string' || !SLUG.test(client)) fail(`${path}: client must match ${SLUG}`);
  if (typeof opItem !== 'string' || !opItem.startsWith('op://')) fail(`${path}: op_item must start with op://`);
  if (typeof vercelTeamId !== 'string' || vercelTeamId === '') fail(`${path}: vercel_team_id is required`);
  if (!Array.isArray(refs) || refs.length === 0 || !refs.every((ref) => typeof ref === 'string' && ref !== '')) {
    fail(`${path}: supabase_project_refs must be a non-empty array of refs`);
  }
  if (tools === null || typeof tools !== 'object' || Array.isArray(tools)) fail(`${path}: tools must be an object`);
  for (const [command, names] of Object.entries(tools)) {
    if (!TOOL_NAME.test(command) || !Array.isArray(names) || !names.every((name) => ENV_NAME.test(name))) {
      fail(`${path}: tools.${command} must be an array of variable names`);
    }
  }
  return { client, opItem, vercelTeamId, refs, tools, directory: join(homedir(), '.config', 'clients', client) };
}

function toolNames(manifest) {
  return Object.values(manifest.tools).flat();
}

function readCredentials(manifest) {
  const path = join(manifest.directory, 'env');
  if (!existsSync(path)) return new Map();
  const credentials = new Map();
  for (const line of readFileSync(path, 'utf8').split('\n')) {
    const split = line.indexOf('=');
    if (split > 0) credentials.set(line.slice(0, split), line.slice(split + 1));
  }
  return credentials;
}

function privateDirectory(path) {
  mkdirSync(path, { recursive: true, mode: 0o700 });
  chmodSync(path, 0o700);
  return path;
}

function opRead(manifest, name, { optional }) {
  const result = spawnSync('op', ['read', '--no-newline', `${manifest.opItem}/${name}`], {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', optional ? 'ignore' : 'inherit'],
  });
  if (result.error || result.status !== 0 || result.stdout === '') {
    if (optional) return null;
    fail(`op read failed for ${name}; the credential file is unchanged`);
  }
  if (/[\r\n]/.test(result.stdout)) fail(`${name} holds a line break; the credential file is unchanged`);
  return result.stdout;
}

function sync(manifest) {
  const lines = [];
  for (const name of [...REQUIRED_TOKENS, ...toolNames(manifest)]) {
    lines.push(`${name}=${opRead(manifest, name, { optional: false })}`);
  }
  for (const name of OPTIONAL_NAMES) {
    const value = opRead(manifest, name, { optional: true });
    if (value !== null) lines.push(`${name}=${value}`);
  }
  const directory = privateDirectory(manifest.directory);
  const temporary = join(directory, `.env.${process.pid}.tmp`);
  const descriptor = openSync(temporary, 'wx', 0o600);
  try {
    writeSync(descriptor, `${lines.join('\n')}\n`);
  } finally {
    closeSync(descriptor);
  }
  try {
    renameSync(temporary, join(directory, 'env'));
  } catch (error) {
    rmSync(temporary, { force: true });
    throw error;
  }
  console.log(`wrote ${join(directory, 'env')} with ${lines.length} names`);
  return 0;
}

function clientEnvironment(manifest, credentials) {
  const inherited = new Set(toolNames(manifest));
  const environment = Object.fromEntries(
    Object.entries(process.env).filter(([name]) => !PROVIDER_VARIABLE.test(name) && !inherited.has(name)),
  );
  Object.assign(environment, Object.fromEntries(credentials));
  environment.CLERK_CONFIG_DIR = privateDirectory(join(manifest.directory, 'clerk'));
  return environment;
}

function requireNames(credentials, names) {
  const missing = names.filter((name) => !credentials.get(name));
  if (missing.length > 0) fail(`missing ${missing.join(', ')}; run arkira client sync <repo>`);
}

function skipFlags(words, start) {
  let index = start;
  while (words[index]?.startsWith('-')) index += 1;
  return index;
}

// After npx, bunx, pnpm or yarn, with or without exec or dlx, the command word is the next word
// that is not a flag, so `pnpm vercel` reads as vercel and `pnpm run` as run. It loses any @version.
function commandWord(words) {
  let index = 0;
  if (PACKAGE_RUNNERS.has(basename(words[0]))) {
    index = skipFlags(words, 1);
    if (RUNNER_SUBCOMMANDS.has(words[index])) index = skipFlags(words, index + 1);
    if (index >= words.length) index = 0;
  }
  return { index, name: basename(words[index]).replace(/(?<=.)@.*$/, '') };
}

function refuseOverrides(args, name, manifest) {
  args.forEach((arg, position) => {
    const [flag, inline] = arg.split(/=(.*)/s);
    if (OVERRIDE_FLAGS.includes(flag) || (name === 'vercel' && VERCEL_SHORT_OVERRIDES.includes(flag))) {
      fail(`${flag} overrides the client account; remove it`);
    }
    if (flag === '--project-ref' && !manifest.refs.includes(inline ?? args[position + 1])) {
      fail('--project-ref names a project outside supabase_project_refs');
    }
  });
}

function refuseWrongLinks(repo, manifest) {
  const vercelLink = join(repo, '.vercel', 'project.json');
  if (existsSync(vercelLink)) {
    let orgId;
    try {
      ({ orgId } = JSON.parse(readFileSync(vercelLink, 'utf8')));
    } catch (error) {
      throw new ClientError(`cannot read ${vercelLink}: ${error.message}`, { cause: error });
    }
    if (orgId !== manifest.vercelTeamId) fail(`${vercelLink} links team ${orgId}, not ${manifest.vercelTeamId}`);
  }
  const supabaseLink = join(repo, 'supabase', '.temp', 'project-ref');
  if (existsSync(supabaseLink)) {
    const ref = readFileSync(supabaseLink, 'utf8').trim();
    if (!manifest.refs.includes(ref)) fail(`${supabaseLink} links ${ref}, which is not in supabase_project_refs`);
  }
}

// A provider CLI needs its token plus any tools names for it; another command needs its tools
// names, or the Vercel and Supabase tokens when tools does not list it.
function neededNames(name, manifest) {
  const toolNeeds = Object.hasOwn(manifest.tools, name) ? manifest.tools[name] : [];
  if (TOKEN_BY_CLI[name]) return [TOKEN_BY_CLI[name], ...toolNeeds];
  return toolNeeds.length > 0 ? toolNeeds : REQUIRED_TOKENS;
}

function exec(repo, manifest, words) {
  const credentials = readCredentials(manifest);
  const { index, name } = commandWord(words);
  requireNames(credentials, neededNames(name, manifest));
  refuseOverrides(words.slice(1), name, manifest);
  refuseWrongLinks(repo, manifest);
  const environment = clientEnvironment(manifest, credentials);
  const args = words.slice(1);
  if (name === 'vercel') args.splice(index, 0, '-Q', privateDirectory(join(manifest.directory, 'vercel')));
  // Run in the repository, so a relative <repo> from a parent directory never acts on the parent.
  const result = spawnSync(words[0], args, { cwd: repo, stdio: 'inherit', env: environment });
  if (result.error) throw new ClientError(`cannot run ${words[0]}: ${result.error.message}`, { cause: result.error });
  return result.status ?? SIGNAL_STATUS_BASE + constants.signals[result.signal];
}

function runJson(command, args, environment) {
  const result = spawnSync(command, args, { encoding: 'utf8', env: environment, stdio: ['ignore', 'pipe', 'pipe'] });
  if (result.error || result.status !== 0) fail(`${command} ${args.join(' ')} failed (status ${result.status})`);
  try {
    return JSON.parse(result.stdout);
  } catch (error) {
    throw new ClientError(`${command} ${args.join(' ')} did not print JSON`, { cause: error });
  }
}

function check(manifest) {
  const credentials = readCredentials(manifest);
  requireNames(credentials, REQUIRED_TOKENS);
  const environment = clientEnvironment(manifest, credentials);
  const vercelDirectory = privateDirectory(join(manifest.directory, 'vercel'));
  // A team-limited token cannot run `teams ls`, but it can list its own team's projects.
  const projectsPath = `/v9/projects?teamId=${encodeURIComponent(manifest.vercelTeamId)}&limit=1`;
  const vercelReply = spawnSync('vercel', ['-Q', vercelDirectory, 'api', projectsPath, '--raw'], {
    encoding: 'utf8',
    env: environment,
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  let teamProjects;
  try {
    teamProjects = JSON.parse(vercelReply.stdout)?.projects;
  } catch {
    teamProjects = undefined;
  }
  if (vercelReply.error || vercelReply.status !== 0 || !Array.isArray(teamProjects)) {
    fail(`VERCEL_TOKEN does not see team ${manifest.vercelTeamId} (vercel api status ${vercelReply.status})`);
  }
  console.log(`ok vercel team ${manifest.vercelTeamId}`);
  const projects = runJson('supabase', ['projects', 'list', '-o', 'json'], environment);
  const projectRefs = (Array.isArray(projects) ? projects : []).map((project) => project.ref ?? project.id);
  for (const ref of manifest.refs) {
    if (!projectRefs.includes(ref)) fail(`SUPABASE_ACCESS_TOKEN does not see project ${ref}`);
    console.log(`ok supabase project ${ref}`);
  }
  if (!credentials.get(TOKEN_BY_CLI.clerk)) {
    console.log(`clerk skipped: ${TOKEN_BY_CLI.clerk} is absent, so clerk commands stop`);
    return 0;
  }
  const clerk = spawnSync('clerk', ['apps', 'list'], { env: environment, stdio: 'ignore' });
  if (clerk.error || clerk.status !== 0) fail(`clerk apps list failed with CLERK_PLATFORM_API_KEY (status ${clerk.status})`);
  console.log('ok clerk apps list');
  return 0;
}

function main([subcommand, repoArgument, ...rest]) {
  if (!repoArgument) fail(USAGE);
  const repo = resolve(repoArgument);
  if (subcommand === 'sync' && rest.length === 0) return sync(readManifest(repo));
  if (subcommand === 'check' && rest.length === 0) return check(readManifest(repo));
  if (subcommand === 'exec' && rest[0] === '--' && rest.length > 1) return exec(repo, readManifest(repo), rest.slice(1));
  return fail(USAGE);
}

try {
  process.exitCode = main(process.argv.slice(2));
} catch (error) {
  if (!(error instanceof ClientError)) throw error;
  console.error(`arkira client: ${error.message}`);
  process.exitCode = ERROR_STATUS;
}
