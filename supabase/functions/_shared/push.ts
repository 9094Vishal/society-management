// Firebase Cloud Messaging (HTTP v1), shared by Edge Functions.
// Needs the FCM_SERVICE_ACCOUNT secret (the service-account JSON file).
// NOT YET RUN: no Firebase project yet.

type ServiceAccount = { client_email: string; private_key: string; project_id: string };

let cached: { token: string; expires: number } | null = null;

async function accessToken(sa: ServiceAccount): Promise<string> {
  if (cached && cached.expires > Date.now() + 60_000) return cached.token;
  const b64url = (data: Uint8Array | string) =>
    btoa(typeof data === 'string' ? data : String.fromCharCode(...data)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claims = b64url(JSON.stringify({
    iss: sa.client_email,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    iat: now,
    exp: now + 3600,
  }));
  const pem = sa.private_key.replace(/-----[^-]+-----/g, '').replace(/\s/g, '');
  const key = await crypto.subtle.importKey(
    'pkcs8',
    Uint8Array.from(atob(pem), (c) => c.charCodeAt(0)),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = new Uint8Array(await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(`${header}.${claims}`)));
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: `${header}.${claims}.${b64url(signature)}`,
    }),
  });
  if (!res.ok) throw new Error(`Google token ${res.status}`);
  const body = await res.json();
  cached = { token: body.access_token, expires: Date.now() + body.expires_in * 1000 };
  return cached.token;
}

/**
 * Sends one notification to each token. Returns the tokens that got it and
 * the ones Firebase says are dead (app uninstalled), for the caller to forget.
 * Returns nothing sent when FCM_SERVICE_ACCOUNT is not set.
 */
export async function sendPush(
  tokens: string[],
  message: { title: string; body: string; data: Record<string, string>; channel: 'gate' | 'alarm' | 'general' },
): Promise<{ delivered: string[]; dead: string[] }> {
  const saFile = Deno.env.get('FCM_SERVICE_ACCOUNT');
  if (!saFile || tokens.length === 0) return { delivered: [], dead: [] };
  const sa = JSON.parse(saFile) as ServiceAccount;
  const auth = await accessToken(sa);
  const delivered: string[] = [];
  const dead: string[] = [];
  await Promise.all(tokens.map(async (token) => {
    const res = await fetch(`https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${auth}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        message: {
          token,
          notification: { title: message.title, body: message.body },
          data: message.data,
          // Alarms use a separate Android channel the app sets to bypass Do Not Disturb (FR-COM-04).
          android: { priority: 'HIGH', notification: { channel_id: message.channel } },
          apns: { headers: { 'apns-priority': '10' }, payload: { aps: { sound: 'default', 'interruption-level': message.channel === 'alarm' ? 'critical' : 'time-sensitive' } } },
        },
      }),
    });
    if (res.ok) delivered.push(token);
    else if (res.status === 404 || res.status === 400) dead.push(token);
  }));
  return { delivered, dead };
}
