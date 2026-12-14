import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';
import { readOverride } from '../scripts/plan-ci-scope.mjs';

const shaPattern = /^[a-f0-9]{40}$/;
const scriptPattern = /^[A-Za-z0-9:_-]+$/;
const safePathPattern = /^(?!\/)(?!.*(?:^|\/)\.\.(?:\/|$))[A-Za-z0-9._/-]+(?:\/\*\*)?$/;
const playwrightBrowsers = ['chromium', 'firefox', 'webkit'];
const exactVersionPattern = /^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$/;
const environmentNamePattern = /^[A-Z][A-Z0-9_]{0,63}$/;
const environmentNameDeniedPrefixes = [
  'GITHUB_', 'RUNNER_', 'ACTIONS_', 'INPUT_', 'ARKIRA_', 'NPM_CONFIG_', 'DYLD_', 'LD_',
];
const environmentNameDenylist = new Set([
  'PATH', 'HOME', 'SHELL', 'ENV', 'BASH_ENV', 'CI', 'NODE_OPTIONS', 'NODE_PATH',
  'PLAYWRIGHT_BROWSERS_PATH', 'SUPABASE_HOME',
]);

function fail(message) {
  throw new Error(message);
}

function git(repo, args, options = {}) {
  return execFileSync('git', ['-C', repo, ...args], {
    encoding: 'utf8', timeout: 10000, maxBuffer: 1024 * 1024,
    stdio: ['ignore', 'pipe', 'pipe'], ...options,
  });
}

function exactKeys(value, expected, label) {
  if (!value || typeof value !== 'object' || Array.isArray(value) ||
      JSON.stringify(Object.keys(value).sort()) !== JSON.stringify([...expected].sort())) {
    fail(`${label} has an invalid shape`);
  }
}

function packageScript(value, label) {
  if (typeof value !== 'string' || !scriptPattern.test(value)) fail(`${label} is invalid`);
}

// A non-empty list of at most `maximum` unique repo-relative paths, each optionally ending in /**.
function validateSafePaths(value, field, label, maximum = Infinity) {
  if (!Array.isArray(value) || value.length === 0 || value.length > maximum) {
    fail(`${field} must be a non-empty array` + (maximum === Infinity ? '' : ` of at most ${maximum}`));
  }
  const seen = new Set();
  for (const safePath of value) {
    if (typeof safePath !== 'string' || !safePathPattern.test(safePath) ||
        safePath.includes('//') || safePath.startsWith('./')) fail(`unsafe ${label}: ${safePath}`);
    if (seen.has(safePath)) fail(`duplicate ${label}: ${safePath}`);
    seen.add(safePath);
  }
}

function validateRiskPaths(value, label) {
  validateSafePaths(value, `${label} risk_paths`, `${label} risk path`);
}

function validateEnvironmentNames(value, label, maximum, declared) {
  if (!Array.isArray(value) || value.length > maximum) fail(`${label} has an invalid shape`);
  const seen = new Set();
  for (const name of value) {
    if (typeof name !== 'string' || !environmentNamePattern.test(name) ||
        environmentNameDenylist.has(name) ||
        environmentNameDeniedPrefixes.some(prefix => name.startsWith(prefix))) {
      fail(`invalid ${label} name: ${name}`);
    }
    if (seen.has(name) || declared.has(name)) fail(`duplicate environment name: ${name}`);
    seen.add(name);
    declared.add(name);
  }
}

function validateScope(value) {
  if (!Object.hasOwn(value, 'scope')) return;
  const map = JSON.parse(fs.readFileSync(new URL('../scripts/ci-scope-map.json', import.meta.url), 'utf8'));
  readOverride(value.scope, map.product.lanes);
}

