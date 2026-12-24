// Lets only your genuine app into your own API: checks the PinVault-Token and PinVault-Proof headers that the app's
// pinned requests carry. Node.js 20 or later, no packages. Copy it, or read it as the list of checks for your language.
//
//   import { checkPinVault } from './pinvault-token.mjs';
//   const refusal = await checkPinVault(req);           // req: Node's IncomingMessage (Express has the same fields)
//   if (refusal) {
//     res.writeHead(401, { 'WWW-Authenticate': 'PinVault-Token error="invalid_token"' }).end();   // the app fetches a
//     return;                                                                                     // new token and retries
//   }
import { createHash, createPublicKey, verify } from 'node:crypto';

const SERVER = process.env.PINVAULT_SERVER ?? 'https://panel.YOUR-SERVER.pinvaultcloud.com'; // your panel's address
const AUDIENCE = process.env.PINVAULT_AUDIENCE ?? 'default-tls'; // the environment's id: configApi "id" in pinvault_security.json
const ORIGIN = process.env.PINVAULT_ORIGIN ?? 'https://api.example.com'; // your API, as the app calls it

/** Null when the request comes from your genuine app, else the reason, for your log. */
export async function checkPinVault(req) {
  try {
    const now = Date.now() / 1000;

    // 1. The token: signed by your PinVault server, for this environment, not expired.
    const token = req.headers['pinvault-token'];
    if (!token) return 'no token';
    const t = parse(token);
    if (!signed(t, await serverKey(t.header.kid))) return 'token signature';
    if (t.payload.iss !== 'pinvault' || t.payload.aud !== AUDIENCE) return 'token of another server';
    if (!(t.payload.exp > now - 60)) return 'token expired';

    // 2. The proof: made by the phone the token was given to, for this one request. A stolen token has none.
    const proof = req.headers['pinvault-proof'];
    if (!proof) return 'no proof';
    const p = parse(proof);
    const { crv, kty, x, y } = p.header.jwk;
    if (p.header.typ !== 'dpop+jwt' || !signed(p, createPublicKey({ key: { crv, kty, x, y }, format: 'jwk' }))) return 'proof signature';
    if (sha256(JSON.stringify({ crv, kty, x, y })) !== t.payload.cnf?.jkt) return 'proof of another phone';
    if (p.payload.htm !== req.method || p.payload.htu !== ORIGIN + req.url.split('?')[0]) return 'proof for another request';
    if (p.payload.ath !== sha256(token)) return 'proof for another token';
    if (!(Math.abs(now - p.payload.iat) <= 60)) return 'proof out of date';
    if (!firstUse(p.payload.jti, now)) return 'proof used before';
    return null;
  } catch (e) {
    return `unreadable: ${e.message}`; // whatever cannot be checked is refused
  }
}

const sha256 = (s) => createHash('sha256').update(s).digest('base64url');

function parse(jwt) {
  const [h, p, s] = jwt.split('.');
  const json = (part) => JSON.parse(Buffer.from(part, 'base64url').toString());
  return { header: json(h), payload: json(p), data: Buffer.from(`${h}.${p}`), signature: Buffer.from(s, 'base64url') };
}

function signed(jwt, key) {
  return jwt.header.alg === 'ES256' && verify('sha256', jwt.data, { key, dsaEncoding: 'ieee-p1363' }, jwt.signature);
}

// Your server's public keys, kept for five minutes. An unknown key id asks again, at most every ten seconds.
let keys = new Map();
let askedAt = 0;
async function serverKey(kid) {
  const age = Date.now() - askedAt;
  if (age > 300_000 || (!keys.has(kid) && age > 10_000)) {
    askedAt = Date.now();
    try {
      const answer = await fetch(`${SERVER}/api/v1/attestation/jwks`, { signal: AbortSignal.timeout(5000) });
      if (!answer.ok) throw new Error(`HTTP ${answer.status}`);
      keys = new Map((await answer.json()).keys.map((k) => [k.kid, createPublicKey({ key: k, format: 'jwk' })]));
    } catch (e) {
      if (!keys.has(kid)) throw new Error(`the server's keys: ${e.message}`); // known keys go on working
    }
  }
  if (!keys.has(kid)) throw new Error('unknown key');
  return keys.get(kid);
}

// Each proof counts once. With more than one instance of your backend, keep these ids in a store they share.
const used = new Map();
function firstUse(jti, now) {
  if (typeof jti !== 'string' || used.has(jti)) return false;
  used.set(jti, now);
  for (const [id, at] of used) {
    if (now - at <= 130) break; // the oldest come first
    used.delete(id);
  }
  return true;
}
