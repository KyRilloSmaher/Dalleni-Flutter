import 'package:dalleni/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../questions/presentation/screens/question_details_screen.dart';
import '../../data/users_api.dart';

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.translate('navProfile')),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.translate('questions')),
              Tab(text: l10n.translate('answers')),
            ],
          ),
        ),
        body: Column(
          children: [
            ref
                .watch(userProvider(userId))
                .maybeWhen(
                  orElse: () => const LinearProgressIndicator(),
                  data: (user) => ListTile(
                    leading: CircleAvatar(
                      foregroundImage: (user.profileImageUrl ?? '').isEmpty
                          ? null
                          : NetworkImage(user.profileImageUrl!),
                      child: const Icon(Icons.person_outline),
                    ),
                    title: Text(user.fullName),
                    subtitle: Text(
                      '@${user.userName}\n'
                      '${l10n.translate('reputation')}: ${user.reputation}',
                    ),
                    isThreeLine: true,
                  ),
                ),
            _Achievements(userId: userId),
            Expanded(
              child: TabBarView(
                children: [
                  AsyncView(
                    value: ref.watch(userQuestionsProvider(userId)),
                    onRetry: () =>
                        ref.invalidate(userQuestionsProvider(userId)),
                    builder: (items) => items.isEmpty
                        ? Center(child: Text(l10n.translate('nothingYet')))
                        : ListView(
                            children: [
                              for (final question in items)
                                ListTile(
                                  title: Text(question.title),
                                  subtitle: Text(
                                    question.content ?? '',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => QuestionDetailsScreen(
                                        question: question,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                  AsyncView(
                    value: ref.watch(userAnswersProvider(userId)),
                    onRetry: () => ref.invalidate(userAnswersProvider(userId)),
                    builder: (items) => items.isEmpty
                        ? Center(child: Text(l10n.translate('nothingYet')))
                        : ListView(
                            children: [
                              for (final answer in items)
                                ListTile(
                                  title: Text(answer.content),
                                  leading: Text(
                                    '${answer.upVotes - answer.downVotes}',
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final _achievementsProvider = FutureProvider.autoDispose
    .family<(Map<String, dynamic>, Map<String, dynamic>), String>((
      ref,
      id,
    ) async {
      final api = ref.read(apiClientProvider);
      final results = await Future.wait([
        api.get('/users/$id/stats'),
        api.get('/rewards/user/$id'),
      ]);
      return (
        results[0] as Map<String, dynamic>,
        results[1] as Map<String, dynamic>,
      );
    });

/// Counts and earned badges for someone's public profile.
class _Achievements extends ConsumerWidget {
  const _Achievements({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_achievementsProvider(userId)).valueOrNull;
    if (data == null) return const SizedBox.shrink();
    final (stats, rewards) = data;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final key = arabic ? 'titleAr' : 'titleEn';
    final level = rewards['level'] as Map<String, dynamic>;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          Chip(label: Text('${level[key]}')),
          for (final (label, field) in const [
            ('questions', 'questionsCount'),
            ('answers', 'answersCount'),
          ])
            if (stats[field] != null)
              Chip(
                label: Text(
                  '${context.l10n.translate(label)}: ${stats[field]}',
                ),
              ),
          for (final badge in (rewards['rewards'] as List<dynamic>))
            if (badge['earnedAt'] != null)
              Chip(
                avatar: const Icon(Icons.workspace_premium_rounded, size: 18),
                label: Text('${badge[key]}'),
              ),
        ],
      ),
    );
  }
}