// A new or changed contract runs legacy CI, but a malformed scope, or any scope outside
// version 2, fails this pull request, not the next one, which would read it as the trusted contract.
function legacyCandidate(repo, tree, reason, supabaseVersion) {
  let value = null;
  try {
    value = JSON.parse(readTreeBlob(repo, tree, '.arkira/ci.json')?.bytes ?? 'null');
  } catch {
    // An unparsable contract keeps the legacy result.
  }
  if (value && typeof value === 'object') {
    if (value.schema_version !== 2 && Object.hasOwn(value, 'scope')) fail('CI contract scope requires schema_version 2');
    validateScope(value);
  }
  return legacyResult(reason, supabaseVersion);
}

function validateContract(value) {
  if (value?.schema_version !== 1 && value?.schema_version !== 2) {
    fail('CI contract schema_version must be 1 or 2');
  }
  const version = value.schema_version;
  // package.json pins the Supabase CLI. A version 2 contract may still name the retired
  // supabase_cli_version, so a repo can drop it in the same pull request that repins; it is ignored.
  const v2Keys = ['schema_version', 'build_artifact', 'database', 'browser', 'environment',
    ...['supabase_cli_version', 'scope'].filter(key => Object.hasOwn(value, key))];
  exactKeys(value, version === 1 ? ['schema_version', 'build_artifact', 'database', 'browser'] : v2Keys,
    'CI contract');
  // The optional scope adds lanes to paths for plan-ci-scope.mjs; no key removes a risky path or
  // the main backstop. The planner's own validator checks it against the map's product lanes.
  if (version === 2) validateScope(value);

  const build = value.build_artifact;
  exactKeys(build, ['provider', 'package_script', 'directory', 'exclude', 'max_uncompressed_mb'], 'build artifact');
  if (build.provider !== 'nextjs' || (version === 1 && build.directory !== '.next') ||
      JSON.stringify(build.exclude) !== JSON.stringify(['cache/**', 'dev/**']) ||
      build.max_uncompressed_mb !== 150) fail('build artifact contract is unsupported');
  if (version === 2 && (typeof build.directory !== 'string' ||
      !safePathPattern.test(build.directory) || path.posix.basename(build.directory) !== '.next')) {
    fail('build artifact directory is unsupported');
  }
  packageScript(build.package_script, 'build artifact package_script');

  const database = value.database;
  exactKeys(database, ['provider', 'package_script', 'risk_paths'], 'database contract');
  if (database.provider !== 'supabase-local') fail('database provider is unsupported');
  packageScript(database.package_script, 'database package_script');
  validateRiskPaths(database.risk_paths, 'database');

  const browser = value.browser;
  const browserKeys = version === 1
    ? ['provider', 'package_script', 'browsers', 'shards', 'requires_database']
    : ['provider', 'package_script', 'browsers', 'shards', 'requires_database', 'risk_paths'];
  const optional = version === 2 && browser && typeof browser === 'object'
    ? ['workers', 'artifacts', 'basic_script'].filter(key => Object.hasOwn(browser, key)) : [];
  exactKeys(browser, [...browserKeys, ...optional], 'browser contract');
  if (optional.includes('workers') &&
      (!Number.isInteger(browser.workers) || browser.workers < 1 || browser.workers > 4)) {
    fail('browser contract is unsupported');
  }
  if (browser.provider !== 'playwright' ||
      (version === 1 && JSON.stringify(browser.browsers) !== JSON.stringify(['chromium'])) ||
      (version === 1 ? browser.shards !== 4 : !Number.isInteger(browser.shards) ||
        browser.shards < 1 || browser.shards > 4) || browser.requires_database !== true) {
    fail('browser contract is unsupported');
  }
  packageScript(browser.package_script, 'browser package_script');
  if (optional.includes('basic_script')) packageScript(browser.basic_script, 'browser basic_script');
  if (version === 2) {
    if (!Array.isArray(browser.browsers) || browser.browsers.length === 0 ||
        browser.browsers.some((name, index) => !playwrightBrowsers.includes(name) ||
          browser.browsers.indexOf(name) !== index)) {
      fail(`browser.browsers must be a non-empty, duplicate-free list of ${playwrightBrowsers.join(', ')}`);
    }
    if (optional.includes('artifacts')) {
      validateSafePaths(browser.artifacts, 'browser.artifacts', 'browser artifact path', 4);
    }
    validateRiskPaths(browser.risk_paths, 'browser');
    const environment = value.environment;
    exactKeys(environment, ['secrets', 'variables'], 'environment');
    const declared = new Set();
    validateEnvironmentNames(environment.secrets, 'environment secret', 4, declared);
    validateEnvironmentNames(environment.variables, 'environment variable', 4, declared);
  }
  return value;
}

