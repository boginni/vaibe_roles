@Tags(['live'])
library;

import 'dart:io';

import 'package:job_radar_core/job_radar_core.dart';
import 'package:test/test.dart';

void main() {
  test(
    'given the real job sources '
    'when searching for flutter '
    'then most sources answer and Flutter jobs are found',
    () async {
      final service = JobSearchService(
        createDefaultJobSources(
          createJobRadarDio(),
          githubToken: Platform.environment['GITHUB_TOKEN'] ?? '',
        ),
      );

      final value = await service.search(const SearchJobsParamsEntity());

      final out = StringBuffer()
        ..writeln('counts: ${value.jobCountBySource}')
        ..writeln('failed: ${value.failedSources}');

      for (final job in value.jobs) {
        out.writeln(
          [
            if (job.relevance == JobRelevanceEnum.keywordInTitle) '*' else ' ',
            job.publishedAt?.toIso8601String().substring(0, 10) ?? '----',
            job.source.name,
            job.title,
            job.company,
            job.location,
            if (job.isRemote == true) 'remote' else '',
            job.url,
          ].join(' | '),
        );
      }

      final path = Platform.environment['LIVE_OUTPUT'];

      if (path != null) {
        File(path).writeAsStringSync(out.toString());
      } else {
        stdout.write(out);
      }

      expect(value.failedSources.length, lessThan(4));
      expect(value.jobs, isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
