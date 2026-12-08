import 'package:app_template/src/domain/dto/entities/tracked_job_entity.dart';
import 'package:app_template/src/ui/app/components/job_list_tile_widget.dart';
import 'package:app_template/src/ui/app/components/job_logo_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_radar_core/job_radar_core.dart';

import '../../../../material_app_testing.dart';

void main() {
  final now = DateTime(2026, 12, 5);
  final job = JobEntity(
    id: 'remotar:1',
    source: JobSourceEnum.remotar,
    title: 'Desenvolvedor Mobile Flutter Pleno',
    company: 'Digisystem',
    location: 'Brasil',
    url: 'https://example.com/jobs/1',
    publishedAt: now.subtract(const Duration(days: 2)),
    description: '',
    isRemote: true,
    logoUrl: 'https://example.com/logo.png',
    relevance: JobRelevanceEnum.keywordInTitle,
  );

  testWidgets(
    'given an applied and saved job '
    'when the tile is shown '
    'then shows logo, applied label and calls each action',
    (tester) async {
      final taps = <String>[];

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) => JobListTileWidget(
            job: job,
            tracked: TrackedJobEntity(
              job: job,
              seenAt: now,
              savedAt: now,
              appliedAt: now.subtract(const Duration(days: 1)),
            ),
            now: now,
            onTap: () => taps.add('open'),
            onToggleSaved: () => taps.add('save'),
            onToggleApplied: () => taps.add('applied'),
          ),
        ),
      );

      expect(find.byType(JobLogoWidget), findsOneWidget);
      expect(find.text('Desenvolvedor Mobile Flutter Pleno'), findsOneWidget);
      expect(find.text('Applied 1 day ago'), findsOneWidget);
      expect(find.byIcon(Icons.bookmark), findsOneWidget);

      await tester.tap(find.byIcon(Icons.bookmark));
      await tester.tap(find.byIcon(Icons.task_alt).last);
      await tester.tap(find.text('Desenvolvedor Mobile Flutter Pleno'));

      expect(taps, ['save', 'applied', 'open']);
    },
  );

  testWidgets(
    'given a job marked as not a fit '
    'when the tile is shown with a dismiss action '
    'then shows the label and calls the action',
    (tester) async {
      final taps = <String>[];

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) => JobListTileWidget(
            job: job,
            tracked: TrackedJobEntity(job: job, dismissedAt: now),
            now: now,
            onTap: () {},
            onToggleSaved: () {},
            onToggleApplied: () {},
            onToggleDismissed: () => taps.add('dismiss'),
          ),
        ),
      );

      expect(find.text('Not a fit'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.thumb_down));

      expect(taps, ['dismiss']);
    },
  );
}
