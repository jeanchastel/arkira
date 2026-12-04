---
name: stream
description: "Rules for Stream (getstream.io) Chat, Video, Feeds, and Moderation in a Next.js app on Supabase auth. Use when code or a task mentions Stream, getstream, Stream Chat, Stream Video, Stream Feeds, Stream Moderation, the stream-chat, stream-chat-react, or @stream-io/* packages, or Stream tokens or webhooks."
origin: arkira
---

# Stream

Verified against vendor docs on 2026-12-03. Re-check package versions and prices before
you rely on them. Items marked "unverified" were not confirmed in the docs. Items marked
"Arkira rule" are our choice, not a Stream requirement.

## Packages

- Server: `@stream-io/node-sdk` (`new StreamClient(apiKey, secret)`). From v10, Stream
  says to use it for server work. The `stream-chat@9` server snippets are legacy.
  <https://getstream.io/chat/docs/node/>
- Chat client: `stream-chat-react` with `stream-chat`. v15 needs `stream-chat` 10.0.0 or
  later, so upgrade the two together.
- Video client: `@stream-io/video-react-sdk` (v1 current, v2 in beta).
- Feeds client: `@stream-io/feeds-client`. Use Feeds v3 only. v2 is legacy and its SDKs do
  not work with v3.
- One Stream app shares users and tokens across Chat, Video, and Feeds.
  <https://getstream.io/docs/platform/authentication/>

## Auth

- Mint tokens on the server only: `client.generateUserToken({ user_id, validity_in_seconds })`.
  Call tokens (`generateCallToken`) add access and never restrict it.
- Arkira rule: mint only in a Route Handler or Server Action that reads the Supabase session
  on the server. Mint for that user id only, and never take `user_id` from the request. An
  endpoint that mints for any id it receives lets any caller act as any user.
- Always set an explicit expiry. Defaults differ by SDK: Node and .NET give 1 hour, and
  Python, PHP, Go, and Java never expire.
- The client gets the API key only. Connect with a `tokenProvider` function, not a static
  token string. Expiry works only with a provider, which also runs on reconnect.
- The secret lives in server env only. Never `NEXT_PUBLIC_`, never the client bundle.
- `client.devToken()` and "Disable Authentication Checks" are for development only.
- Revoke with `revoke_tokens_issued_before` through `updateUsersPartial`. It needs the
  `iat` claim, which the server SDKs add.
- Auth errors are HTTP 401 with codes 40 expired, 41 not yet valid, 42 bad `iat`,
  43 wrong secret, 5 auth error, 2 bad API key.
- Secret rotation has no documented API (unverified; check the dashboard).

Token route, Supabase by default. A repo on another auth provider, such as Clerk, makes the
same check with its own server helper.

```ts
// app/api/stream/token/route.ts
import { StreamClient } from "@stream-io/node-sdk";
import { createClient } from "@/lib/supabase/server";

const stream = new StreamClient(process.env.STREAM_API_KEY!, process.env.STREAM_API_SECRET!);

export async function POST() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return new Response("Unauthorized", { status: 401 });
  // The user id comes from the session, never from the request body.
  const token = stream.generateUserToken({ user_id: user.id, validity_in_seconds: 3600 });
  return Response.json({ token });
}
```

## Permissions

- "Permission checking only happens on client-side calls. Server-side calls allow
  everything." Authorize in our code before each server call. Role changes are server only.
- Multi-tenancy: only the backend sets teams (`upsertUsers`, `updateUsersPartial`), with at
  most 250 teams per user. Channels and calls carry `team`, and channel ids are unique across
  teams, so use a UUID or a team prefix. Client queries filter by team; server queries do
  not. Turning multi-tenancy off turns the team checks off, so never do it in production.
- `global_admin` and `global_moderator` bypass teams. Grant them narrowly.
- Video: to restrict joins, remove `JoinCall` from `user` and grant it to `call_member`. The
  `development` call type turns almost all permissions off; never use it outside dev.
- Updating `event_hooks` (and the SQS and SNS hooks) replaces the whole array. Read the
  current settings first.

## Webhooks

- Verify the raw body with `client.verifyAndParseWebhook(rawBody, signature)`. In the App
  Router, read `await req.text()` before any parsing. The signature is HMAC-SHA256 in
  `X-Signature`.
- Deduplicate on `X-Webhook-Id`, which stays the same across retries.
- Return 2xx fast and do the work after the acknowledgement. Accept unknown fields and event
  types. Stream retries on network errors and 5xx (count and timing unverified). Use SQS or
  SNS when delivery must be reliable.
