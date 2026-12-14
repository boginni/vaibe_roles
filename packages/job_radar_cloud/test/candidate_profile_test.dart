import 'package:job_radar_cloud/job_radar_cloud.dart';
import 'package:test/test.dart';

void main() {
  test(
    'given a profile with blanks and half-filled answers '
    'when mapped to fields and back '
    'then keeps only what was filled, trimmed',
    () {
      const profile = CandidateProfile(
        values: {
          ProfileFieldEnum.fullName: ' Ana Souza ',
          ProfileFieldEnum.cpf: '  ',
        },
        answers: [
          ProfileAnswer(question: 'Notice period?', answer: '30 days'),
          ProfileAnswer(question: 'Unanswered?', answer: ''),
        ],
      );

      final result = CandidateProfile.fromFields(profile.toFields());

      expect(result.values, {ProfileFieldEnum.fullName: 'Ana Souza'});
      expect(result.answers.single.question, 'Notice period?');
    },
  );

  test(
    'given fields written by a newer version '
    'when read '
    'then ignores what it does not know',
    () {
      final result = CandidateProfile.fromFields({
        'values': <String, Object?>{'city': 'Recife', 'shoeSize': '40'},
      });

      expect(result.values, {ProfileFieldEnum.city: 'Recife'});
      expect(result.answers, isEmpty);
    },
  );
}
