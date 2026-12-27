// Gets what one phone needs from your PinVault server, after your own sign-in: the access token of a vault file, or a
// one-time enrollment token. Node.js 20 or later, no packages. It runs on your backend only: the admin key it uses can
// change everything on your server, so it never goes into an app, a repository or a log.
//
//   import { vaultToken, enrollmentToken } from './device-tokens.mjs';
//   const answer = await vaultToken({ environment: 'default-tls', file: 'members.json', deviceId });
//   if (answer.waiting) ...        // a second administrator has to approve it first: let the app ask again later
//   else send(answer.token);       // over your own signed-in connection, to that phone only
const SERVER = process.env.PINVAULT_SERVER ?? 'https://panel.YOUR-SERVER.pinvaultcloud.com'; // your panel's address

/** What the server answered instead of a token. `error` is its short name for it, for your log and your decisions. */
export class PinVaultRefusal extends Error {
  constructor(status, error, message) {
    super(`PinVault server: HTTP ${status} ${error}${message ? `: ${message}` : ''}`);
    this.name = 'PinVaultRefusal';
    this.status = status;
    this.error = error;
  }
}

/** Opens one vault file for one phone, until you revoke it. A new token replaces the phone's earlier one for this file. */
export function vaultToken({ environment, file, deviceId }) {
  const path = `/api/v1/config-apis/${encodeURIComponent(environment)}/vault/${encodeURIComponent(file)}/tokens`;
  return ask(path, { deviceId });
}

/** Lets one phone enroll once, within 24 hours. With `deviceUid`, the phone's device id, no other phone can use it. */
export function enrollmentToken({ clientId, deviceUid }) {
  return ask('/api/v1/enrollment-tokens/generate', { clientId, deviceUid });
}

// Requests that wait for a second administrator. With more than one instance of your backend, keep them in a store the
// instances share: a request sent again before it is approved is a new one, and somebody has to approve that too.
const waiting = new Map();
const running = new Map();

/** { token }, or { waiting: the number of the change request } while nobody has approved it. */
function ask(path, body) {
  const json = JSON.stringify(body); // the same text both times: the approval is for exactly this request
  const question = `${path} ${json}`;
  // Two taps are one question. Asked twice, the second vault token would replace the first.
  if (!running.has(question)) running.set(question, answer(question, path, json).finally(() => running.delete(question)));
  return running.get(question);
}

async function answer(question, path, json) {
  const id = waiting.get(question);
  if (id !== undefined) {
    const { status } = await call('GET', `/api/v1/change-requests/${id}`);
    if (status === 'pending') return { waiting: id };
    waiting.delete(question);
    if (status !== 'approved') throw new PinVaultRefusal(409, `change_${status}`, `change request ${id}`); // rejected, expired
  }
  const given = await call('POST', path, json); // after the approval the server runs it, once
  if (given.pendingApproval) {
    waiting.set(question, given.changeRequestId);
    return { waiting: given.changeRequestId };
  }
  return { token: given.token };
}

/**
 * The admin key, looked at before it goes into a header: Node writes a header it does not accept, a line break in it for
 * example, in full into the error it throws, and with that error the key would reach your log.
 */
function adminKey() {
  const key = process.env.PINVAULT_ADMIN_KEY?.trim();
  if (!key) throw new Error('PINVAULT_ADMIN_KEY is not set');
  if (!/^[\x21-\x7e]+$/.test(key)) throw new Error('PINVAULT_ADMIN_KEY holds a space, a line break or a letter no key has');
  return key;
}

async function call(method, path, json) {
  const key = adminKey();
  if (!SERVER.startsWith('https://')) throw new Error('PINVAULT_SERVER must start with https://');
  const response = await fetch(SERVER + path, {
    method,
    headers: { 'X-API-Key': key, ...(json && { 'Content-Type': 'application/json' }) },
    body: json,
    redirect: 'error', // the key goes to your server and nowhere else
    signal: AbortSignal.timeout(10_000),
  });
  const text = await response.text();
  let answer;
  try {
    answer = JSON.parse(text);
  } catch {
    throw new PinVaultRefusal(response.status, 'unreadable', 'the answer is not JSON');
  }
  if (!response.ok) throw new PinVaultRefusal(response.status, answer.error ?? 'refused', answer.message);
  return answer;
}
