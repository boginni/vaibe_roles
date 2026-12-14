class ProfileAnswer {
  const ProfileAnswer({required this.question, required this.answer});

  final String question;
  final String answer;

  bool get isComplete => question.trim().isNotEmpty && answer.trim().isNotEmpty;
}
