import { config } from './config.js';
import { applyTexts, ask, text } from './texts.js';

const element = (id) => document.getElementById(id);
const show = (...lines) =>
  element('result').replaceChildren(
    ...lines.map((line) => Object.assign(document.createElement('p'), { textContent: line })),
  );
const list = (items) => {
  const node = document.createElement('ul');

  node.append(...items.map((item) => Object.assign(document.createElement('li'), { textContent: item })));
  element('result').append(node);
};

const currentTab = async () => (await chrome.tabs.query({ active: true, currentWindow: true }))[0];

// Company sites often embed the form from another address, which needs its own
// permission.
const embeddedForms = async (tabId) => {
  const [{ result: hosts }] = await chrome.scripting.executeScript({
    target: { tabId },
    func: () => [...document.querySelectorAll('iframe[src]')].map((frame) => new URL(frame.src).hostname),
  });

  const origins = config.formHosts.filter((host) =>
    hosts.some((other) => other === host || other.endsWith(`.${host}`)),
  ).map((host) => `https://*.${host}/*`);

  return origins.length && !(await chrome.permissions.contains({ origins })) ? origins : [];
};

const onFill = async () => {
  element('fill').disabled = true;
  show(text('filling'));

  const { result, error } = await ask({ type: 'fill', tabId: (await currentTab()).id });

  element('fill').disabled = false;

  if (error) {
    const known = ['signedOut', 'emptyProfile', 'unreachable'];

    show(text(known.includes(error) ? error : 'pageNotAllowed'));
    return;
  }

  const { filled, left, hasResume } = result;

  if (!filled.length && !hasResume) {
    show(text('nothingFilled'));
    return;
  }

  show(
    text('filledFields', [`${filled.length}`]),
    ...(hasResume ? [text('resumeAttached')] : []),
    text('reviewAndSubmit'),
  );

  if (left.length) {
    element('result').append(text('leftForYou'));
    list(left.slice(0, 12));
  }
};

const load = async () => {
  applyTexts();

  const { result } = await ask({ type: 'status' });
  const { account, resumeName, siteUrl } = result;

  element('account').textContent = account
    ? text('signedInAs', [account.isGuest ? text('guest') : account.email])
    : text('signedOut');
  element('fill').hidden = !account;
  element('fill').addEventListener('click', onFill);
  element('site').textContent = text(account ? 'editProfile' : 'openSite');
  element('site').addEventListener('click', () =>
    chrome.tabs.create({ url: account ? `${siteUrl}/#/profile` : siteUrl }),
  );
  element('resume').textContent = resumeName ? text('resumeIs', [resumeName]) : text('chooseResume');
  element('resume').addEventListener('click', () => chrome.runtime.openOptionsPage());

  const origins = account ? await embeddedForms((await currentTab()).id).catch(() => []) : [];

  if (origins.length) {
    element('allow').hidden = false;
    element('allow').textContent = text('allowEmbeddedForm');
    element('allow').addEventListener('click', async () => {
      element('allow').hidden = await chrome.permissions.request({ origins });
    });
  }
};

load();
