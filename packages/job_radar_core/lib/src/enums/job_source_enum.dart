enum JobSourceEnum {
  remotive('Remotive', 'https://remotive.com'),
  remoteOk('Remote OK', 'https://remoteok.com'),
  himalayas('Himalayas', 'https://himalayas.app'),
  jobicy('Jobicy', 'https://jobicy.com'),
  workingNomads('Working Nomads', 'https://www.workingnomads.com'),
  weWorkRemotely('We Work Remotely', 'https://weworkremotely.com'),
  remotar('Remotar', 'https://remotar.com.br'),
  getOnBoard('Get on Board', 'https://www.getonbrd.com'),
  hackerNews('Hacker News: Who is hiring?', 'https://news.ycombinator.com'),
  githubVagas('GitHub vagas (BR)', 'https://github.com/frontendbr/vagas'),
  jobdata('jobdata API', 'https://jobdataapi.com'),
  companyBoards('Company career pages', 'https://boards.greenhouse.io'),
  manual('Added manually', '');

  const JobSourceEnum(this.displayName, this.homeUrl);

  final String displayName;
  final String homeUrl;

  bool get isSearchable => this != manual;
}
