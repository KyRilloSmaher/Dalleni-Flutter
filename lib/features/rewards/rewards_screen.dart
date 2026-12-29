import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/dalleni_theme.dart';
import '../../core/widgets/animations.dart';
import '../../core/widgets/async_view.dart';

/// The server owns every rule; the app only displays `/rewards/me`.
final rewardsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) async =>
      await ref.read(apiClientProvider).get('/rewards/me')
          as Map<String, dynamic>,
);

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.dalleniColors;
    final text = Theme.of(context).textTheme;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    String title(Map<String, dynamic> item) =>
        '${item[arabic ? 'titleAr' : 'titleEn']}';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('rewards'))),
      body: AsyncView(
        value: ref.watch(rewardsProvider),
        onRetry: () => ref.invalidate(rewardsProvider),
        builder: (data) {
          final level = data['level'] as Map<String, dynamic>;
          final rewards = (data['rewards'] as List<dynamic>)
              .cast<Map<String, dynamic>>();
          final reputation = level['reputation'] as int;
          final nextAt = level['nextAt'] as int?;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(rewardsProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: context.blueCard(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${l10n.translate('level')} ${level['number']} · '
                        '${title(level)}',
                        style: text.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: nextAt == null
                            ? 1
                            : (reputation / nextAt).clamp(0.0, 1.0),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        nextAt == null
                            ? l10n.translate('maxLevel')
                            : '${nextAt - reputation} '
                                  '${l10n.translate('toNextLevel')}',
                      ),
                      Text(
                        '${data['earnedCount']}/${rewards.length} '
                        '${l10n.translate('badgesEarned')}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (final (index, reward) in rewards.indexed)
                  FadeSlideIn(
                    index: index,
                    child: Card(
                      child: ListTile(
                        leading: Icon(
                          reward['earnedAt'] != null
                              ? Icons.workspace_premium_rounded
                              : Icons.lock_outline_rounded,
                          color: reward['earnedAt'] != null
                              ? colors.primary
                              : null,
                        ),
                        title: Text(title(reward)),
                        subtitle: LinearProgressIndicator(
                          value:
                              (reward['current'] as int) /
                              (reward['goal'] as int),
                        ),
                        trailing: Text(
                          '${reward['current']}/${reward['goal']}',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
