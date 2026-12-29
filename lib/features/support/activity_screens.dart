import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/widgets/state_widgets.dart';
export '../rewards/rewards_screen.dart' show RewardsScreen;
import '../profile/domain/entities/user_profile.dart';
import '../profile/presentation/providers/profile_controller.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _ProfilePage(
    titleKey: 'statistics',
    builder: (profile) => [
      for (final (icon, key, value) in [
        (Icons.star_outline_rounded, 'reputation', profile.reputation),
        (Icons.help_outline_rounded, 'questions', profile.questionsCount),
        (Icons.forum_outlined, 'answers', profile.answersCount),
      ])
        Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(context.l10n.translate(key)),
            trailing: Text(
              '$value',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
    ],
  );
}

class _ProfilePage extends ConsumerWidget {
  const _ProfilePage({required this.titleKey, required this.builder});

  final String titleKey;
  final List<Widget> Function(UserProfile profile) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider).profile;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.translate(titleKey))),
      body: profile == null
          ? const AppLoadingState()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: builder(profile),
            ),
    );
  }
}
