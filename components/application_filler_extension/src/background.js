import { currentSession, loadProfile, updateSession } from './account.js';
import { config } from './config.js';

const fillerFiles = ['field_text', 'field_matcher', 'field_value', 'form_filler'].map(
  (name) => `filler/${name}.js`,
);

// Keeps the sign-in and the résumé away from scripts that run inside pages.
chrome.storage.local.setAccessLevel?.({ accessLevel: 'TRUSTED_CONTEXTS' });

const fillTab = async (tabId) => {
  const [profile, { resume }] = await Promise.all([
    loadProfile(),
    chrome.storage.local.get('resume'),
  ]);
  const target = { tabId, allFrames: true };

  await chrome.scripting.executeScript({ target, files: fillerFiles });

  const frames = await chrome.scripting.executeScript({
    target,
    func: (data) => globalThis.FormFiller.fill(data),
    args: [{ profile, resume: resume ?? null }],
  });
  const results = frames.map((frame) => frame.result).filter(Boolean);

  return {
    filled: results.flatMap((result) => result.filled),
    left: results.flatMap((result) => result.left),
    hasResume: results.some((result) => result.hasResume),
  };
};

const status = async () => {
  const session = await currentSession();
  const { resume } = await chrome.storage.local.get('resume');

  return {
    account: session && { email: session.email, isGuest: session.isGuest },
    resumeName: resume?.name ?? null,
    siteUrl: config.siteUrl,
  };
};

const isFromSite = (sender) => config.siteOrigins.some((origin) =>
  origin === 'http://localhost'
    ? new URL(sender.url).hostname === 'localhost'
    : new URL(sender.url).origin === origin,
);

const isFromExtension = (sender) => sender.url?.startsWith(chrome.runtime.getURL(''));

const handle = async (message, sender) => {
  if (message.type === 'session' && isFromSite(sender)) {
    return updateSession(message.session, new URL(sender.url).origin);
  }

  if (!isFromExtension(sender)) {
    throw new Error('notAllowed');
  }

  switch (message.type) {
    case 'status':
      return status();
    case 'fill':
      return fillTab(message.tabId);
  }
};

chrome.runtime.onMessage.addListener((message, sender, respond) => {
  handle(message, sender).then(
    (result) => respond({ result }),
    (error) => respond({ error: error.message }),
  );

  return true;
});
