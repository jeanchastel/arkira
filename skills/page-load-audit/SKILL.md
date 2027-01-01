---
name: page-load-audit
description: Use when signed-in pages of a Next.js app load slowly, or when asked to measure or rank page load per route. Measures server time, HTML size, and JavaScript size per route from the operator's signed-in Chrome. Finds causes in the build and in route code against the Page load rules. Ends in a ranked table. Sends GET requests only, after the operator approves the run.
origin: arkira
---

# Page-load audit

Every standards path in this skill is relative to the Arkira harness root, which
`arkira context` prints as `Harness root:`.

This skill finds why a signed-in, server-rendered page loads slowly, route by route. The unit of analysis is the **route**. Each row in the report gives the route's server time, HTML size, JavaScript size, and the avoidable part with its cause at `file:line`. Audit one product per run.

Not for: static brochure sites checked against fixed asset limits (use `perf-budget`), or launch readiness (use `production-audit`).

## Rule source

The rules live in `governance/code-quality-standard.md`, Page load. This skill names a rule by its row name, such as "No await in a loop", and copies no rule text. Read that section before step 4.

## Process

1. **Stack check.** Confirm the app runs on Next.js: `next` in `package.json` and an `app/` or `pages/` directory. If it does not, stop and tell the operator that this skill covers Next.js apps only. Write no report.
2. **Routes and the one stop.** Take the base URL and routes from the operator, or read the routes from the repo's `app/` tree. Read each route's handler and mark every route where a GET changes state, such as sign-out, mark-read, or a one-time link. Skip those routes and list each with its reason. Then stop once and ask the operator to approve: the base URL, the route list, the skipped routes, and the baseline route from step 3. Send no live request before approval. With no live URL, run steps 4 and 5 only, and mark server time `unmeasured: no live URL`.
3. **Server time.** In the operator's signed-in Chrome, on the app's origin, fetch each route 3 times with `cache: 'no-store'` and `redirect: 'manual'`. Time each request until the last byte of HTML arrives, and record the best of the 3 runs. Use GET only. Measure the baseline the same way: a dynamic page that does almost no work, not a static file. Such a page still pays the function round trip, about 155 ms from Central US for RMH. The gap between a route and the baseline is the route's server work.
   - A 3xx response, or HTML that is the sign-in page, means the fetch was not signed in. Record server time as `unmeasured: redirected` or `unmeasured: signed out`. Never record such a fetch as a fast page.
   - Read the body only to count its bytes. Do not print, log, or store the body, the headers, or the cookies.
4. **Size.** Record the HTML bytes from step 3. Load each route once and sum the decoded size of its JavaScript from the browser's resource timing entries (`decodedBodySize` for scripts). With no live URL, take the JavaScript per route from the build in step 5, and mark HTML size `unmeasured: no live URL`.
5. **Cause.** Build the app locally with its own build script. Run `next experimental-analyze` and read the built `*_client-reference-manifest.js` files to find the client modules each route ships. Then read the route's layouts, page, and the helpers they call, and check them against each Page load rule. A cause names the rule, the `file:line`, and the part of the time or size it costs. If the build fails or needs an install, record JavaScript size as `unmeasured: build failed`. Keep the code review.
6. **Prove, then try to disprove, each cause.** A cause needs evidence: a measured gap, a manifest entry, or a `file:line` that breaks a named rule. Re-open the source and drop a cause that another row already covers at the same root.
7. **Write the report** at `reports/YYYY-MM-DD-page-load-audit.md` in the product repo, unless the operator names another place.

## Report

One table, one row per route, worst first by avoidable time, then by avoidable size.

| Route | Server time | HTML size | JavaScript size | Avoidable part | Cause | Where |
|---|---|---|---|---|---|---|
| `/inbox` | 1,240 ms (baseline 155 ms) | 84 KB | 612 KB | about 900 ms | No await in a loop: signed URL per item | `app/inbox/page.tsx:41` |

- An unmeasured value says why, for example `unmeasured: signed out`.
- List the skipped routes below the table, each with the reason.
- Under the table, state the base URL, the baseline route and its time, the date, and the run count.
- If per-read server timing would need a sampled log in production, propose that log as a separate change. This audit does not add it.

## Common mistakes

| Mistake | Fix |
|---|---|
| Comparing a route with a static file | Use a dynamic baseline page; a static file skips the function round trip. |
| Reporting a redirect or sign-in page as fast | Mark it unmeasured with the reason. |
| Taking the average of the 3 runs | Record the best run. |
| Fetching a route that changes state on GET | Skip it and list it with the reason. |
| Quoting page HTML to show a cause | Cite `file:line` and byte counts only. |
| Copying a Page load rule into a finding | Name the rule row in the code quality standard. |

## Boundaries

Read-only on product source. Live requests are GET only and run only after the operator approves them. The audit writes nothing to the live site. Response bodies, cookies, and personal data never appear in the report or the chat. The audit writes one file, the report, uncommitted. Run no package installs. Fixes run through `/goal` after the operator approves each one; the skill never dispatches.
