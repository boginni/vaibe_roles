globalThis.FieldValue = (() => {
  const { normalize } = globalThis.FieldText;

  const brazilianStates = {
    AC: 'Acre', AL: 'Alagoas', AP: 'Amapá', AM: 'Amazonas', BA: 'Bahia', CE: 'Ceará',
    DF: 'Distrito Federal', ES: 'Espírito Santo', GO: 'Goiás', MA: 'Maranhão',
    MT: 'Mato Grosso', MS: 'Mato Grosso do Sul', MG: 'Minas Gerais', PA: 'Pará',
    PB: 'Paraíba', PR: 'Paraná', PE: 'Pernambuco', PI: 'Piauí', RJ: 'Rio de Janeiro',
    RN: 'Rio Grande do Norte', RS: 'Rio Grande do Sul', RO: 'Rondônia', RR: 'Roraima',
    SC: 'Santa Catarina', SP: 'São Paulo', SE: 'Sergipe', TO: 'Tocantins',
  };

  const links = new Set(['linkedIn', 'gitHub', 'portfolio']);
  const yesWords = ['yes', 'sim', 'si', 'true'];
  const noWords = ['no', 'nao', 'false'];

  const countryNames = (country) => {
    const wanted = normalize(country);
    const languages = ['en', 'pt', 'es'].map(
      (language) => new Intl.DisplayNames([language], { type: 'region', fallback: 'none' }),
    );
    const letters = [...'ABCDEFGHIJKLMNOPQRSTUVWXYZ'];

    for (const first of letters) {
      for (const second of letters) {
        const code = first + second;
        const names = languages.map((language) => language.of(code)).filter(Boolean);

        if (names.length && [code, ...names].some((name) => normalize(name) === wanted)) {
          return [code, ...names];
        }
      }
    }

    return [country];
  };

  const stateNames = (state) =>
    Object.entries(brazilianStates).find((entry) =>
      entry.some((name) => normalize(name) === normalize(state)),
    ) ?? [state];

  const ofField = (field, values) => {
    const names = (values.fullName ?? '').split(/\s+/).filter(Boolean);

    switch (field) {
      case 'firstName':
        return names[0] ?? '';
      case 'lastName':
        return names.slice(1).join(' ');
      case 'location':
        return [values.city, values.state, values.country].filter(Boolean).join(', ');
      default:
        return values[field] ?? '';
    }
  };

  const choices = (field, value) => {
    const wanted = normalize(value);
    const groups = [yesWords, noWords].filter((words) => words.includes(wanted));

    if (field === 'country') {
      groups.push(countryNames(value));
    }

    if (field === 'state') {
      groups.push(stateNames(value));
    }

    return new Set([wanted, ...groups.flat().map(normalize)]);
  };

  const toNumber = (text) => {
    const found = text.match(/\d[\d.,]*/g);

    if (found?.length !== 1 || /\d\s*k\b/i.test(text)) {
      return null;
    }

    const digits = found[0].replace(/[.,]$/, '');
    const cents = digits.match(/[.,](\d{1,2})$/);
    const whole = (cents ? digits.slice(0, cents.index) : digits).replace(/\D/g, '');

    return Number(`${whole}.${cents?.[1] ?? 0}`);
  };

  const toDate = (text) => {
    const parts = text.match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})$/);

    return parts && { day: parts[1].padStart(2, '0'), month: parts[2].padStart(2, '0'), year: parts[3] };
  };

  // Null when the value can't be written in the way this field expects.
  const forInput = (field, value, { type, placeholder, maxLength }) => {
    if (type === 'number') {
      const number = toNumber(value);

      return number === null ? null : `${number}`;
    }

    if (field === 'salaryExpectation' && /0[.,]00$/.test(placeholder.trim())) {
      const number = toNumber(value);

      return number === null
        ? null
        : number.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' }).replace(/\s/g, ' ');
    }

    if (type === 'date' || field === 'birthDate') {
      const date = toDate(value);

      if (!date) {
        return type === 'date' ? null : value;
      }

      if (type === 'date') {
        return `${date.year}-${date.month}-${date.day}`;
      }

      return /^mm/i.test(placeholder)
        ? `${date.month}/${date.day}/${date.year}`
        : `${date.day}/${date.month}/${date.year}`;
    }

    if ((type === 'url' || links.has(field)) && !/^https?:\/\//i.test(value)) {
      return /^\S+\.\S+$/.test(value) ? `https://${value}` : type === 'url' ? null : value;
    }

    return maxLength > 0 && value.length > maxLength ? null : value;
  };

  return { ofField, choices, forInput };
})();
