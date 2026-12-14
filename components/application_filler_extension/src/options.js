import { applyTexts, text } from './texts.js';

const maxBytes = 5 * 1024 * 1024;
const element = (id) => document.getElementById(id);

const toBase64 = (file) =>
  new Promise((resolve, reject) => {
    const reader = new FileReader();

    reader.onload = () => resolve(reader.result.split(',')[1]);
    reader.onerror = () => reject(reader.error);
    reader.readAsDataURL(file);
  });

const showCurrent = async () => {
  const { resume } = await chrome.storage.local.get('resume');

  element('current').textContent = resume ? text('resumeIs', [resume.name]) : text('noResume');
  element('remove').hidden = !resume;
};

element('file').addEventListener('change', async ({ target }) => {
  const [file] = target.files;

  if (!file) {
    return;
  }

  const isPdf = (await file.slice(0, 5).text()) === '%PDF-';

  if (!isPdf || file.size > maxBytes) {
    element('message').textContent = text('resumeNotAccepted');
    return;
  }

  await chrome.storage.local.set({
    resume: { name: file.name, type: 'application/pdf', base64: await toBase64(file) },
  });
  element('message').textContent = text('resumeSaved');
  await showCurrent();
});

element('remove').addEventListener('click', async () => {
  await chrome.storage.local.remove('resume');
  element('message').textContent = '';
  await showCurrent();
});

applyTexts();
showCurrent();
