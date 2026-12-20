import 'profile_answer.dart';
import 'profile_field_enum.dart';

/// The data application forms ask for, as saved for [ProfileFieldEnum].
///
/// QUIRK: the browser extension (components/application_filler_extension)
/// reads this same document: keep its field names and shape in step.
class CandidateProfile {
  const CandidateProfile({this.values = const {}, this.answers = const []});

  final Map<ProfileFieldEnum, String> values;
  final List<ProfileAnswer> answers;

  factory CandidateProfile.fromFields(Map<String, Object?> fields) {
    final storedValues = fields['values'];
    final storedAnswers = fields['answers'];
    final valueFields = storedValues is Map<String, Object?>
        ? storedValues
        : const <String, Object?>{};
    final answerFields = storedAnswers is List
        ? storedAnswers.whereType<Map<String, Object?>>()
        : const <Map<String, Object?>>[];
    final filledFields = ProfileFieldEnum.values.where(
      (field) => valueFields[field.name] is String,
    );

    return CandidateProfile(
      values: {
        for (final field in filledFields)
          field: valueFields[field.name]! as String,
      },
      answers: [
        for (final answerField in answerFields)
          ProfileAnswer(
            question: '${answerField['question'] ?? ''}',
            answer: '${answerField['answer'] ?? ''}',
          ),
      ],
    );
  }

  Map<String, Object?> toFields() {
    final filledValues = values.entries.where(
      (fieldValue) => fieldValue.value.trim().isNotEmpty,
    );
    final completeAnswers = answers.where((answer) => answer.isComplete);

    return {
      'values': <String, Object?>{
        for (final fieldValue in filledValues)
          fieldValue.key.name: fieldValue.value.trim(),
      },
      'answers': [
        for (final answer in completeAnswers)
          <String, Object?>{
            'question': answer.question.trim(),
            'answer': answer.answer.trim(),
          },
      ],
    };
  }
}