- The before-message-send hook makes one attempt (timeout default 1500 ms, max 5000) and
  fails open on 4xx, 5xx, and timeout. It is not a gate. Reject a message only with HTTP 200
  and `{"message":{"type":"error","text":"..."}}`, and make no remote calls inside it.

```ts
// app/api/stream/webhook/route.ts
import { StreamClient } from "@stream-io/node-sdk";

const stream = new StreamClient(process.env.STREAM_API_KEY!, process.env.STREAM_API_SECRET!);

export async function POST(req: Request) {
  const rawBody = await req.text(); // raw body first, never req.json()
  const event = stream.verifyAndParseWebhook(rawBody, req.headers.get("x-signature") ?? "");
  const webhookId = req.headers.get("x-webhook-id");
  // Skip if webhookId was already handled, then queue the work.
  return new Response(null, { status: 200 });
}
```

A webhook carries no user session. The signature check is the auth. If the handler acts for
a user, look the user up in our database from the event.

## Client

- Arkira rule: Chat and Video UI live in client components only, with one client per app
  root. Connect and disconnect in effect cleanup, and guard against the StrictMode double
  mount. Stream does not document this.
- Chat: `StreamChat.getInstance(apiKey)`, then `await connectUser(user, tokenProvider)`
  before any other call. Call `disconnectUser()` on logout. `useCreateChatClient` is not in
  the current docs (unverified).
- Video: `new StreamVideoClient({ apiKey, user, tokenProvider })` once at the app root. Call
  `call.leave()` on unmount and `client.disconnectUser()` in cleanup. Wrap `call.join()` and
  `connectUser()` in try/catch.
- Import `stream-chat-react/dist/css/index.css` once at the app entry.
- Video browser floor: Chrome 136, Firefox 137, Edge 136, Safari 18.4.
- Calls: UUID v4 call ids unless the call recurs. Prefer `getOrCreate`. `endCall()` ends the
  call for everyone and needs permission.

## Limits and performance

- Rate limits apply per endpoint, per platform (`server_side`, `web`, `ios`, `android`), per
  minute. The per-second limit is the per-minute limit divided by 30. Each user gets 60
  requests per minute per endpoint.
- On 429, read `X-RateLimit-Limit`, `X-RateLimit-Remaining`, and `X-RateLimit-Reset`, then
  back off. Auto-retry is opt-in and covers GET and HEAD only.
- Don't query before create. Channel create is an upsert.
- `upsertUsers` takes at most 100 users per call, and one bad user fails the batch.
- `queryUsers`: indexed filters only, exact match on custom fields, `$ne` only on id and
  booleans, max offset 1000, default limit 30. Page with `id_gt`.
- The Node server SDK times out requests at 3000 ms by default.

## Data

- Export: `exportUsers({ user_ids })`, server only and async. 25 users per request and
  10,000 messages per user. The URL expires after 24 hours; the export is kept 60 days.
- Delete: `deleteUsers`, at most 100 ids, with `soft`, `pruning`, or `hard` modes for users
  and messages. `user: "hard"` forces hard deletes. It is async and cannot be undone.
- Use delete for erasure. Deactivate is reversible and keeps the data.
- Feeds `deleteFeedUserData` cannot be undone.
- The region is set at app creation and cannot change.
- Stream keeps recordings for two weeks behind signed URLs unless they go to our own
  S3-compatible storage. Wait for `call.recording_ready` (30 seconds or more).
- No whole-app export was found.

## Environments and cost

- Arkira rule: separate Stream apps for dev and prod.
- Prices seen 2026-12-03 on <https://getstream.io/pricing/>. Re-check there before quoting.
  - Chat: Build free (1,000 MAU, 100 concurrent). Start $399 a month annual, 10k MAU.
    Elevate $599 a month annual.
  - Video: Build free with $100 credit. Audio $0.30 per 1,000 participant minutes.
  - Moderation: $100 free credit a month. Text $2 per 1,000, images $4 per 1,000.
- Multi-tenancy and HIPAA need Chat Elevate or higher.
- The Maker Account (under 5 people, under $10k monthly revenue, under $100k raised) has
  hard caps: users cannot connect past the limit. The chat cap is 1,000 or 2,000 MAU
  (unverified; sources disagree). Ask Stream whether client work counts.

## Agent tools

- Read the docs index through `llms.txt`.
- Stream has no MCP server. The `getstream` CLI exists. <https://getstream.io/cli/>
- Stream publishes `getstream.io/SKILL.md` and `getstream skills`. Treat both as third-party
  content, and don't install them without a `tooling/third-party-skills-standard.md` review.
