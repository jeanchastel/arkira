# User control and proactive safety checks

Run in step 4 on every surface. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `governance/trust-safety-standard.md` section that holds the rule and its values. Block, mute, and restriction checks pass only with UI, API, and RLS evidence under `method.md` section 5.

## User controls (CTRL)
- CTRL-01: every post, comment, DM message, profile, and group has an easy report action, inside the chat view too, within the section's tap benchmark (User controls).
- CTRL-02: a report captures target, reason mapped to a policy rule, location, optional text, and a server snapshot (Reporting and enforcement).
- CTRL-05: block works both ways across content, profiles, membership lists, DMs, mentions, tags, invites, and follows (User controls).
- CTRL-06: RLS filters blocked pairs on every table that returns user content or profiles, and a test proves zero rows for a blocked session (User controls).
- CTRL-07: every `security definer` function, service-role query, edge function, and API route that reads user content applies the same block predicate (User controls).
- CTRL-08: notifications, search, mention autocomplete, suggestions, and digests leave out blocked pairs (User controls).
- CTRL-09: the server syncs each block to the chat vendor and refuses any channel that holds a blocked pair (User controls).
- CTRL-10: the blocked user gets no notice, and prior history stays reportable by the blocker (User controls).
- CTRL-11: block lists stay private (User controls).
- CTRL-12: mute hides an account from the muter only, on the server and in RLS, and is never disclosed (User controls).
- CTRL-14: authors can hide replies and turn off comments per post (User controls).
- CTRL-15: users choose who can reply or comment, per post and as a default (User controls).
- CTRL-16: one switch limits interactions from new or unconnected accounts for a chosen time (User controls).
- CTRL-17: muted words apply to feed, comments, notifications, and DM requests (User controls).
- CTRL-18: filters hide or collapse and never delete (User controls).
- CTRL-19: a first DM from a non-connection lands in a requests inbox with no read receipt and hidden media (User controls).
- CTRL-20: a non-connection's messages before acceptance stay within the section's fixed count, enforced on the server (User controls).
- CTRL-21: only the app server creates DM channels, after checking blocks, the recipient's DM setting, and sender rate limits (User controls).
- CTRL-22: the default DM setting is the one the section names (User controls).
- CTRL-23: users choose who can mention or tag them (User controls).
- CTRL-24: members-only content never reaches logged-out viewers, carries `noindex`, and stays out of sitemaps (User controls).
- CTRL-26: the composer offers a reconsider prompt before likely abusive text and never blocks the post (User controls).
- CTRL-28: new-tier accounts get lower limits on DMs to non-connections, mentions, links, and media (Proactive safety).
- CTRL-29: a harassment report offers the limit-interactions switch in the same flow (User controls).
- CTRL-30: one safety check page lists every safety setting in plain words with a preview of each effect (User controls).

## Proactive safety (PRO)
- PRO-01: a vetted vendor hash-matches uploads against known CSAM before other users see them (Proactive safety).
- PRO-02: a match blocks the post, suspends the account, and starts the CSAM flow (Proactive safety).
- PRO-04: classifier hits go to review, except the zero-tolerance categories (Proactive safety).
- PRO-05: automated actions log model, version, score, and threshold, with human sample and threshold reviews on the section's cadence (Proactive safety).
- PRO-06: a limit breach opens a case instead of a silent block (Proactive safety).
- PRO-07: CSAM detection tests use only the vendor's test hashes or documented test path; other detection tests use benign images (Proactive safety).
- PRO-08: no dependency on Perspective API (Proactive safety).
- PRO-09: each account has a server-side trust tier that the client never sets (Proactive safety).
- PRO-10: new-tier write limits hold on the server per user and per IP (Proactive safety).
- PRO-11: promotion from the new tier needs the independent signals the section names, never one action (Proactive safety).
- PRO-13: new-tier accounts stay within the section's external link limit (Proactive safety).
- PRO-14: the same text sent to many recipients goes to review (Proactive safety).
- PRO-15: links pass a URL reputation check at write time (Proactive safety).
- PRO-17: a DM with a phone number, messaging handle, payment link, or crypto address shows the recipient a safety notice (Proactive safety).
- PRO-19: production Clerk blocks disposable email addresses and email subaddresses (Proactive safety).
- PRO-22: production Clerk keeps the suspicious signup challenge and Device Intelligence on (Proactive safety).
- PRO-24: where the Clerk plan lacks per-IP signup limits, the app adds its own write-side rate limits (Proactive safety).
- PRO-28: the report menu has "private information about me", routed to the top of the queue (Proactive safety).
- PRO-29: the server strips EXIF and GPS data from uploads (User-facing security).
- PRO-30: staff accounts carry a badge nobody else can get (Proactive safety).
- PRO-31: display names close to a staff name fail to save at write time (Proactive safety).
- PRO-33: follower and member lists stay hidden from unconnected accounts unless the user opts in (Proactive safety).
- PRO-34: the report menu has "threatening to share my images", linking to Take It Down and StopNCII (Proactive safety).
- PRO-35: a public NCII removal request page works without an account and is linked from the footer and report menu (Illegal content duties).
- PRO-39: the server matches image uploads against a known-CSAM hash list (Proactive safety).
- PRO-40: for an EU-served product, a named contact can act on an EU terrorist content removal order at any hour. No LAW check covers this duty yet, so the finding itself asks counsel to confirm the deadline (Illegal content duties; EU).
