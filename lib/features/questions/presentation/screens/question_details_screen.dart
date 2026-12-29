import 'package:dalleni/core/localization/app_localizations.dart';
import 'package:dalleni/core/providers/core_providers.dart';
import 'package:dalleni/features/questions/presentation/widgets/question_owner_menu.dart';
import 'package:dalleni/features/questions/presentation/widgets/related_questions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dalleni_theme.dart';
import '../../../../core/widgets/common_glass_app_bar.dart';
import '../../domain/entities/question_entity.dart';
import '../providers/question_details_controller.dart';
import '../widgets/question_details_answers_header_widget.dart';
import '../widgets/question_details_answers_list_widget.dart';
import '../widgets/question_details_card_widget.dart';
import '../widgets/question_details_comment_input_widget.dart';
import '../widgets/question_details_empty_answers_widget.dart';
import '../widgets/question_details_error_widget.dart';
import '../widgets/question_details_loading_widget.dart';

class QuestionDetailsScreen extends ConsumerStatefulWidget {
  const QuestionDetailsScreen({super.key, required this.question});

  final Question question;

  @override
  ConsumerState<QuestionDetailsScreen> createState() =>
      _QuestionDetailsScreenState();
}

class _QuestionDetailsScreenState extends ConsumerState<QuestionDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref
          .read(questionDetailsControllerProvider(widget.question.id).notifier)
          .initQuestion(widget.question);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.dalleniColors;

    final state = ref.watch(
      questionDetailsControllerProvider(widget.question.id),
    );

    final controller = ref.read(
      questionDetailsControllerProvider(widget.question.id).notifier,
    );

    final activeQuestion = state.activeQuestion ?? widget.question;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLowest,
      resizeToAvoidBottomInset: true,
      appBar: CommonGlassAppBar(
        title: context.l10n.translate('questions'),
        trailingActions: [
          if (activeQuestion.userId ==
              ref.read(localStorageServiceProvider).getUserId())
            QuestionOwnerMenu(question: activeQuestion),
        ],
      ),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              QuestionDetailsCardWidget(
                question: activeQuestion,
                onUpvote: () => controller.voteQuestionPost(0),
                onDownvote: () => controller.voteQuestionPost(1),
              ),

              QuestionDetailsAnswersHeaderWidget(
                answersCount: state.answers.length,
              ),

              if (state.isLoading)
                const QuestionDetailsLoadingWidget()
              else if (state.errorMessage != null && state.answers.isEmpty)
                QuestionDetailsErrorWidget(
                  errorMessage: state.errorMessage!,
                  onRetry: controller.refresh,
                )
              else if (state.answers.isEmpty)
                const QuestionDetailsEmptyAnswersWidget()
              else
                QuestionDetailsAnswersListWidget(
                  answers: state.answers,
                  questionId: widget.question.id,
                  questionUserId: widget.question.userId,
                ),
              RelatedQuestions(questionId: widget.question.id),
              const SliverToBoxAdapter(child: SizedBox(height: 110)),
            ],
          ),
          //prevent keyboard from covering comment input
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: QuestionDetailsCommentInputWidget(
              controller: _commentController,
              focusNode: _commentFocusNode,
              onSend: controller.createComment,
            ),
          ),
        ],
      ),
    );
  }
}
