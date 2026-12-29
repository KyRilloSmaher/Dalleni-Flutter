import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/dalleni_theme.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../official_entities/presentation/widgets/required_documents_list.dart';
import '../widgets_reviews.dart';
import '../../data/services_api.dart';

class ServiceDetailsScreen extends ConsumerWidget {
  const ServiceDetailsScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    final userId = ref.read(localStorageServiceProvider).getUserId();

    void reload() {
      ref
        ..invalidate(serviceProvider(serviceId))
        ..invalidate(serviceRatingsProvider(serviceId))
        ..invalidate(myRatingProvider(serviceId));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('serviceDetails'))),
      body: AsyncView(
        value: ref.watch(serviceProvider(serviceId)),
        onRetry: reload,
        builder: (service) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(service.name ?? '', style: text.headlineSmall),
            if (service.officialEntityName != null)
              Text(service.officialEntityName!, style: text.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.star_rounded, size: 18),
                  label: Text(service.averageRating.toStringAsFixed(1)),
                ),
                if (service.fees != null)
                  Chip(
                    label: Text(
                      '${l10n.translate('fees')}: ${service.fees!.toStringAsFixed(2)}',
                    ),
                  ),
                Chip(
                  label: Text(
                    l10n.translate(
                      service.isAvailable ? 'available' : 'unavailable',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(service.description ?? '', style: text.bodyLarge),
            if ((service.requiredDocuments ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: context.blueCard(),
                child: RequiredDocumentsList(
                  documents: service.requiredDocuments,
                  checkable: true,
                ),
              ),
            ],
            const SizedBox(height: 28),
            ReviewsSection(
              serviceId: serviceId,
              currentUserId: userId,
              onChanged: reload,
            ),
          ],
        ),
      ),
    );
  }
}
