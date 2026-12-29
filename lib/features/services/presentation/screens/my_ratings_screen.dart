import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/async_view.dart';
import '../../data/services_api.dart';
import '../widgets_reviews.dart';
import 'service_details_screen.dart';

class MyRatingsScreen extends ConsumerWidget {
  const MyRatingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.translate('myReviews'))),
    body: AsyncView(
      value: ref.watch(myRatingsProvider),
      onRetry: () => ref.invalidate(myRatingsProvider),
      builder: (items) => items.isEmpty
          ? Center(child: Text(context.l10n.translate('nothingYet')))
          : ListView(
              children: [
                for (final rating in items)
                  ListTile(
                    title: Stars(rating.value.toDouble()),
                    subtitle: Text(rating.comment ?? ''),
                    // Re-read it so a removed review is not opened.
                    onTap: () => runAction(context, () async {
                      final fresh = await ref
                          .read(servicesApiProvider)
                          .ratingById(rating.id);
                      if (context.mounted) {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ServiceDetailsScreen(
                              serviceId: fresh.serviceId,
                            ),
                          ),
                        );
                      }
                      return null;
                    }),
                  ),
              ],
            ),
    ),
  );
}
