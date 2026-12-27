# PinVault in your backend

What your own backend does for your app, with Node.js examples that need no packages. The app's side is on the platform
pages: [Android](android.md) · [iOS](ios.md) · [React Native](react-native.md) · [Flutter](flutter.md).

| Your app needs | Your backend |
|---|---|
| To read a vault file that is not for everybody | asks your PinVault server for [the file's access token](#a-vault-files-access-token) |
| A client certificate | asks for [an enrollment token](#an-enrollment-token), or you make [one code for many phones](#an-enrollment-code-for-many-phones) |
| Your own API to refuse changed apps and other programs | [checks two headers](#let-only-your-own-app-in) |

Pins need nothing from your backend: the app gets them from your PinVault server.

An app needs other values too. [Where they come from](https://pinvaultcloud.com/docs/where) lists each one, with the page in
the panel or the request that gives it.

## The admin key

Your backend asks your PinVault server at your panel's address, `https://panel.YOUR-SERVER.pinvaultcloud.com`, and sends an
admin key in the header `X-API-Key`. The account's owner takes it on the **Setup** page of the website, under **First admin
key**. It is shown once. When two people approve changes, the page shows two keys, for two people: `owner` and `approver`.

**This key can change everything on your server**, not only make tokens. So:

- Keep it on your backend, in an environment variable that your secret store fills. Never put it into an app, a repository
  or a log.
- Give your backend a key of its own. On your account's **Server settings**, under **Keys that control the server**, the
  owner keeps the list of admins: a name and the SHA-256 of a key for each. Make a key, add it as `backend`, and write
  `owner` and `approver` into the list again, because the new list replaces the old one. It takes effect after 24 hours.
  What your backend does then stands under its own name in the panel.

```bash
openssl rand -hex 32                             # the key: into your secret store
printf '%s' "THE-KEY" | shasum -a 256            # its SHA-256: into the list, as backend:...
```

## A vault file's access token

The token opens one file for one phone. The way it takes:

1. The user signs in to your backend, as today.
2. The app sends the phone's device id to your backend, over a pinned request.
3. Your backend decides whether this user may read the file, and asks your PinVault server for the token.
4. It answers the app, and the app stores the token. The library sends it with every download of the file.

[`device-tokens.mjs`](../backend/device-tokens.mjs) does step 3. Copy it and set `PINVAULT_SERVER` and
`PINVAULT_ADMIN_KEY`:

```js
import { vaultToken } from './device-tokens.mjs';

const answer = await vaultToken({ environment: 'default-tls', file: 'members.json', deviceId });
// { token }, or { waiting } while a second administrator has to approve it
```

In another language it is one request:

```http
POST /api/v1/config-apis/default-tls/vault/members.json/tokens
Host: panel.YOUR-SERVER.pinvaultcloud.com
X-API-Key: <the admin key>
Content-Type: application/json

{"deviceId": "9774d56d682e549c"}
```

```json
{"id": "41", "token": "…", "deviceId": "9774d56d682e549c", "createdAt": "…"}
```

`default-tls` is the environment's id, the `id` in `pinvault_security.json`. The token is in this answer only: your server
keeps just its hash. A new token for the same phone and file replaces the earlier one, so do not ask again while the
app's token works.

## An enrollment token

It lets one phone enroll for a [client certificate](android.md#client-certificates), once, within 24 hours. The way is the
same as above:

```js
import { enrollmentToken } from './device-tokens.mjs';

const answer = await enrollmentToken({ clientId: `${user.id}-${deviceId}`, deviceUid: deviceId });
```

```http
POST /api/v1/enrollment-tokens/generate
Host: panel.YOUR-SERVER.pinvaultcloud.com
X-API-Key: <the admin key>
Content-Type: application/json

{"clientId": "1842-9774d56d682e549c", "deviceUid": "9774d56d682e549c"}
```

- `clientId` is your name for this phone. Its certificate carries it, and you see it in the panel. Use another one for each
  phone: a token for a client id that is in use puts the new phone in the old one's place, and the old phone's certificate
  stops working. Letters, digits and `. _ : -`, at most 64: an e-mail address does not fit.
- `deviceUid` is the phone's device id. With it no other phone can use the token. Files for **Devices with a token and a
  client certificate** need it.

## The answer to your app

Both together, as one small server. `signedInUser` and `mayUse` are yours: who is asking, and whether this phone is theirs
and may have it. Check both. Otherwise any user could ask for a token in the name of another phone, and a new token
replaces that phone's own. The [token of the device checks](#let-only-your-own-app-in) helps here: it names the phone.

```js
import { createServer } from 'node:http';
import { enrollmentToken, vaultToken } from './device-tokens.mjs';

const ways = {
  '/vault-token': (user, deviceId) => vaultToken({ environment: 'default-tls', file: 'members.json', deviceId }),
  '/enrollment-token': (user, deviceId) => enrollmentToken({ clientId: `${user.id}-${deviceId}`, deviceUid: deviceId }),
};

createServer(async (req, res) => {
  const send = (status, body = {}) =>
    res.writeHead(status, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' }).end(JSON.stringify(body));
  try {
    const user = await signedInUser(req); // null without a valid session
    if (!user) return send(401);
    const ask = req.method === 'POST' && ways[req.url];
    if (!ask) return send(404);
    const { deviceId } = await readJson(req);
    if (!(await mayUse(user, deviceId, req.url))) return send(403);
    const answer = await ask(user, deviceId);
    return answer.waiting ? send(202) : send(200, { token: answer.token });
  } catch (error) {
    console.error(error.message); // names the reason; device-tokens.mjs keeps the key and the tokens out of it
    return send(error instanceof SyntaxError ? 400 : 502); // 400: a body it cannot read
  }
}).listen(8080);

async function readJson(req) {
  let text = '';
  for await (const part of req) {
    text += part;
    if (text.length > 1000) throw new SyntaxError('the body is too long');
  }
  return JSON.parse(text);
}
```

A `202` tells the app to ask again later: a second person has to approve first.

## When two people approve a change

A new PinVault server lets nobody change something alone. That holds for tokens too: your backend's request is one
administrator's change, and another one has to approve it. This is what happens:

1. The request is answered with `202` and the number of a change request, not with a token:

   ```json
   {"pendingApproval": true, "changeRequestId": 12, "approvalsRequired": 2, "runAfterApproval": true}
   ```

2. An administrator approves it, with **another admin key** than your backend's. They open the panel's own address and
   choose **I have an admin key**. A vault file's token waits in the file's environment, under **Activity**, **Waiting for
   approval**. An enrollment token or code belongs to the whole server: it waits under **Server settings**, **Server
   activity**. A program can approve with `POST /api/v1/change-requests/12/approve`. Somebody who opened the panel from
   the website cannot approve it: what was asked with a key is approved with a key.
3. Your backend sends **the very same request** once more, with the same key and the same body. Now the answer carries the
   token.

All of this has to happen within 24 hours of the first request. After that it ends, approved or not. So let the app ask
again when the user opens it, not only once.

Do not send the request again before it is approved: that makes a second change request, and somebody has to approve that
too. Ask for the state of the first one instead, with `GET /api/v1/change-requests/12`: its `status` goes from `pending`
to `approved`, `rejected` or `expired`. `device-tokens.mjs` does all this and answers `{ waiting: 12 }` until then. It
remembers the number in memory, so with more than one instance of your backend, keep it in a store they share.

**When nobody can approve each phone.** For an app with many users you have these ways:

| Way | What it means |
|---|---|
| [An enrollment code](#an-enrollment-code-for-many-phones) instead of enrollment tokens | It is approved once and then works for many phones |
| **Anyone** as the file's access rule | No token at all. Whoever knows your server's address can download the file, so only for content that is no secret |
| **One person** approves | The owner chooses it on the account's **Server settings**, under **Who approves a pin change**. It takes effect after 24 hours; from then on tokens come at once. Requests that still wait at that moment are closed: ask for those tokens again |

**One person** holds for every change, pins and keys included: whoever has your backend's key can then change them alone.
There is no setting for tokens only.

## An enrollment code for many phones

For tills, tablets or a team, make one code instead of a token for each phone. In the panel, pick the mTLS environment,
open **Settings**, then **Client certificates**, and use **Enrollment policies**. Or by a request:

```http
POST /api/v1/enrollment-policies
Host: panel.YOUR-SERVER.pinvaultcloud.com
X-API-Key: <the admin key>
Content-Type: application/json

{"name": "tills", "maxDevices": 50, "validDays": 30, "requireApproval": false}
```

The answer has the `code`, once. The app gives it to the same call as a token. With two people approving, the code is
approved once, not each phone.

With `"requireApproval": true`, or **Approve each device** in the panel, every phone waits until an administrator has
compared the code on its screen and lets it in. When two people approve changes, that is somebody other than the one who
made the code, and they sign in the same way: from the website for a code made there, with an admin key for a code made
with one. Anybody who has the code can enroll, so without this keep `maxDevices` and `validDays` small.

## Take the access back

| What | Where |
|---|---|
| One phone's token for one file | On the file's page, under **Tokens given for this file**, press **Revoke**. Or `GET` the list from the address that makes tokens, then `DELETE /api/v1/config-apis/default-tls/vault/tokens/41` |
| A phone's certificate | In the environment's **Settings**, under **Client certificates**. See [After you revoke a phone](android.md#after-you-revoke-a-phone) |
| An enrollment code | **Stop** beside it, under **Enrollment policies**. Phones that enrolled with it stay |

Revoking a phone's certificate and stopping a code take effect at once, also when two people approve changes. Only taking
back a single token waits for the second person.

Revoking the certificate does more than its name says: it ends the phone's tokens for vault files too and removes its keys
from your server, in every environment. The client id stays revoked. The example above always gives a phone the same client
id, so press **Forget identity** on it before that phone enrolls again. What a phone has already downloaded stays on it.

## When a phone has a new key

For a file with the encryption **Separate for each device**, your server keeps the first key a phone gives it. After the
app was installed again the phone has a new key. When the app still has the file's access token, or gets one from your
backend, the server takes the new key together with it, and there is nothing to do.

For a file without a token an administrator frees the old key's place. The app gives its new key at its next start:

```http
DELETE /api/v1/config-apis/default-tls/vault/devices/9774d56d682e549c/public-key
Host: panel.YOUR-SERVER.pinvaultcloud.com
X-API-Key: <the admin key>
```

For a file that opens with the screen lock, add `?purpose=user_auth`. Do this only for a phone you know: whoever comes
first gets the place.

## Let only your own app in

Your app's pinned requests to your API carry two headers: `PinVault-Token`, which your PinVault server gave the phone after
its checks, and `PinVault-Proof`, the phone's own signature for that one request. First name your API's host under
**API hosts that get the PinVault-Token** when you generate the security file. Then copy
[`pinvault-token.mjs`](../backend/pinvault-token.mjs) and call it before you answer a request:

```js
import { checkPinVault } from './pinvault-token.mjs';

const refusal = await checkPinVault(req); // null when the request comes from your genuine app
if (refusal) {
  res.writeHead(401, { 'WWW-Authenticate': 'PinVault-Token error="invalid_token"' }).end();
  return;
}
```

`refusal` is the reason, for your log. After a `401` like this one the app asks for a new token and tries once more by
itself. This check needs no admin key: it reads your server's public keys. [The sample's page](../backend#readme) has its
three settings.

It is worth having in front of `/vault-token` and `/enrollment-token` too, so that only your genuine app can ask for one.
There, also compare the device id the app sends with the one in the token, `did`. It is the phone your server gave the token
to, so no phone can ask in another one's name:

```js
const { did } = JSON.parse(Buffer.from(req.headers['pinvault-token'].split('.')[1], 'base64url').toString());
if (deviceId !== did) return send(403); // only after checkPinVault: before it, nobody has checked the token
```

Which phones get a `PinVault-Token` is up to your rules: see [Device checks](android.md#device-checks). On iPhones, read
[the note on Production](ios.md#device-checks) first.

For another language, read the file as the list of checks. The token is a JWT signed with ES256 and the proof is a DPoP
proof (RFC 9449), so a JWT library you already use helps.

## When something does not work

The answers of your PinVault server to your backend. `device-tokens.mjs` throws them as a `PinVaultRefusal` with `status`
and `error`:

| Answer | What it means | Do |
|---|---|---|
| `403` `Invalid API key` | The admin key is wrong or was replaced | Set the new one. After 30 wrong keys in ten minutes your server answers `429` for a while |
| `404` `vault_file_not_found` | The environment has no file with this name | Compare the name with the panel; upload the file first |
| `404` `environment_not_found` | There is no such environment | Use the `id` from the security file |
| `400` `invalid_device_id`, `invalid_client_id`, or "This change cannot be described for approval" | An id has other characters than letters, digits and `. _ : -`, or more than 64 | Send the device id as the library gives it |
| `409` `change_rejected`, `change_expired` | An administrator said no, or the 24 hours were over: nobody approved, or your backend did not ask again after the approval | Asking again starts a new request |
| `409` `change_stale` | The file was changed between the request and its approval, or the account changed to **One person** meanwhile | Ask again |
| `429` | Too many wrong keys, or 50 requests are already waiting for approval | Approve or reject the waiting ones |
