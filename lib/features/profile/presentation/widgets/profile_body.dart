import 'package:dalleni/features/services/presentation/screens/my_ratings_screen.dart';
import 'package:dalleni/features/manage/manage_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/dalleni_theme.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../support/activity_screens.dart';
import '../../domain/entities/user_profile.dart';
import '../providers/profile_controller.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/question_user_screen.dart';
import '../screens/saved_questions_screen.dart';
import '../screens/settings_screen.dart';

class ProfileBody extends ConsumerWidget {
  const ProfileBody({
    super.key,
    required this.profile,
    required this.isLoading,
    required this.errorMessage,
  });

  final UserProfile? profile;
  final bool isLoading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = profile;
    Future<void> refresh() =>
        ref.read(profileControllerProvider.notifier).refreshProfile();

    if (user == null) {
      if (isLoading) return const AppLoadingState();
      return AppErrorState(message: errorMessage ?? '', onRetry: refresh);
    }

    final colors = context.dalleniColors;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final image = user.profileImageUrl ?? '';

    Widget stat(String key, int value) => Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(l10n.translate(key), style: text.bodySmall),
        ],
      ),
    );

    Widget link(IconData icon, String key, Widget screen) => ListTile(
      leading: CircleAvatar(
        backgroundColor: colors.primary.withValues(alpha: 0.12),
        child: Icon(icon, color: colors.primary),
      ),
      title: Text(l10n.translate(key)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen)),
    );

    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 130),
        children: [
          // Cover band with the avatar overlapping it.
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 130,
                margin: const EdgeInsets.only(bottom: 56),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.tertiary],
                  ),
                ),
              ),
              CircleAvatar(
                radius: 58,
                backgroundColor: colors.background,
                child: CircleAvatar(
                  radius: 53,
                  backgroundColor: colors.surfaceContainerHighest,
                  foregroundImage: image.isEmpty ? null : NetworkImage(image),
                  child: Icon(Icons.person, size: 52, color: colors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            user.fullName,
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            '@${user.userName}\n${user.email}',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  stat('reputation', user.reputation),
                  stat('questions', user.questionsCount),
                  stat('answers', user.answersCount),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            ),
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.translate('editProfile')),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                link(
                  Icons.edit_note_rounded,
                  'myQuestions',
                  const QuestionsUserScreen(),
                ),
                link(
                  Icons.bookmark_border_rounded,
                  'savedQuestions',
                  const SavedQuestionsScreen(),
                ),
                link(
                  Icons.insights_rounded,
                  'statistics',
                  const StatisticsScreen(),
                ),
                link(
                  Icons.workspace_premium_outlined,
                  'rewards',
                  const RewardsScreen(),
                ),
                link(
                  Icons.reviews_outlined,
                  'myReviews',
                  const MyRatingsScreen(),
                ),
                link(
                  Icons.business_center_outlined,
                  'manage',
                  const ManageScreen(),
                ),
                link(
                  Icons.settings_outlined,
                  'settingsTitle',
                  const SettingsScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
