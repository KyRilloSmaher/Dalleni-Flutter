import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/dalleni_theme.dart';
import '../../domain/entities/service_entity.dart';
import 'official_entity_service_status.dart';
import 'required_documents_list.dart';

class OfficialEntityServiceCard extends StatelessWidget {
  const OfficialEntityServiceCard({super.key, required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final colors = context.dalleniColors;
    final description = service.description?.trim() ?? '';
    final fees = service.fees;

    Widget pill(IconData icon, String label) => Chip(
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
      backgroundColor: colors.primary.withValues(alpha: 0.12),
      avatar: Icon(icon, size: 16, color: colors.primary),
      label: Text(label),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: context.blueCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  service.name ?? '',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OfficialEntityServiceStatus(isAvailable: service.isAvailable),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(description, maxLines: 3, overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              if (fees != null)
                pill(
                  Icons.payments_outlined,
                  fees == 0
                      ? context.l10n.translate('serviceFeesFree')
                      : '${fees.toStringAsFixed(fees % 1 == 0 ? 0 : 2)} '
                            '${context.l10n.translate('serviceFees')}',
                ),
              if (service.averageRating > 0)
                pill(
                  Icons.star_rounded,
                  service.averageRating.toStringAsFixed(1),
                ),
              if ((service.category ?? '').trim().isNotEmpty)
                pill(Icons.category_outlined, service.category!),
            ],
          ),
          const SizedBox(height: 8),
          RequiredDocumentsList(documents: service.requiredDocuments, limit: 3),
        ],
      ),
    );
  }
}
