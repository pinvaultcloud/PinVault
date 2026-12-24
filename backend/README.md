# PinVault Cloud check for your own API

[`pinvault-token.mjs`](pinvault-token.mjs) lets only your genuine app into your API. It checks the two headers that the
app's pinned requests carry: `PinVault-Token`, which your PinVault server gave the phone after its checks, and
`PinVault-Proof`, the phone's own signature for that one request.

**Needs:** Node.js 20 or later. No packages.

## Use it

First name your API's host under **API hosts that get the PinVault-Token** when you generate the security file:
[Protect your own API](../GUIDE.md#protect-your-own-api). Then copy the file and call it before you answer a request:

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
