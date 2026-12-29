import 'package:dalleni/features/manage/manage_screen.dart';
import 'package:dalleni/core/widgets/animations.dart';
import 'package:flutter/material.dart';

import '../../features/official_entities/presentation/screens/official_entities_screen.dart';
import '../../features/profile/presentation/screens/question_user_screen.dart';
import '../../features/profile/presentation/screens/saved_questions_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/support/activity_screens.dart';
import '../localization/app_localizations.dart';
import '../theme/dalleni_theme.dart';

class AnimatedFunkyDrawer extends StatelessWidget {
  const AnimatedFunkyDrawer({super.key});

  static const _items = <(String, IconData, Widget)>[
    ('entities', Icons.account_balance_rounded, OfficialEntitiesScreen()),
    ('myQuestions', Icons.edit_note_rounded, QuestionsUserScreen()),
    ('savedQuestions', Icons.bookmark_border_rounded, SavedQuestionsScreen()),
    ('statistics', Icons.insights_rounded, StatisticsScreen()),
    ('rewards', Icons.workspace_premium_rounded, RewardsScreen()),
    ('manage', Icons.business_center_outlined, ManageScreen()),
    ('settingsTitle', Icons.settings_outlined, SettingsScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.dalleniColors;
    return Drawer(
      backgroundColor: colors.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset('assets/icons/app_icon.png', width: 84),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.translate('drawerWelcome'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Divider(height: 32),
            for (final (index, (key, icon, screen)) in _items.indexed)
              FadeSlideIn(
                index: index + 1,
                offset: const Offset(60, 0),
                curve: Curves.easeOutBack,
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  leading: Icon(icon, color: colors.primary),
                  title: Text(context.l10n.translate(key)),
                  onTap: () {
                    final navigator = Navigator.of(context);
                    navigator.pop(); // close the drawer
                    navigator.push(MaterialPageRoute(builder: (_) => screen));
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
