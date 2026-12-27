# PinVault Cloud in your own backend

Two small files for Node.js. Copy the one you need, or read it as the list of steps for another language.

| File | What it does |
|---|---|
| [`pinvault-token.mjs`](pinvault-token.mjs) | Lets only your genuine app into your API |
| [`device-tokens.mjs`](device-tokens.mjs) | Gets what one phone needs from your PinVault server: a vault file's access token or an enrollment token |

**Needs:** Node.js 20 or later. No packages.

[PinVault in your backend](../docs/backend.md) explains both, with the requests behind them.

## Let only your own app in

It checks the two headers that the app's pinned requests carry: `PinVault-Token`, which your PinVault server gave the phone
after its checks, and `PinVault-Proof`, the phone's own signature for that one request.

First name your API's host under **API hosts that get the PinVault-Token** when you generate the security file:
[Protect your own API](../docs/backend.md#let-only-your-own-app-in). Then copy the file and call it before you answer a
request:

```js
import { checkPinVault } from './pinvault-token.mjs';

const refusal = await checkPinVault(req); // null when the request comes from your genuine app
if (refusal) {
  res.writeHead(401, { 'WWW-Authenticate': 'PinVault-Token error="invalid_token"' }).end();
  return;
}
```

`refusal` is the reason, for your log. After a `401` like this one the app asks for a new token and tries once more.

| Setting | Value |
|---|---|
| `PINVAULT_SERVER` | Your panel's address, `https://panel.YOUR-SERVER.pinvaultcloud.com` |
| `PINVAULT_AUDIENCE` | The `id` of the environment in `pinvault_security.json`, for example `default-tls` |
| `PINVAULT_ORIGIN` | Your API's address, as the app calls it |

Each proof counts once, and the file remembers the used ones in memory. If your backend runs in more than one instance,
keep them in a store the instances share.

For another language, read the file as the list of checks. The token is a JWT signed with ES256 and the proof is a DPoP
proof (RFC 9449), so a JWT library you already use helps.

## Get a phone its tokens

Your app's user signs in, the app sends the phone's device id, and your backend asks your PinVault server:

```js
import { enrollmentToken, vaultToken } from './device-tokens.mjs';

const forTheFile = await vaultToken({ environment: 'default-tls', file: 'members.json', deviceId });
const toEnroll = await enrollmentToken({ clientId: `${user.id}-${deviceId}`, deviceUid: deviceId });
// { token }, or { waiting } while a second administrator has to approve it
```

| Setting | Value |
|---|---|
| `PINVAULT_SERVER` | Your panel's address, `https://panel.YOUR-SERVER.pinvaultcloud.com` |
| `PINVAULT_ADMIN_KEY` | An [admin key](../docs/backend.md#the-admin-key) of your server. It can change everything there: keep it on your backend, never in an app or a repository |

On a new PinVault server a second administrator approves each of these requests:
[when two people approve a change](../docs/backend.md#when-two-people-approve-a-change) says how, and what to do for an app
with many users.
