globalThis.FieldMatcher = (() => {
  const { normalize, simplify } = globalThis.FieldText;

  // Never filled, not even from a saved answer: these are the person's call.
  const sensitive =
    /\b(privacy|privacidade|consent\w*|lgpd|gdpr|terms|termos|gender|genero|race|raca|cor|colou?r|ethnic\w*|etni\w*|sexual\w*|disab\w*|deficien\w*|pcd|veteran\w*|pronouns?|pronomes?|diversity|diversidade|captcha|recaptcha|password|senha)\b/;

  const aboutSomeoneElse =
    /\b(refer\w*|indic\w*|emergenc\w*|mae|pai|mother|father|manager|gestor|recruiter|school|escola|universi\w*|spouse|conjuge|friend|amigo|colleague)\b/;

  const yesOrNoQuestion =
    /^(do|does|did|have|has|are|is|can|could|would|will|voce|possui|tem|ja)\b/;

  const rules = [
    ['cpf', /\bcpf\b/],
    ['linkedIn', /linked ?in/],
    ['gitHub', /git ?hub/],
    ['birthDate', /(birth|nascimento|nacimiento|\bdob\b)/, /\b(country|pais|city|cidade|place|local)\b/],
    ['portfolio', /(portfolio|website|site pessoal|personal (site|page))/, /\b(company|empresa)\b/],
    ['postalCode', /(postal|post ?code|\bzip\b|\bcep\b)/],
    ['coverLetter', /(cover letter|carta de apresentacao|motivation letter)/],
    ['salaryExpectation', /(salar\w*|compensation|remuneracao|pretensao)/, /\b(hour\w*|hora|usd|dollars?|eur|euros?|gbp|year\w*|annual\w*|anual|current|atual|last|ultimo)\b/],
    ['yearsOfExperience', /(years of (professional |work |total )?experience|anos de experiencia|tempo de experiencia)$/],
    ['englishLevel', /(nivel (de|do) (seu )?ingles|english (level|proficiency|fluency)|level of english|^ingles$|^english$)/],
    ['availability', /(availability|disponibilidade|notice period|aviso previo|start date|data de inicio)/, /\b(viage\w*|viajar|travel|mudanca|relocat\w*|hibrid\w*|presencial|interview|entrevista)\b/],
    ['currentCompany', /((current|atual|most recent) (company|employer|empresa)|empresa atual|^(company|org|organization|empresa)( name)?$)/],
    ['currentTitle', /((current|most recent) (job )?(title|role|position|job)|cargo atual|^(job title|cargo|headline)$)/],
    ['email', /\be ?mail\b/],
    ['phone', /(\bphone\b|telefone|celular|whatsapp|mobile number|^mobile$)/, /\b(country|pais|ddi)\b/],
    ['firstName', /^(first name|firstname|given name|primeiro nome)$/],
    ['lastName', /^(last name|lastname|surname|family name|sobrenome|ultimo nome)$/],
    ['fullName', /^(candidate |systemfield )?(full ?name|name|nome|nome completo|nome e sobrenome|first and last name)$/],
    ['country', /^(country|pais)( (of|de) (origin|residence|origem|residencia))?$/],
    ['state', /^(state|estado|uf|province|state province|estado uf)$/],
    ['city', /^(current )?(city|cidade|town|municipio)( (atual|of residence|de residencia|onde (voce )?(mora|reside)))?$/],
    ['location', /^((current )?location|localizacao( atual)?|city and country|city country)$/],
    ['address', /^(street address|address|address line 1|endereco|endereco completo|street|rua|logradouro)$/],
  ];

  // Distinct enough to trust in the field's technical name alone.
  const trustedInNames = new Set(['cpf', 'linkedIn', 'gitHub', 'postalCode', 'email']);

  const autocompletes = {
    name: 'fullName',
    'given-name': 'firstName',
    'family-name': 'lastName',
    email: 'email',
    tel: 'phone',
    'street-address': 'address',
    'address-line1': 'address',
    'address-level1': 'state',
    'address-level2': 'city',
    'postal-code': 'postalCode',
    country: 'country',
    'country-name': 'country',
    organization: 'currentCompany',
    'organization-title': 'currentTitle',
    bday: 'birthDate',
  };

  const matchText = (text) => {
    const simple = simplify(text);

    if (
      !simple ||
      simple.length > 90 ||
      aboutSomeoneElse.test(simple) ||
      yesOrNoQuestion.test(simple)
    ) {
      return null;
    }

    return (
      rules.find(([, pattern, except]) => pattern.test(simple) && !except?.test(simple))?.[0] ??
      null
    );
  };

  const isSensitive = (...texts) => texts.some((text) => sensitive.test(normalize(text)));

  const matchField = ({ question, technicalNames, placeholder, autocomplete, type }) => {
    const byAutocomplete = autocompletes[autocomplete];

    if (byAutocomplete) {
      return byAutocomplete;
    }

    const byQuestion = matchText(question);

    if (byQuestion) {
      return byQuestion;
    }

    const simple = simplify(question);

    if (!simple) {
      for (const text of [...technicalNames, placeholder]) {
        const field = matchText(text);

        if (field) {
          return field;
        }
      }
    }

    const byName = technicalNames.map(matchText).find((field) => trustedInNames.has(field));

    if (byName && simple.length <= 60) {
      return byName;
    }

    if (aboutSomeoneElse.test(simple)) {
      return null;
    }

    return { email: 'email', tel: 'phone' }[type] ?? null;
  };

  const findAnswer = (question, answers) => {
    const asked = normalize(question);

    if (!asked) {
      return null;
    }

    const found =
      answers.find((item) => normalize(item.question) === asked) ??
      answers.find((item) => {
        const saved = normalize(item.question);

        return saved.length >= 8 && ` ${asked} `.includes(` ${saved} `);
      });

    return found?.answer ?? null;
  };

  return { matchField, findAnswer, isSensitive };
})();
