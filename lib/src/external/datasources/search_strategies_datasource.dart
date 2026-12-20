import '../../domain/dto/entities/search_strategy_entity.dart';
import '../../domain/dto/enums/search_strategy_category_enum.dart';

class SearchStrategiesDatasource {
  const SearchStrategiesDatasource();

  Future<List<SearchStrategyEntity>> getStrategies(String keyword) async {
    final encodedKeyword = Uri.encodeQueryComponent(keyword);
    final slug = Uri.encodeComponent(
      keyword.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-'),
    );

    SearchStrategyEntity s(
      String name,
      SearchStrategyCategoryEnum category,
      String url,
    ) {
      final query = Uri.parse(url).queryParameters['q'] ?? '';
      final site = RegExp(r'site:([\w.-]+)').firstMatch(query)?.group(1);

      return SearchStrategyEntity(
        name: name,
        category: category,
        url: url,
        iconUrl: site == null ? null : 'https://$site',
      );
    }

    String google(String query) {
      return 'https://www.google.com/search?tbs=qdr:m&q='
          '${Uri.encodeQueryComponent(query)}';
    }

    const big = SearchStrategyCategoryEnum.bigBoards;
    const br = SearchStrategyCategoryEnum.brazil;
    const remote = SearchStrategyCategoryEnum.remoteAndInternational;
    const talent = SearchStrategyCategoryEnum.talentMarketplaces;
    const social = SearchStrategyCategoryEnum.communitiesAndSocial;
    const ats = SearchStrategyCategoryEnum.companyCareerPages;

    return [
      s(
        'LinkedIn: last 7 days',
        big,
        'https://www.linkedin.com/jobs/search/?keywords=$encodedKeyword&f_TPR=r604800',
      ),
      s(
        'LinkedIn: remote, Brazil',
        big,
        'https://www.linkedin.com/jobs/search/?keywords=$encodedKeyword&location=Brazil&f_WT=2',
      ),
      s(
        'LinkedIn: remote, worldwide',
        big,
        'https://www.linkedin.com/jobs/search/?keywords=$encodedKeyword&location=Worldwide&f_WT=2',
      ),
      s(
        'Indeed Brasil',
        big,
        'https://br.indeed.com/jobs?q=$encodedKeyword&fromage=7',
      ),
      s(
        'Indeed (remote)',
        big,
        'https://www.indeed.com/jobs?q=$encodedKeyword&l=Remote',
      ),
      s(
        'Glassdoor',
        big,
        'https://www.glassdoor.com.br/Vaga/vagas.htm?sc.keyword=$encodedKeyword',
      ),
      s(
        'Google Jobs',
        big,
        'https://www.google.com/search?ibp=htl;jobs&q=$encodedKeyword+developer',
      ),
      s('Gupy', br, 'https://portal.gupy.io/job-search/term=$encodedKeyword'),
      s('Programathor', br, 'https://programathor.com.br/jobs-$slug'),
      s(
        'GeekHunter',
        br,
        'https://www.geekhunter.com.br/vagas?search=$encodedKeyword',
      ),
      s('Coodesh', br, 'https://coodesh.com/vagas?q=$encodedKeyword'),
      s('Remotar', br, 'https://remotar.com.br/search/jobs?q=$encodedKeyword'),
      s('Trampos', br, 'https://trampos.co/oportunidades?tr=$encodedKeyword'),
      s('Vagas.com', br, 'https://www.vagas.com.br/vagas-de-$slug'),
      s('Catho', br, 'https://www.catho.com.br/vagas/$slug/'),
      s(
        'InfoJobs',
        br,
        'https://www.infojobs.com.br/empregos.aspx?palabra=$encodedKeyword',
      ),
      s(
        'GitHub: Brazilian job repos',
        br,
        'https://github.com/search?type=issues&s=created&o=desc&q='
            '${Uri.encodeQueryComponent('$keyword is:open repo:frontendbr/vagas repo:backend-br/vagas repo:androiddevbr/vagas repo:CocoaHeadsBrasil/vagas')}',
      ),
      s(
        'Flutter Jobs (flutterjobs.com)',
        remote,
        'https://www.flutterjobs.com',
      ),
      s('Flutter Jobs (flutterjobs.info)', remote, 'https://flutterjobs.info'),
      s(
        'We Work Remotely',
        remote,
        'https://weworkremotely.com/remote-jobs/search?term=$encodedKeyword',
      ),
      s('Remote OK', remote, 'https://remoteok.com/remote-$slug-jobs'),
      s(
        'Remotive',
        remote,
        'https://remotive.com/remote-jobs?search=$encodedKeyword',
      ),
      s('Himalayas', remote, 'https://himalayas.app/jobs?q=$encodedKeyword'),
      s(
        'Get on Board (LATAM)',
        remote,
        'https://www.getonbrd.com/jobs?q=$encodedKeyword',
      ),
      s(
        'Wellfound (startups)',
        remote,
        'https://wellfound.com/role/r/$slug-developer',
      ),
      s(
        'Jobgether',
        remote,
        'https://jobgether.com/remote-jobs?search=$encodedKeyword',
      ),
      s(
        'Landing.jobs (Europe)',
        remote,
        'https://landing.jobs/jobs?q=$encodedKeyword',
      ),
      s(
        'Relocate.me (relocation)',
        remote,
        'https://relocate.me/search?query=$encodedKeyword',
      ),
      s(
        'EU Remote Jobs',
        remote,
        'https://euremotejobs.com/?s=$encodedKeyword',
      ),
      s(
        'Welcome to the Jungle',
        remote,
        'https://www.welcometothejungle.com/en/jobs?query=$encodedKeyword',
      ),
      s(
        'Arbeitnow (Germany)',
        remote,
        'https://www.arbeitnow.com/?search=$encodedKeyword',
      ),
      s('Arc.dev', talent, 'https://arc.dev/remote-jobs/$slug'),
      s('Torre', talent, 'https://torre.ai/search/jobs?q=$encodedKeyword'),
      s('Turing', talent, 'https://www.turing.com/jobs'),
      s('Revelo', talent, 'https://www.revelo.com.br/vagas'),
      s('Lemon.io', talent, 'https://www.lemon.io/for-developers'),
      s(
        'Workana (freelance)',
        talent,
        'https://www.workana.com/jobs?query=$encodedKeyword',
      ),
      s(
        '99Freelas (freelance)',
        talent,
        'https://www.99freelas.com.br/projects?q=$encodedKeyword',
      ),
      s(
        'Upwork (freelance)',
        talent,
        'https://www.upwork.com/nx/search/jobs/?q=$encodedKeyword',
      ),
      s(
        'LinkedIn posts: "hiring"',
        social,
        'https://www.linkedin.com/search/results/content/?sortBy=%22date_posted%22&keywords='
            '${Uri.encodeQueryComponent('hiring $keyword')}',
      ),
      s(
        'LinkedIn posts: "contratando"',
        social,
        'https://www.linkedin.com/search/results/content/?sortBy=%22date_posted%22&keywords='
            '${Uri.encodeQueryComponent('contratando $keyword')}',
      ),
      s(
        'X: hiring posts',
        social,
        'https://x.com/search?f=live&q='
            '${Uri.encodeQueryComponent('(hiring OR vaga) $keyword')}',
      ),
      s(
        'Bluesky: hiring posts',
        social,
        'https://bsky.app/search?q=${Uri.encodeQueryComponent('hiring $keyword')}',
      ),
      s(
        'Reddit r/FlutterDev: hiring',
        social,
        'https://www.reddit.com/r/FlutterDev/search/?restrict_sr=1&sort=new&q=hiring',
      ),
      s(
        'HN: Who is hiring? threads',
        social,
        'https://hn.algolia.com/?dateRange=pastMonth&type=comment&query=$encodedKeyword',
      ),
      s('Greenhouse boards', ats, google('site:boards.greenhouse.io $keyword')),
      s(
        'Greenhouse job-boards',
        ats,
        google('site:job-boards.greenhouse.io $keyword'),
      ),
      s('Lever', ats, google('site:jobs.lever.co $keyword')),
      s('Ashby', ats, google('site:jobs.ashbyhq.com $keyword')),
      s('Workable', ats, google('site:apply.workable.com $keyword')),
      s('Recruitee', ats, google('site:recruitee.com $keyword')),
      s(
        'SmartRecruiters',
        ats,
        google('site:jobs.smartrecruiters.com $keyword'),
      ),
      s('Gupy career pages', ats, google('site:gupy.io $keyword')),
      s('InHire career pages', ats, google('site:inhire.app $keyword')),
      s(
        'Sólides career pages',
        ats,
        google('site:vagas.solides.com.br $keyword'),
      ),
      s(
        'Recrutei career pages',
        ats,
        google('site:jobs.recrutei.com.br $keyword'),
      ),
      s(
        'Kenoby / Quickin',
        ats,
        google('(site:jobs.kenoby.com OR site:jobs.quickin.io) $keyword'),
      ),
    ];
  }
}
