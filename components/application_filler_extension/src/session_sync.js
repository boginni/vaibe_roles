// Runs only on the Flutter Jobs website: hands its sign-in to the extension.
// The storage event doesn't fire in the tab that made the change, so look again
// from time to time.
const sessionKey = 'feature_auth_session';
let sent;

const readSession = () => {
  try {
    return JSON.parse(JSON.parse(localStorage.getItem(sessionKey)));
  } catch {
    return null;
  }
};

const sync = async () => {
  const stored = localStorage.getItem(sessionKey);

  if (stored === sent) {
    return;
  }

  try {
    await chrome.runtime.sendMessage({ type: 'session', session: readSession() });
    sent = stored;
  } catch {
    // The extension was reloaded or removed: this copy can't reach it anymore.
    if (!chrome.runtime?.id) {
      clearInterval(timer);
    }
  }
};

const timer = setInterval(sync, 2000);
sync();
