import 'package:app_template/src/domain/repositories/candidate_profile_repository.dart';
import 'package:app_template/src/ui/profile/controllers/profile_controller.dart';
import 'package:app_template/src/ui/profile/controllers/profile_store.dart';
import 'package:app_template/src/ui/profile/pages/profile_page.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_radar_cloud/job_radar_cloud.dart';

import '../../../material_app_testing.dart';

class FakeProfileRepository extends Fake implements CandidateProfileRepository {
  CandidateProfile profile = const CandidateProfile(
    values: {ProfileFieldEnum.city: 'Recife'},
    answers: [ProfileAnswer(question: 'Notice period?', answer: '30 days')],
  );

  @override
  Future<Result<CandidateProfile>> getProfile() async =>
      Result.success(profile);

  @override
  Future<Result<void>> saveProfile(CandidateProfile profile) async {
    this.profile = profile;

    return const Result.success();
  }
}

void main() {
  testWidgets(
    'given a saved profile '
    'when editing a field, removing an answer and saving '
    'then saves the new values and keeps the others',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = FakeProfileRepository();

      await tester.pumpWidget(
        MaterialAppTesting(
          builder: (context) => ProfilePage(
            controller: ProfileController(repository, store: ProfileStore()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Recife'), findsOneWidget);
      expect(find.text('30 days'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Full name'),
        'Ana Souza',
      );
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('Profile saved'), findsOneWidget);
      expect(repository.profile.answers, isEmpty);
      expect(
        repository.profile.toFields()['values'],
        {'fullName': 'Ana Souza', 'city': 'Recife'},
      );
    },
  );
}
