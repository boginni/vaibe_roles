globalThis.FormFiller = (() => {
  const { normalize, ownLabel, questionOf, groupQuestion } = globalThis.FieldText;
  const { matchField, findAnswer, isSensitive } = globalThis.FieldMatcher;
  const { ofField, choices, forInput } = globalThis.FieldValue;

  const textTypes = new Set(['text', 'email', 'tel', 'url', 'number', 'date', 'search', 'textarea']);

  // A page could hide fields to collect data the person never sees being filled.
  const isClipped = (element) => {
    for (let parent = element.parentElement; parent; parent = parent.parentElement) {
      const isTiny = parent.clientWidth <= 4 || parent.clientHeight <= 4;

      if (isTiny && ['hidden', 'clip'].includes(getComputedStyle(parent).overflow)) {
        return true;
      }
    }

    return false;
  };

  const isVisible = (element) => {
    const box = element.getBoundingClientRect();

    return (
      box.width > 4 &&
      box.height > 4 &&
      box.right + scrollX > 0 &&
      box.bottom + scrollY > 0 &&
      element.checkVisibility({ opacityProperty: true, visibilityProperty: true }) &&
      !isClipped(element)
    );
  };

  const describe = (element) => ({
    question: questionOf(element),
    technicalNames: [element.name, element.id].filter(Boolean),
    placeholder: element.placeholder ?? '',
    autocomplete: (element.getAttribute('autocomplete') ?? '').split(/\s+/).pop(),
    type: element.type,
    maxLength: element.maxLength,
  });

  const isEmpty = (element) => {
    const value = element.value.trim();

    return !value || (element.type === 'tel' && /^\+?\d{0,4}$/.test(value));
  };

  const announce = (element) => {
    for (const type of ['input', 'change']) {
      element.dispatchEvent(new Event(type, { bubbles: true }));
    }
  };

  const highlight = (element) => {
    element.style.outline = '2px solid #2e9e5b';
    element.style.outlineOffset = '1px';
  };

  const write = (element, value) => {
    const prototype =
      element instanceof HTMLTextAreaElement ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;

    element.focus();
    Object.getOwnPropertyDescriptor(prototype, 'value').set.call(element, value);
    announce(element);
    element.dispatchEvent(new FocusEvent('blur'));
    element.dispatchEvent(new FocusEvent('focusout', { bubbles: true }));
  };

  const valueFor = (info, profile) => {
    const answer = findAnswer(info.question, profile.answers);

    if (answer) {
      return { field: null, value: answer };
    }

    const field = matchField(info);

    return field && { field, value: ofField(field, profile.values) };
  };

  const isSkipped = (element) => element.readOnly || !isVisible(element);

  const fillText = (element, profile, info) => {
    // Pickers drop typed text unless one of their options is chosen.
    if (element.getAttribute('role') === 'combobox' || element.getAttribute('aria-autocomplete') === 'list') {
      return false;
    }

    const found = valueFor(info, profile);
    const value = found?.value && forInput(found.field, found.value, info);

    if (!value) {
      return false;
    }

    write(element, value);
    highlight(element);

    return true;
  };

  const fillSelect = (element, profile, info) => {
    const found = valueFor(info, profile);

    if (!found?.value) {
      return false;
    }

    const wanted = choices(found.field, found.value);
    const option = [...element.options].find(
      (item) =>
        !item.disabled && (wanted.has(normalize(item.textContent)) || (item.value && wanted.has(normalize(item.value)))),
    );

    if (!option) {
      return false;
    }

    element.value = option.value;
    announce(element);
    highlight(element);

    return true;
  };

  const optionLabel = (radio) =>
    ownLabel(radio) || radio.nextElementSibling?.textContent || radio.value;

  const fillRadios = (radios, profile, question) => {
    const found = valueFor({ question, technicalNames: [], placeholder: '' }, profile);

    if (!found?.value) {
      return false;
    }

    const wanted = choices(found.field, found.value);
    const radio = radios.find(
      (item) => !item.disabled && [optionLabel(item), item.value].some((text) => wanted.has(normalize(text))),
    );

    if (!radio) {
      return false;
    }

    radio.click();
    highlight(radio.closest('label') ?? radio);

    return radio.checked;
  };

  const attachResume = (inputs, resume) => {
    const isResume = (input) =>
      /\b(resume|cv|curriculum|curriculo)\b/.test(
        normalize([input.name, input.id, questionOf(input)].join(' ').replaceAll('_', ' ')),
      );
    const isOther = (input) =>
      /\b(cover|carta|photo|foto|avatar|image)\b/.test(normalize([input.name, input.id, questionOf(input)].join(' ')));
    const input =
      inputs.find((item) => isResume(item) && !isOther(item)) ??
      (inputs.length === 1 && !isOther(inputs[0]) ? inputs[0] : null);

    if (!input || input.disabled || input.files.length) {
      return false;
    }

    const bytes = Uint8Array.from(atob(resume.base64), (char) => char.charCodeAt(0));
    const transfer = new DataTransfer();

    transfer.items.add(new File([bytes], resume.name, { type: resume.type }));
    input.files = transfer.files;
    announce(input);

    return true;
  };

  const shorten = (text) => {
    const clean = text.replace(/\s+/g, ' ').replace(/[*✱]/g, '').trim();

    return clean.length > 80 ? `${clean.slice(0, 79)}…` : clean;
  };

  const fill = ({ profile, resume }) => {
    const elements = [...document.querySelectorAll('input, select, textarea')];
    const filled = [];
    const left = [];
    const report = (isFilled, question) => (isFilled ? filled : left).push(shorten(question));

    for (const element of elements) {
      const isSelect = element instanceof HTMLSelectElement;

      if ((!isSelect && !textTypes.has(element.type)) || isSkipped(element) || !isEmpty(element)) {
        continue;
      }

      const info = describe(element);
      const label = info.question || info.placeholder || element.name;

      if (!label) {
        continue;
      }

      // Some fields open only after another one is answered (InHire's city waits
      // for the country): filling again then gets them.
      if (element.disabled || isSensitive(label, ...info.technicalNames)) {
        left.push(shorten(label));
        continue;
      }

      report(isSelect ? fillSelect(element, profile, info) : fillText(element, profile, info), label);
    }

    const groups = Map.groupBy(
      elements.filter((element) => element.type === 'radio' && element.name),
      (radio) => radio.name,
    );

    for (const radios of groups.values()) {
      // Styled radios hide the input itself, so judge by what surrounds it.
      if (radios.some((radio) => radio.checked) || !isVisible(radios[0].closest('label') ?? radios[0].parentElement)) {
        continue;
      }

      const question = groupQuestion(radios);

      report(!isSensitive(question, radios[0].name) && fillRadios(radios, profile, question), question || radios[0].name);
    }

    const hasResume =
      !!resume && attachResume(elements.filter((element) => element.type === 'file'), resume);

    return { filled, left: [...new Set(left)], hasResume };
  };

  return { fill };
})();