function legacyResult(reason, supabaseVersion) {
  return {
    schema_version: 1,
    mode: 'legacy',
    reason,
    database_required: false,
    database_matches: [],
    supabase_cli_version: supabaseVersion,
    build_directory: '.next',
    shards: 4,
    browser_required: true,
    browser_matches: [],
    environment: { secrets: [], variables: [] },
    contract: null,
  };
}

function readTreeBlob(repo, treeish, name) {
  const listing = git(repo, ['ls-tree', '-z', treeish, '--', name], { encoding: 'buffer' });
  if (listing.length === 0) return null;
  const match = /^([0-7]{6}) blob ([a-f0-9]{40})\t[^\0]+\0$/.exec(listing.toString('utf8'));
  if (!match) fail(`${name} has an invalid Git tree entry`);
  return { mode: match[1], bytes: git(repo, ['cat-file', 'blob', match[2]]) };
}

// The raw `supabase` entry of package.json's devDependencies (or dependencies) at treeish, or ''.
function supabasePin(repo, treeish) {
  let manifest = null;
  try {
    manifest = JSON.parse(readTreeBlob(repo, treeish, 'package.json')?.bytes ?? 'null');
  } catch {
    // An unreadable manifest pins nothing; the candidate check below names the fix.
  }
  const pin = manifest?.devDependencies?.supabase ?? manifest?.dependencies?.supabase;
  return typeof pin === 'string' ? pin : '';
}

// The Supabase CLI version the candidate runs: its exact package.json pin, which a frozen
// install makes the lockfile's version too. No harness default: a supabase/ folder with no
// pin fails here, and a repo with neither gets ''.
function candidateSupabaseVersion(repo, tree) {
  const pin = supabasePin(repo, tree);
  if (pin === '') {
    if (git(repo, ['ls-tree', tree, '--', 'supabase']).startsWith('040000 ')) {
      fail('supabase/ needs a pinned Supabase CLI: add "supabase": "<x.y.z>" to devDependencies in package.json');
    }
    return '';
  }
  if (!exactVersionPattern.test(pin)) fail(`package.json must pin supabase to an exact x.y.z version, not ${pin}`);
  return pin;
}

// A candidate that only removes the retired supabase_cli_version keeps the trusted contract,
// so a repin in the same pull request still reaches the pin comparison below.
function dropsOnlyRetiredField(trusted, candidateBytes) {
  if (!Object.hasOwn(trusted, 'supabase_cli_version')) return false;
  const { supabase_cli_version: _retired, ...rest } = trusted;
  try {
    return isDeepStrictEqual(JSON.parse(candidateBytes), rest);
  } catch {
    return false;
  }
}

function matchesRiskPath(file, pattern) {
  if (pattern.endsWith('/**')) return file.startsWith(pattern.slice(0, -2));
  return file === pattern;
}

