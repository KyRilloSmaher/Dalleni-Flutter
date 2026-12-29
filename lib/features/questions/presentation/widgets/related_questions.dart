import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/question_model.dart';
import '../../domain/entities/question_entity.dart';
import '../screens/question_details_screen.dart';

final relatedQuestionsProvider = FutureProvider.autoDispose
    .family<List<Question>, String>(
      (ref, id) => ref
          .read(apiClientProvider)
          .list(
            '/questions/$id/related',
            QuestionModel.fromJson,
            query: {'count': 5},
          ),
    );

/// Sliver listing questions related to [questionId]; hidden when there are none.
class RelatedQuestions extends ConsumerWidget {
  const RelatedQuestions({super.key, required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items =
        ref.watch(relatedQuestionsProvider(questionId)).valueOrNull ?? const [];
    if (items.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverList.list(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            context.l10n.translate('relatedQuestions'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final question in items) QuestionLink(question: question),
      ],
    );
  }
}

class QuestionLink extends StatelessWidget {
  const QuestionLink({
    super.key,
    required this.question,
    this.showAccepted = false,
  });

  final bool showAccepted;

  final Question question;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.help_outline_rounded),
    title: Text(question.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: showAccepted && question.acceptedAnswerId != null
        ? _AcceptedPreview(questionId: question.id)
        : null,
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuestionDetailsScreen(question: question),
      ),
    ),
  );
}

/// Bottom sheet with existing questions that resemble [text].
Future<void> showSimilarQuestions(
  BuildContext context,
  WidgetRef ref,
  String text,
) {
  final results = ref
      .read(apiClientProvider)
      .list(
        '/questions/similars',
        QuestionModel.fromJson,
        query: {'Question': text},
      );
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) => FutureBuilder(
      future: results,
      builder: (context, snapshot) {
        final items = snapshot.data;
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (items == null || items.isEmpty) {
          return SizedBox(
            height: 160,
            child: Center(
              child: Text(context.l10n.translate('noSimilarQuestions')),
            ),
          );
        }
        return ListView(
          shrinkWrap: true,
          children: [
            for (final question in items)
              QuestionLink(question: question, showAccepted: true),
          ],
        );
      },
    ),
  );
}

final _acceptedProvider = FutureProvider.autoDispose.family<String, String>((
  ref,
  id,
) async {
  final answer =
      await ref
              .read(apiClientProvider)
              .get('/answers/question/$id/accepted-answer')
          as Map<String, dynamic>?;
  return '${answer?['content'] ?? ''}';
});

class _AcceptedPreview extends ConsumerWidget {
  const _AcceptedPreview({required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(_acceptedProvider(questionId)).valueOrNull ?? '';
    return Text(
      text.isEmpty ? '' : '✓ $text',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}
