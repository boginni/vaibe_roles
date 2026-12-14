export const text = (name, values) => chrome.i18n.getMessage(name, values);

export const applyTexts = () => {
  document.documentElement.lang = chrome.i18n.getUILanguage();

  for (const node of document.querySelectorAll('[data-text]')) {
    node.textContent = text(node.dataset.text);
  }
};

export const ask = (message) => chrome.runtime.sendMessage(message);
