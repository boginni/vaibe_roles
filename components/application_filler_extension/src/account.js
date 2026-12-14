import { config } from './config.js';

const storageKey = 'session';
const expiryMargin = 60 * 1000;

const read = async () => (await chrome.storage.local.get(storageKey))[storageKey] ?? null;

export const currentSession = read;

export const updateSession = async (session, origin) => {
  if (session?.refreshToken && session?.id) {
    const { id, email, isGuest, accessToken, refreshToken, expiresAt } = session;

    await chrome.storage.local.set({
      [storageKey]: { id, email, isGuest, accessToken, refreshToken, expiresAt, origin },
    });

    return;
  }

  // Signed out on one address of the site says nothing about another.
  if ((await read())?.origin === origin) {
    await chrome.storage.local.remove(storageKey);
  }
};

const refresh = async (session) => {
  const response = await fetch(`${config.tokenUrl}?key=${config.apiKey}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ grant_type: 'refresh_token', refresh_token: session.refreshToken }),
  });

  if (response.status === 400 || response.status === 403) {
    await chrome.storage.local.remove(storageKey);

    throw new Error('signedOut');
  }

  if (!response.ok) {
    throw new Error('unreachable');
  }

  const data = await response.json();
  const refreshed = {
    ...session,
    accessToken: data.id_token,
    refreshToken: data.refresh_token,
    expiresAt: new Date(Date.now() + Number(data.expires_in) * 1000).toISOString(),
  };

  if ((await read())?.id === session.id) {
    await chrome.storage.local.set({ [storageKey]: refreshed });
  }

  return refreshed;
};

const validSession = async () => {
  const session = await read();

  if (!session) {
    throw new Error('signedOut');
  }

  const isValid = session.accessToken && Date.parse(session.expiresAt) - expiryMargin > Date.now();

  return isValid ? session : refresh(session);
};

const decode = (value) => {
  if (value.mapValue) {
    return decodeFields(value.mapValue.fields);
  }

  if (value.arrayValue) {
    return (value.arrayValue.values ?? []).map(decode);
  }

  return value.stringValue ?? null;
};

const decodeFields = (fields) =>
  Object.fromEntries(Object.entries(fields ?? {}).map(([name, value]) => [name, decode(value)]));

// Same document as CandidateProfile in packages/job_radar_cloud.
export const loadProfile = async () => {
  const session = await validSession();
  const response = await fetch(
    `${config.firestoreUrl}/projects/${config.projectId}/databases/(default)/documents/users/${session.id}/profile/main`,
    { headers: { Authorization: `Bearer ${session.accessToken}` } },
  );

  if (response.status === 404) {
    throw new Error('emptyProfile');
  }

  if (!response.ok) {
    throw new Error('unreachable');
  }

  const { values, answers } = decodeFields((await response.json()).fields);
  const profile = { values: values ?? {}, answers: answers ?? [] };

  if (!Object.keys(profile.values).length && !profile.answers.length) {
    throw new Error('emptyProfile');
  }

  return profile;
};
