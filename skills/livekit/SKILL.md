---
name: livekit
description: "Rules for LiveKit realtime audio, video, and voice agents in a Next.js app on Supabase auth. Use when code or a task mentions LiveKit, the livekit-client, livekit-server-sdk, @livekit/*, or livekit-agents packages, or LiveKit tokens, rooms, egress, voice agents, or SIP."
origin: arkira
---

# LiveKit

Verified against vendor docs on 2026-12-03. Re-check package versions and prices before
you rely on them. Items marked "unverified" were not confirmed in the docs. Items marked
"Arkira rule" are our choice, not a LiveKit requirement.

## Packages and docs

- Server: `livekit-server-sdk` (`AccessToken`, `WebhookReceiver`, and the room API).
  <https://docs.livekit.io/frontends/build/authentication.md>
- Client: `livekit-client`, `@livekit/components-react`, and `@livekit/components-styles`.
  Import `@livekit/components-styles` once.
- The Session API (`useSession`, `SessionProvider`, `TokenSource`) is the recommended React
  path. `LiveKitRoom` and `useLiveKitRoom` are still listed (deprecation unverified).
- Agents: Python `livekit-agents`, or Node `@livekit/agents` with
  `@livekit/agents-plugin-<provider>`.
- Docs: add `.md` to any docs URL for markdown, or read the `llms.txt` index.
- The docs MCP server is `https://docs.livekit.io/mcp`. Arkira rule: add it per project, and
  only when a repo uses LiveKit, following the MCP scoping rule. Never add it globally:
  `claude mcp add --transport http livekit-docs https://docs.livekit.io/mcp`

## Auth

- Mint on the server only: `new AccessToken(apiKey, apiSecret, { identity, ttl: '10m' })`,
  then `addGrant`, then `await at.toJwt()`. The secret lives in server env only, never in
  `NEXT_PUBLIC_`.
- LiveKit grants every permission a token leaves out. `canPublish` and `canSubscribe`
  default to true, and `canPublishData` defaults to `canPublish`. Set all three explicitly.
  Deny with `false`.
- Limit sources with `canPublishSources`, such as `["camera", "microphone"]`.
- Keep `roomAdmin`, `roomCreate`, `roomList`, `roomRecord`, and `ingressAdmin` out of user
  tokens.
- The default ttl is 6 hours in most server SDKs. Expiry gates only the first connect, not
  reconnects, so use `ttl: '10m'` or less.
- Revocation works on LiveKit Cloud only. On self-hosted, removing a participant leaves the
  token valid. They can rejoin until it expires.
- Don't put PII in the identity or the room name; LiveKit logs both. Arkira rule: use an
  opaque UUID identity mapped to the Supabase user in our database.
- Identity is unique per room. A second join with the same identity kicks the first.
- `TokenSource.developmentTokenServer(...)` is insecure in production. In production use
  `TokenSource.endpoint(url, { headers })`.
- Endpoint contract: POST JSON with optional `room_name`, `participant_identity`,
  `participant_name`, `room_config`, `participant_metadata`, `participant_attributes`.
  Respond `201` with `{ "server_url", "participant_token" }`. Reject with 4xx any field the
  client may not set. <https://docs.livekit.io/frontends/build/authentication/endpoint.md>
- The docs' Next.js `app/api/token/route.ts` has a `TODO` where the auth check belongs and
  trusts `body.room_name`. Arkira rule: never copy it as it is. Check the session, derive the
  identity from it, and authorize the room on the server.

Token route, Supabase by default. A repo on another auth provider, such as Clerk, makes the
same check with its own server helper.

```ts
// app/api/livekit/token/route.ts
import { AccessToken } from "livekit-server-sdk";
import { createClient } from "@/lib/supabase/server";
import { participantIdFor, roomRoleFor } from "@/lib/livekit/access"; // our own helpers

export async function POST(req: Request) {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return new Response("Unauthorized", { status: 401 });

  const body = await req.json();
  // The server sets participant_identity, participant_name, metadata, and room_config.
  if (Object.keys(body).some((key) => key !== "room_name")) {
    return new Response("Only room_name may be set", { status: 400 });
  }
  const { room_name } = body;
  const role = await roomRoleFor(user.id, room_name); // "speaker", "listener", or null
  if (!role) return new Response("Forbidden", { status: 403 });

  const identity = await participantIdFor(user.id); // opaque UUID, never email or name
  const at = new AccessToken(process.env.LIVEKIT_API_KEY!, process.env.LIVEKIT_API_SECRET!, {
    identity,
    ttl: "10m",
  });
  const speaker = role === "speaker";
  at.addGrant({
    roomJoin: true,
    room: room_name,
    canPublish: speaker,
    canPublishData: speaker,
    canSubscribe: true,
    ...(speaker && { canPublishSources: ["camera", "microphone"] }),
  });
  return Response.json(
    { server_url: process.env.LIVEKIT_URL, participant_token: await at.toJwt() },
    { status: 201 },
  );
}
```

