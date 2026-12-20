import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../controllers/profile_answer_store.dart';

class ProfileAnswersComponent extends StatelessWidget {
  const ProfileAnswersComponent({
    super.key,
    required this.answers,
    required this.onAdd,
    required this.onRemove,
  });

  final List<ProfileAnswerStore> answers;
  final VoidCallback onAdd;
  final ValueSetter<ProfileAnswerStore> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(context.l10n.answers, style: context.textTheme.titleMedium),
        Text(context.l10n.saved_answers_hint),

        for (final answer in answers)
          Row(
            key: ObjectKey(answer),
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  spacing: 8,
                  children: [
                    TextField(
                      controller: answer.questionController,
                      decoration: InputDecoration(
                        labelText: context.l10n.question,
                      ),
                    ),
                    TextField(
                      controller: answer.answerController,
                      minLines: 1,
                      maxLines: 6,
                      decoration: InputDecoration(
                        labelText: context.l10n.answer,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: context.l10n.remove_answer,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => onRemove(answer),
              ),
            ],
          ),

        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text(context.l10n.add_answer),
        ),
      ],
    );
  }
}
