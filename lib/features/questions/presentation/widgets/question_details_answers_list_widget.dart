import 'package:dalleni/core/localization/app_localizations.dart';
import 'package:dalleni/core/network/api_client.dart';
import 'package:dalleni/core/widgets/async_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../domain/entities/question_entity.dart';
import '../providers/question_details_controller.dart';
import 'answer_card.dart';

class QuestionDetailsAnswersListWidget extends ConsumerWidget {
  const QuestionDetailsAnswersListWidget({
    super.key,
    required this.answers,
    required this.questionId,
    required this.questionUserId,
  });

  final List<Answer> answers;
  final String questionId;
  final String? questionUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(questionDetailsControllerProvider(questionId));
    final controller = ref.read(
      questionDetailsControllerProvider(questionId).notifier,
    );
    final currentUserId = ref.read(localStorageServiceProvider).getUserId();
    final isQuestionOwner =
        currentUserId != null && currentUserId == questionUserId;

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final answer = answers[index];
        final isAnswerOwner =
            currentUserId != null && currentUserId == answers[index].userId;

        final isMarkedSuccess =
            state.markedSuccessAnswers[answer.id] ??
            answer.markedSuccessedByCurrentUser;
        final isMarkedUnsuccess =
            state.markedUnsuccessAnswers[answer.id] ??
            answer.markedUnsuccessedByCurrentUser;

        final card = AnswerCard(
          isUpvoted: answer.upVotedByCurrentUser ?? false,
          isDownvoted: answer.downVotedByCurrentUser ?? false,
          answer: answer,
          isMarkedSuccess: isMarkedSuccess,
          isMarkedUnsuccess: isMarkedUnsuccess,
          isQuestionOwner: isQuestionOwner,
          isAnswerOwner: isAnswerOwner,
          onUpvote: () => controller.upvoteAnswer(answer.id),
          onDownvote: () => controller.downvoteAnswer(answer.id),
          onDelete: () => controller.deleteComment(answer.id),
          onToggleAccept: () => controller.toggleAcceptForAnswer(answer),
          onToggleMarkSuccess: () => controller.toggleMarkSuccess(answer.id),
          onToggleMarkUnsuccess: () =>
              controller.toggleMarkUnsuccess(answer.id),
        );
        if (!isAnswerOwner) return card;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            card,
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () async {
                  final saved = await showDialog<bool>(
                    context: context,
                    builder: (_) => _EditAnswerDialog(answer: answer),
                  );
                  if (saved == true) await controller.refresh();
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(context.l10n.translate('edit')),
              ),
            ),
          ],
        );
      }, childCount: answers.length),
    );
  }
}

class _EditAnswerDialog extends ConsumerStatefulWidget {
  const _EditAnswerDialog({required this.answer});

  final Answer answer;

  @override
  ConsumerState<_EditAnswerDialog> createState() => _EditAnswerDialogState();
}

class _EditAnswerDialogState extends ConsumerState<_EditAnswerDialog> {
  late final _content = TextEditingController(text: widget.answer.content);

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    content: TextField(controller: _content, minLines: 3, maxLines: 8),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(context.l10n.translate('cancel')),
      ),
      TextButton(
        onPressed: () async {
          final ok = await runAction(
            context,
            () => ref
                .read(apiClientProvider)
                .put(
                  '/answers/${widget.answer.id}/update',
                  body: {'content': _content.text.trim()},
                ),
          );
          if (ok && context.mounted) Navigator.pop(context, true);
        },
        child: Text(context.l10n.translate('save')),
      ),
    ],
  );
}
