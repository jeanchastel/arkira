#!/usr/bin/env node
// Answers whether a push to main may skip its tests because the merged pull
// request already tested the same tree. True only when the commit is the merge
// commit of exactly one merged pull request into main, that pull request's
// head has the same tree, and every required test check on that head passed in
// its latest GitHub Actions run. An equal tree means the head ran the same
// pinned workflow. A pull request that changes .arkira/ci.json was planned from
// the trusted base contract, so its new lanes never ran: that push answers false.
// Anything else, any error included, answers false.
//
// usage: tested-tree.mjs --kind standards|product --event <event> --ref <ref>
//          --sha <commit> --tree <tree> --before <commit> [--github-output <file>]
// env: GITHUB_API_URL, GITHUB_REPOSITORY, GITHUB_TOKEN (contents, pull-requests, checks: read)
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';

const REQUIRED_CHECKS = { product: ['validate'], standards: ['candidate-gate', 'remote-verify'] };
const OBJECT_ID = /^[a-f0-9]{40}$/;
const CI_CONTRACT = '.arkira/ci.json';
// The compare API lists at most 300 files, so a full page may hide the contract.
const COMPARE_FILE_LIMIT = 300;

export async function decideTested({ kind, event, ref, sha, tree, before, request }) {
  const no = (reason) => ({ tested: false, reason });
  try {
    if (event !== 'push' || ref !== 'refs/heads/main') return no('only a push to main can reuse a pull request run');
    const checks = REQUIRED_CHECKS[kind];
    if (!checks) return no(`unknown kind ${kind}`);
    if (!OBJECT_ID.test(sha ?? '') || !OBJECT_ID.test(tree ?? '')) return no('the commit or tree is not a full object id');
    if (!OBJECT_ID.test(before ?? '') || /^0+$/.test(before)) return no('the commit before the push is unreadable');

    const pulls = await request(`commits/${sha}/pulls`);
    const merged = (Array.isArray(pulls) ? pulls : []).filter((pull) =>
      pull?.merged_at && pull.merge_commit_sha === sha && pull.base?.ref === 'main');
    if (merged.length !== 1) return no(`${merged.length} merged pull requests into main have this merge commit`);
    const pull = merged[0];
    const head = pull.head?.sha;
    if (!OBJECT_ID.test(head ?? '')) return no(`pull request #${pull.number} has no head commit`);

    const headTree = (await request(`git/commits/${head}`))?.tree?.sha;
    if (headTree !== tree) return no(`pull request #${pull.number} head tree ${headTree} differs from ${tree}`);

    const files = (await request(`compare/${before}...${sha}`))?.files;
    if (!Array.isArray(files) || files.length >= COMPARE_FILE_LIMIT) return no('the files changed by the push are unreadable');
    if (files.some((file) => file?.filename === CI_CONTRACT || file?.previous_filename === CI_CONTRACT)) {
      return no(`the push changes ${CI_CONTRACT}, so the pull request ran the trusted base contract`);
    }

    for (const name of checks) {
      const state = await latestCheckState(request, head, name);
      if (state !== 'success') return no(`check ${name} on pull request #${pull.number} head is ${state}`);
    }
    return { tested: true, reason: `pull request #${pull.number} tested this tree at ${head}` };
  } catch (error) {
    // The answer is the handling: false runs everything, and the reason names the error.
    return no(`lookup error: ${error.message}`);
  }
}

// The conclusion of the newest GitHub Actions run of one check on a commit, or why there is none.
async function latestCheckState(request, head, name) {
  const page = await request(`commits/${head}/check-runs?check_name=${encodeURIComponent(name)}&filter=all&per_page=100`);
  const all = Array.isArray(page?.check_runs) ? page.check_runs : [];
  if (page?.total_count !== all.length) return 'unread: more runs than one page';
  const latest = all
    .filter((check) => check?.name === name && check.app?.slug === 'github-actions')
    .sort((a, b) => b.id - a.id)[0];
  if (!latest) return 'missing';
  return latest.status === 'completed' ? latest.conclusion : latest.status;
}

function githubRequest(route) {
  const { GITHUB_API_URL: api = 'https://api.github.com', GITHUB_REPOSITORY: repository, GITHUB_TOKEN: token } = process.env;
  if (!repository || !token) throw new Error('GITHUB_REPOSITORY or GITHUB_TOKEN is not set');
  return fetch(`${api}/repos/${repository}/${route}`, {
    headers: { Authorization: `Bearer ${token}`, Accept: 'application/vnd.github+json', 'X-GitHub-Api-Version': '2022-11-28' },
    signal: AbortSignal.timeout(30000),
  }).then((response) => {
    if (!response.ok) throw new Error(`GET ${route}: ${response.status}`);
    return response.json();
  });
}

if (process.argv[1] && fs.realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const argv = process.argv.slice(2);
  const args = {};
  for (let i = 0; i < argv.length; i += 2) args[argv[i].replace(/^--/, '')] = argv[i + 1];
  const result = await decideTested({ ...args, request: githubRequest });
  const reason = result.reason.replace(/[\r\n]+/g, ' ');
  if (args['github-output']) fs.appendFileSync(args['github-output'], `tested=${result.tested}\ntested_reason=${reason}\n`);
  process.stdout.write(`tested=${result.tested}: ${reason}\n`);
}
