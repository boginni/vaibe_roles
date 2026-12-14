import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

import '../fixtures/fixture_reader.dart';

void main() {
  test(
    'given a Remotive payload '
    'when parsed '
    'then maps fields and treats the zoneless date as UTC',
    () {
      final json = readJsonFixture('remotive.json')['jobs'][1];

      final job = RemotiveJobModel.fromJson(json);

      expect(job.id, 'remotive:2091165');
      expect(job.source, JobSourceEnum.remotive);
      expect(job.title, 'Full-Stack Developer');
      expect(job.company, 'Fluence International, Inc.');
      expect(job.location, 'Worldwide');
      expect(job.publishedAt, DateTime.utc(2026, 11, 29, 18, 56, 57));
      expect(job.salary, r'$3.5k–$5k/month');
      expect(job.isRemote, isTrue);
      expect(job.description, isNot(contains('<')));
      expect(job.logoUrl, 'https://remotive.com/job/2091165/logo');
    },
  );

  test(
    'given a Remote OK payload '
    'when parsed '
    'then maps fields and ignores zero salaries',
    () {
      final json = readJsonFixture('remote_ok.json')[1];

      final job = RemoteOkJobModel.fromJson(json);

      expect(job.id, 'remoteOk:1138464');
      expect(job.title, 'Senior Account Based Marketing Manager');
      expect(job.company, 'GitLab');
      expect(job.publishedAt, DateTime.utc(2026, 12, 2, 16, 40, 21));
      expect(job.salary, isNull);
      expect(job.logoUrl, isNull);
      expect(job.tags, ['marketing']);
    },
  );

  test(
    'given a Himalayas payload '
    'when parsed '
    'then shortens long location lists and reads epoch seconds',
    () {
      final json = readJsonFixture('himalayas.json')['jobs'][0];

      final job = HimalayasJobModel.fromJson(json);

      expect(job.title, 'DESARROLLADOR FLUTTER');
      expect(job.company, 'XKTalent Inc. - Rimutee');
      expect(job.location, 'Argentina, Bolivia, Colombia +2');
      expect(
        job.publishedAt,
        DateTime.fromMillisecondsSinceEpoch(1795366912000, isUtc: true),
      );
      expect(job.url, startsWith('https://himalayas.app/'));
      expect(job.logoUrl, startsWith('https://cdn-images.himalayas.app/'));
    },
  );

  test(
    'given a Jobicy payload '
    'when parsed '
    'then builds the salary range',
    () {
      final json = readJsonFixture('jobicy.json')['jobs'][0];

      final job = JobicyJobModel.fromJson(json);

      expect(job.id, 'jobicy:165135');
      expect(job.title, 'Web Engineer - JS, TS, Flutter');
      expect(job.company, 'Canonical');
      expect(job.salary, 'USD 48000–70000');
      expect(job.logoUrl, endsWith('.png'));
    },
  );

  test(
    'given a Working Nomads payload '
    'when parsed '
    'then splits comma separated tags',
    () {
      final json = readJsonFixture('working_nomads.json')[0];

      final job = WorkingNomadsJobModel.fromJson(json);

      expect(job.title, 'Senior React Full-stack Developer');
      expect(job.tags, ['react', 'python', 'nodejs', 'ruby', 'english']);
      expect(job.publishedAt, DateTime.utc(2026, 11, 12, 11, 47, 52));
    },
  );

  test(
    'given a We Work Remotely RSS item '
    'when parsed '
    'then splits company from title and parses the RFC 822 date',
    () {
      final item = XmlDocument.parse(
        readFixture('we_work_remotely.rss'),
      ).findAllElements('item').first;

      final job = WeWorkRemotelyJobModel.fromXml(item);

      expect(job.company, 'Included Health');
      expect(job.title, 'Referral Support Advocate (Temp)');
      expect(job.location, 'USA Only');
      expect(job.publishedAt, DateTime.utc(2026, 12, 3, 16, 40, 5));
      expect(job.description, 'Headquarters: Remote & async');
    },
  );

  test(
    'given a Remotar payload '
    'when parsed '
    'then uses the external link and tag names',
    () {
      final json = readJsonFixture('remotar.json')['data'][0];

      final job = RemotarJobModel.fromJson(json);

      expect(job.id, 'remotar:174878');
      expect(job.title, 'Desenvolvedor Mobile Flutter Pleno');
      expect(job.company, 'Digisystem');
      expect(job.url, startsWith('https://jobs.recrutei.com.br/digisystem/'));
      expect(job.isRemote, isTrue);
      expect(job.tags, contains('😎 Pleno'));
    },
  );

  test(
    'given a Get on Board payload with the company expanded '
    'when parsed '
    'then reads the company name and public url',
    () {
      final json = readJsonFixture('get_on_board.json')['data'][0];

      final job = GetOnBoardJobModel.fromJson(json);

      expect(job.title, 'Team Lead Flutter – Tribu B2B');
      expect(job.company, 'Grupo Mariposa');
      expect(job.logoUrl, endsWith('logo_grupo_mariposa.png'));
      expect(job.location, 'Remote');
      expect(
        job.url,
        endsWith('team-lead-flutter-tribu-b2b-grupo-mariposa-remote'),
      );
      expect(job.isRemote, isTrue);
    },
  );

  test(
    'given a Hacker News comment '
    'when parsed '
    'then takes the company from the first pipe segment',
    () {
      final json = readJsonFixture('hacker_news_comments.json')['hits'][0];

      final job = HackerNewsJobModel.fromJson(json);

      expect(job.company, 'Perry Street Software');
      expect(
        job.title,
        startsWith('Senior Ruby Developer; Senior Mobile Developer'),
      );
      expect(job.url, 'https://news.ycombinator.com/item?id=50733390');
      expect(job.isRemote, isTrue);
    },
  );

  test(
    'given a GitHub vagas issue '
    'when parsed '
    'then extracts location prefix and company suffix',
    () {
      final json = readJsonFixture('github_vagas.json')['items'][0];

      final job = GithubVagasJobModel.fromJson(json);

      expect(job.location, 'Valinhos/SP');
      expect(
        job.title,
        'Desenvolvedor(a) Full-stack .NET + React Sênior na Hause Tech',
      );
      expect(job.company, 'Hause Tech');
      expect(job.isRemote, isFalse);
    },
  );

  test(
    'given a Greenhouse job '
    'when parsed '
    'then uses the board company name and decodes escaped HTML',
    () {
      final json = readJsonFixture('greenhouse.json')['jobs'][0];

      final job = GreenhouseJobModel.fromJson(json, companyName: 'BTG Pactual');

      expect(
        job.title,
        'Engenheiro de Software Senior (Flutter) | Digital Equities',
      );
      expect(job.company, 'BTG Pactual');
      expect(job.isRemote, isTrue);
      expect(job.description, isNot(contains('&lt;')));
      expect(job.description, isNot(contains('<')));
    },
  );

  test(
    'given a Lever posting '
    'when parsed '
    'then reads categories and epoch milliseconds',
    () {
      final json = readJsonFixture('lever.json')[0];

      final job = LeverJobModel.fromJson(json, companyName: 'Neon');

      expect(job.title, 'Analista de Suporte Pleno');
      expect(job.location, 'São Paulo');
      expect(job.tags, ['CLT', 'Neon Shared Services']);
      expect(
        job.publishedAt,
        DateTime.fromMillisecondsSinceEpoch(1794311479326, isUtc: true),
      );
      expect(job.isRemote, isFalse);
    },
  );

  test(
    'given an Ashby posting '
    'when parsed '
    'then maps remote flag and plain description',
    () {
      final json = readJsonFixture('ashby.json')['jobs'][0];

      final job = AshbyJobModel.fromJson(json, companyName: 'FlutterFlow');

      expect(job.title, 'General Application - Future Openings');
      expect(job.company, 'FlutterFlow');
      expect(job.isRemote, isTrue);
      expect(job.tags, ['Operations', 'FullTime']);
      expect(job.description, isNotEmpty);
    },
  );

  test(
    'given a Recruitee payload '
    'when parsed '
    'then reads the places, public url and publication date',
    () {
      final json = readJsonFixture('recruitee.json')['offers'][0];

      final job = RecruiteeJobModel.fromJson(
        json,
        companyName: 'Somnio Software',
      );

      expect(job.title, 'Senior Flutter Developer');
      expect(job.location, 'Montevideo, Uruguay');
      expect(job.url, startsWith('https://somniosoftware.recruitee.com/o/'));
      expect(job.publishedAt?.isUtc, isTrue);
      expect(job.description, contains('Flutter and Dart'));
    },
  );

  test(
    'given a jobdata payload '
    'when parsed '
    'then reads the company, its logo and the original url',
    () {
      final json = readJsonFixture('jobdata.json')['results'][0];

      final job = JobdataJobModel.fromJson(json);

      expect(job.title, 'Mobile Engineer (Flutter)');
      expect(job.company, 'Remedy Product Studio');
      expect(job.url, startsWith('https://jobs.lever.co/remedyproductstudio/'));
      expect(job.logoUrl, startsWith('https://jobdataapi.com/media/'));
      expect(job.publishedAt, isNotNull);
      expect(job.isRemote, isTrue);
    },
  );
}
