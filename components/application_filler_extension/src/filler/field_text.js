globalThis.FieldText = (() => {
  const controls = 'input:not([type=hidden]), select, textarea';

  const normalize = (text) =>
    (text ?? '')
      .normalize('NFD')
      .replace(/[̀-ͯ]/g, '')
      .replace(/([a-z])([A-Z])/g, '$1 $2')
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, ' ')
      .trim();

  const simplify = (text) =>
    normalize(text)
      .replace(/ ?\b(required|optional|obrigatorio|opcional)\b/g, '')
      .replace(/^(please )?(enter|inform|type|digite|informe|insira) /, '')
      .replace(/^(what is|what s|qual e|qual) /, '')
      .replace(/^(your|seu|sua|the|o seu|a sua|o|a) /, '')
      .replace(/^(best|melhor) /, '')
      .trim();

  const textOf = (element) => (element?.innerText || element?.textContent || '').trim();

  const textFromIds = (element, ids) =>
    (ids ?? '')
      .split(/\s+/)
      .filter(Boolean)
      .map((id) => textOf(element.getRootNode().getElementById?.(id)))
      .filter(Boolean)
      .join(' ');

  const ownLabel = (element) => {
    const labels = [...(element.labels ?? [])].map(textOf).filter(Boolean);

    return (
      textFromIds(element, element.getAttribute('aria-labelledby')) ||
      labels.join(' ') ||
      element.getAttribute('aria-label') ||
      ''
    );
  };

  // Many forms don't tie the label to the field: read what is written between
  // the previous field and this one.
  const textBefore = (element, isOwn = (other) => other === element) => {
    let ancestor = element.parentElement;

    for (let level = 0; ancestor && level < 6; level++) {
      const previous = [...ancestor.querySelectorAll(controls)]
        .filter(
          (other) =>
            !isOwn(other) &&
            other.compareDocumentPosition(element) &
              Node.DOCUMENT_POSITION_FOLLOWING,
        )
        .pop();
      const range = document.createRange();

      range.setStart(ancestor, 0);

      if (previous) {
        range.setStartAfter(previous.closest('label') ?? previous);
      }

      range.setEndBefore(element.closest('label') ?? element);

      const text = range.toString().replace(/\s+/g, ' ').trim();

      if (text) {
        return text;
      }

      if (previous) {
        return '';
      }

      ancestor = ancestor.parentElement;
    }

    return '';
  };

  const groupQuestion = (radios) => {
    const first = radios[0];
    const group = first.closest('[role=radiogroup], fieldset');
    const legend = textOf(group?.querySelector('legend'));

    return (
      legend ||
      (group && textFromIds(group, group.getAttribute('aria-labelledby'))) ||
      group?.getAttribute('aria-label') ||
      textBefore(first, (other) => radios.includes(other))
    );
  };

  const questionOf = (element) => ownLabel(element) || textBefore(element);

  return { normalize, simplify, ownLabel, questionOf, groupQuestion };
})();
