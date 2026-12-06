import 'dart:async';

import 'package:app_template/src/domain/dto/entities/tracked_job_entity.dart';
import 'package:app_template/src/domain/dto/enums/custom_job_status_enum.dart';
import 'package:app_template/src/domain/dto/params/add_custom_job_params_entity.dart';
import 'package:app_template/src/domain/repositories/job_tracking_repository.dart';
import 'package:app_template/src/ui/add_job/add_job_controller.dart';
import 'package:app_template/src/ui/add_job/add_job_page.dart';
import 'package:app_template/src/ui/add_job/add_job_store.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../material_app_testing.dart';

class FakeTrackingRepository extends Fake implements JobTrackingRepository {
  final added = <AddCustomJobParamsEntity>[];

  @override
  Future<Result<TrackedJobEntity>> addCustomJob(
    AddCustomJobParamsEntity params,
  ) async {
    added.add(params);

    return Completer<Result<TrackedJobEntity>>().future;
  }
}

void main() {
  testWidgets(
    'given the add job form '
    'when saved empty and then filled as a saved job '
    'then asks for the required fields, sends the typed values '
    'while disabling save',
    (tester) async {
      final repository = FakeTrackingRepository();
      final controller = AddJobController(
        repository,
        store: AddJobStore(today: DateTime(2026, 12, 6)),
      );

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) => AddJobPage(controller: controller),
        ),
      );

      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('Required'), findsNWidgets(2));
      expect(repository.added, isEmpty);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Flutter Developer');
      await tester.enterText(fields.at(1), 'Acme');
      await tester.enterText(fields.at(2), 'linkedin.com/jobs/view/1');
      await tester.tap(find.text('Saved'));
      await tester.pump();

      expect(find.textContaining('Saved on'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pump();

      final saveButton = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Save'),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
      expect(saveButton.onPressed, isNull);

      final params = repository.added.single;
      expect(params.title, 'Flutter Developer');
      expect(params.url, 'linkedin.com/jobs/view/1');
      expect(params.status, CustomJobStatusEnum.saved);
      expect(params.date, DateTime(2026, 12, 6));
    },
  );
}
