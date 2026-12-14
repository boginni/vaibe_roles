import 'profile_answer.dart';
import 'profile_field_enum.dart';

// The browser extension (components/application_filler_extension) reads this
// same document: keep its field names and shape in step.
class CandidateProfile {
  const CandidateProfile({this.values = const {}, this.answers = const []});

  final Map<ProfileFieldEnum, String> values;
  final List<ProfileAnswer> answers;

  factory CandidateProfile.fromFields(Map<String, Object?> fields) {
    final values = fields['values'];
    final answers = fields['answers'];

    return CandidateProfile(
      values: {
        if (values is Map<String, Object?>)
          for (final field in ProfileFieldEnum.values)
            if (values[field.name] case final String value) field: value,
      },
      answers: [
        if (answers is List)
          for (final item in answers.whereType<Map<String, Object?>>())
            ProfileAnswer(
              question: '${item['question'] ?? ''}',
              answer: '${item['answer'] ?? ''}',
            ),
      ],
    );
  }

  Map<String, Object?> toFields() {
    return {
      'values': <String, Object?>{
        for (final entry in values.entries)
          if (entry.value.trim().isNotEmpty) entry.key.name: entry.value.trim(),
      },
      'answers': [
        for (final answer in answers)
          if (answer.isComplete)
            <String, Object?>{
              'question': answer.question.trim(),
              'answer': answer.answer.trim(),
            },
      ],
    };
  }
}