## Rooms

- Auto-create on join is on by default, and a late joiner recreates a closed room. Turn it
  off in the Cloud project settings, or with `room.auto_create: false` when self-hosted.
- Arkira rule: when room access matters, turn auto-create off and create rooms on the server
  with `createRoom({ name, emptyTimeout, maxParticipants })`. Set `emptyTimeout` yourself
  (its default: unverified).
- `deleteRoom(name)` disconnects everyone.

## Egress

- Use `StartEgress` sources. `TemplateSource` (room composite) stops on its own when the
  room ends. Stop `WebSource` and `MediaSource` egress explicitly (stop method name
  unverified). LiveKit deprecates the older per-type APIs.
- Arkira rule: write to our own bucket (S3-compatible, GCS, Azure Blob, or Alibaba OSS).
  Cloud has no local storage.
- Audio-only egress is cheaper: `TemplateSource` with `audio_only=true` and no `layout`, or
  `MediaSource` with `AudioConfig`.
- Arkira rule: on `egress_ended`, check for egress still running.

## Webhooks

- Verify with `new WebhookReceiver(apiKey, apiSecret)` and
  `await receiver.receive(rawBody, authorizationHeader)`. In the App Router read
  `await req.text()`, never `req.json()` first. The `Authorization` header holds a signed JWT
  with a sha256 of the payload.
- Delivery is at least once, so the handler must be idempotent on the event `id`.

```ts
// app/api/livekit/webhook/route.ts
import { WebhookReceiver } from "livekit-server-sdk";

const receiver = new WebhookReceiver(process.env.LIVEKIT_API_KEY!, process.env.LIVEKIT_API_SECRET!);

export async function POST(req: Request) {
  const rawBody = await req.text(); // raw body first, never req.json()
  const event = await receiver.receive(rawBody, req.headers.get("authorization") ?? "");
  // Skip if event.id was already handled, then do the work.
  return new Response(null, { status: 200 });
}
```

A webhook carries no user session. The signature check is the auth. If the handler acts for
a user, look the user up in our database from the event.

## Client

- Use a `'use client'` component. Call `session.start()` in `useEffect` and return
  `() => session.end()`. Arkira rule: check that start and end pair up under the StrictMode
  double mount.
- Keep `dynacast: true`. Simulcast and audio RED are on by default; leave them on. The
  `adaptiveStream` default: unverified.
- A participant who closes without `Room.disconnect()` drops after 15 seconds.
- Connection fallback order: ICE/UDP, TURN/UDP 3478, ICE/TCP, TURN/TLS.
- Self-host ports: 7880 API and WebSocket (behind a TLS load balancer), 50000 to 60000 UDP,
  7881 TCP, 3478 TURN/UDP, 5349 or 443 TURN/TLS.
- E2EE: `ExternalE2EEKeyProvider`, `new Room({ encryption: { keyProvider, worker } })`,
  `keyProvider.setKey(key)`, then `room.setE2EEEnabled(true)` before connect. We distribute
  the keys. Hosted agents need the key to decrypt. Egress and agent limits: unverified. Read
  <https://docs.livekit.io/transport/encryption/agents.md> first.

## Agents

- Workers are long-running processes. Never run them on Vercel. Run them on LiveKit Cloud
  agent hosting or a container host. Vercel holds only the web app and the token route.
- By default LiveKit dispatches an agent to every new room. Arkira rule: use explicit
  dispatch by agent name.
- `AgentSession(stt, llm, tts)`: the cascaded STT-LLM-TTS pipeline is the recommended
  default. Realtime models are the alternative.
- Testing: Agent Console, pytest and Vitest frameworks, LLM-judged simulations, and
  OpenTelemetry.
- SIP: restrict inbound trunks to known IPs or numbers. No SIP REGISTER, SIPREC, or video.

## Environments and cost

- Arkira rule: separate Cloud projects for dev and prod.
- Key rotation guidance: unverified.
- Prices seen 2026-12-03 on <https://livekit.com/pricing>. Before quoting, re-check there.
  The docs MCP `get_pricing_info` tool also works.
  - Plans: Build $0, Ship $50 a month, Scale $500 a month, Enterprise custom.
  - Included agent session minutes: 1,000, 5,000, 50,000. Then $0.01 a minute.
  - Included WebRTC minutes: 5,000, 150,000, 1.5M.
- Overage behavior (hard stop or billed) is not stated (unverified).
- HIPAA BAA and region pinning need Scale or higher.
