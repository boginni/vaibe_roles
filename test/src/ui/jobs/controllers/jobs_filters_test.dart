import 'package:app_template/src/domain/dto/entities/tracked_job_entity.dart';
import 'package:app_template/src/ui/jobs/controllers/jobs_filters_params.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_radar_core/job_radar_core.dart';

void main() {
  const titleMatch = JobEntity(
    id: '1',
    source: JobSourceEnum.remotar,
    title: 'Flutter Pleno',
    company: 'Digisystem',
    location: 'Brasil',
    url: 'https://example.com/1',
    publishedAt: null,
    description: '',
    isRemote: true,
    relevance: JobRelevanceEnum.keywordInTitle,
  );
  const mention = JobEntity(
    id: '2',
    source: JobSourceEnum.himalayas,
    title: 'Mobile Engineer',
    company: 'Other',
    location: 'Portugal',
    url: 'https://example.com/2',
    publishedAt: null,
    description: 'flutter',
    isRemote: false,
    relevance: JobRelevanceEnum.keywordInDescription,
  );

  test(
    'given each filter '
    'when matches is called '
    'then keeps only the expected jobs',
    () {
      bool both(JobsFiltersParams f) =>
          f.matches(titleMatch, null) && f.matches(mention, null);

      expect(both(const JobsFiltersParams()), isTrue);
      expect(
        const JobsFiltersParams(
          keywordInTitleOnly: true,
        ).matches(mention, null),
        isFalse,
      );
      expect(
        const JobsFiltersParams(remoteOnly: true).matches(mention, null),
        isFalse,
      );
      expect(
        const JobsFiltersParams(
          sources: {JobSourceEnum.remotar},
        ).matches(mention, null),
        isFalse,
      );
      expect(
        const JobsFiltersParams(text: 'portugal').matches(mention, null),
        isTrue,
      );
      expect(
        const JobsFiltersParams(text: 'portugal').matches(titleMatch, null),
        isFalse,
      );
    },
  );

  test(
    'given hide seen '
    'when matches is called '
    'then hides seen and applied jobs but keeps saved-only ones',
    () {
      const filters = JobsFiltersParams(hideSeen: true);
      final now = DateTime(2026, 12, 5);

      expect(filters.matches(titleMatch, null), isTrue);
      expect(
        filters.matches(
          titleMatch,
          TrackedJobEntity(job: titleMatch, seenAt: now),
        ),
        isFalse,
      );
      expect(
        filters.matches(
          titleMatch,
          TrackedJobEntity(job: titleMatch, appliedAt: now),
        ),
        isFalse,
      );
      expect(
        filters.matches(
          titleMatch,
          TrackedJobEntity(job: titleMatch, savedAt: now),
        ),
        isTrue,
      );
    },
  );

  test(
    'given a job marked as not a fit '
    'when matches is called '
    'then hides it unless hidden jobs are shown',
    () {
      final dismissed = TrackedJobEntity(
        job: titleMatch,
        dismissedAt: DateTime(2026, 12, 6),
      );

      expect(const JobsFiltersParams().matches(titleMatch, dismissed), isFalse);
      expect(
        const JobsFiltersParams(
          showDismissed: true,
        ).matches(titleMatch, dismissed),
        isTrue,
      );
      expect(const JobsFiltersParams(showDismissed: true).isEmpty, isFalse);
    },
  );
}
