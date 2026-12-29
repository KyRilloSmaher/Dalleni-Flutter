import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../providers/home_feed_controller.dart';
import '../providers/questions_providers.dart';

class FeedSortBar extends ConsumerWidget {
  const FeedSortBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(feedSortProvider);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          for (final sort in const ['Hot', 'New', 'Top', 'Unanswered'])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(context.l10n.translate('sort$sort')),
                selected: sort == selected,
                onSelected: (_) {
                  ref.read(feedSortProvider.notifier).state = sort;
                  ref.invalidate(homeFeedControllerProvider);
                },
              ),
            ),
        ],
      ),
    );
  }
}