export function resolveProductCiContract({ repo, base, tree }) {
  repo = fs.realpathSync(repo);
  if (!shaPattern.test(base) || !shaPattern.test(tree)) fail('base and tree must be exact Git object IDs');
  if (git(repo, ['cat-file', '-t', base]).trim() !== 'commit') fail('base must resolve to a commit');
  if (git(repo, ['cat-file', '-t', tree]).trim() !== 'tree') fail('tree must resolve to a tree');
  const supabaseVersion = candidateSupabaseVersion(repo, tree);

  const trusted = readTreeBlob(repo, base, '.arkira/ci.json');
  if (trusted === null) {
    return legacyCandidate(repo, tree, 'trusted-contract-missing', supabaseVersion);
  }
  if (trusted.mode !== '100644') {
    fail('trusted .arkira/ci.json must be a non-executable regular file');
  }
  let contract;
  try {
    contract = validateContract(JSON.parse(trusted.bytes));
  } catch (error) {
    fail(`invalid trusted .arkira/ci.json: ${error.message}`);
  }
  const candidate = readTreeBlob(repo, tree, '.arkira/ci.json');
  if (candidate?.mode !== trusted.mode ||
      (candidate.bytes !== trusted.bytes && !dropsOnlyRetiredField(contract, candidate.bytes))) {
    return legacyCandidate(repo, tree, 'candidate-contract-changed', supabaseVersion);
  }
  const changed = git(repo, ['diff', '--no-renames', '--name-only', '-z', base, tree], { encoding: 'buffer' })
    .toString('utf8').split('\0').filter(Boolean);
  const databaseMatches = [];
  const browserMatches = [];
  for (const file of changed) {
    if (contract.database.risk_paths.some(pattern => matchesRiskPath(file, pattern))) {
      databaseMatches.push(file);
    }
    if (contract.schema_version === 2 &&
        contract.browser.risk_paths.some(pattern => matchesRiskPath(file, pattern))) {
      browserMatches.push(file);
    }
  }
  // A CLI bump always runs the database tests.
  if (supabasePin(repo, base) !== supabaseVersion && !databaseMatches.includes('package.json')) {
    databaseMatches.push('package.json');
  }
  return {
    schema_version: contract.schema_version,
    mode: 'split',
    reason: 'trusted-contract-active',
    database_required: databaseMatches.length > 0,
    database_matches: databaseMatches,
    supabase_cli_version: supabaseVersion,
    build_directory: contract.build_artifact.directory,
    shards: contract.browser.shards,
    browser_required: contract.schema_version === 1 || browserMatches.length > 0,
    browser_matches: browserMatches,
    environment: contract.environment ?? { secrets: [], variables: [] },
    contract,
  };
}

// The validation plan job's step outputs, one key=value line each.
export function githubOutputs(result) {
  const split = result.mode === 'split';
  return Object.entries({
    mode: result.mode,
    database_required: result.database_required,
    supabase_version: result.supabase_cli_version,
    build_directory: result.build_directory,
    shards: result.shards,
    shard_list: JSON.stringify(Array.from({ length: Number(result.shards) }, (_, i) => i + 1)),
    browser_required: result.browser_required,
    declared_secrets: JSON.stringify(result.environment.secrets),
    declared_variables: JSON.stringify(result.environment.variables),
    browsers: split ? result.contract.browser.browsers.join(' ') : '',
    artifacts: split ? (result.contract.browser.artifacts ?? []).join(' ') : '',
    build_script: split ? result.contract.build_artifact.package_script : '',
    basic_script: split ? result.contract.browser.basic_script ?? '' : '',
    max_mb: split ? result.contract.build_artifact.max_uncompressed_mb : '',
  }).map(([key, value]) => key + '=' + value + '\n').join('');
}

function usage() {
  fail('usage: product-ci-contract.mjs resolve --repo <path> --base <sha> --tree <sha> [--github-output]');
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const args = process.argv.slice(2);
    if (args.shift() !== 'resolve') usage();
    const githubOutput = args.at(-1) === '--github-output' && Boolean(args.pop());
    const values = {};
    while (args.length) {
      const flag = args.shift();
      const value = args.shift();
      if (!value || !['--repo', '--base', '--tree'].includes(flag) || values[flag]) usage();
      values[flag] = value;
    }
    if (!values['--repo'] || !values['--base'] || !values['--tree']) usage();
    const result = resolveProductCiContract({
      repo: values['--repo'], base: values['--base'], tree: values['--tree'],
    });
    process.stdout.write(githubOutput ? githubOutputs(result) : JSON.stringify(result) + '\n');
  } catch (error) {
    process.stderr.write(`FAIL: ${error.message}\n`);
    process.exitCode = 1;
  }
}
