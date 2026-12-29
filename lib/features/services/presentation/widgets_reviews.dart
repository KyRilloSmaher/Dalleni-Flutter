import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/dalleni_theme.dart';
import '../../../core/widgets/animations.dart';
import '../../../core/widgets/async_view.dart';
import '../data/services_api.dart';

const _gold = Color(0xFFFFB300);

class Stars extends StatelessWidget {
  const Stars(this.value, {super.key, this.size = 18});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          value >= i
              ? Icons.star_rounded
              : value >= i - 0.5
              ? Icons.star_half_rounded
              : Icons.star_outline_rounded,
          size: size,
          color: _gold,
        ),
    ],
  );
}

/// Average, distribution bars and the list of reviews for a service.
class ReviewsSection extends ConsumerWidget {
  const ReviewsSection({
    super.key,
    required this.serviceId,
    required this.currentUserId,
    required this.onChanged,
  });

  final String serviceId;
  final String? currentUserId;
  final VoidCallback onChanged;

  Future<void> _edit(BuildContext context, Rating? mine) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ReviewSheet(serviceId: serviceId, existing: mine),
    );
    if (saved == true && context.mounted) onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.dalleniColors;
    final text = Theme.of(context).textTheme;

    return ref
        .watch(serviceRatingsProvider(serviceId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => TextButton(
            onPressed: onChanged,
            child: Text(l10n.translate('retryButton')),
          ),
          data: (items) {
            final mine =
                ref.watch(myRatingProvider(serviceId)).valueOrNull ??
                items.where((r) => r.userId == currentUserId).firstOrNull;
            final average = items.isEmpty
                ? 0.0
                : items.fold(0, (sum, r) => sum + r.value) / items.length;
            // The person's own review goes first.
            final ordered = [?mine, ...items.where((r) => r.id != mine?.id)];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.translate('ratings'), style: text.titleLarge),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: context.blueCard(),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Text(
                            average.toStringAsFixed(1),
                            style: text.displaySmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: colors.primary,
                            ),
                          ),
                          Stars(average),
                          Text('${items.length} ${l10n.translate('reviews')}'),
                        ],
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          children: [
                            for (var star = 5; star >= 1; star--)
                              _bar(
                                context,
                                star,
                                items.isEmpty
                                    ? 0
                                    : items
                                              .where((r) => r.value == star)
                                              .length /
                                          items.length,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => _edit(context, mine),
                  icon: const Icon(Icons.rate_review_outlined),
                  label: Text(
                    l10n.translate(mine == null ? 'rateService' : 'editRating'),
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
                const SizedBox(height: 14),
                if (items.isEmpty)
                  Text(
                    l10n.translate('noRatings'),
                    textAlign: TextAlign.center,
                  ),
                for (var i = 0; i < ordered.length; i++)
                  FadeSlideIn(
                    key: ValueKey(ordered[i].id),
                    index: i,
                    child: _review(context, ref, ordered[i], mine),
                  ),
              ],
            );
          },
        );
  }

  Widget _bar(BuildContext context, int star, double share) => Row(
    children: [
      SizedBox(width: 12, child: Text('$star')),
      const Icon(Icons.star_rounded, size: 13, color: _gold),
      const SizedBox(width: 6),
      Expanded(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: share),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (_, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    ],
  );

  Widget _review(
    BuildContext context,
    WidgetRef ref,
    Rating rating,
    Rating? mine,
  ) {
    final l10n = context.l10n;
    final isMine = rating.id == mine?.id;
    final name = isMine
        ? l10n.translate('yourReview')
        : (rating.userName?.trim() ?? '');
    final comment = rating.comment?.trim() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: context.blueCard(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                child: name.isEmpty
                    ? const Icon(Icons.person)
                    : Text(name.characters.first.toUpperCase()),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty)
                      Text(name, style: Theme.of(context).textTheme.titleSmall),
                    Stars(rating.value.toDouble(), size: 16),
                  ],
                ),
              ),
              if (isMine) ...[
                IconButton(
                  tooltip: l10n.translate('editRating'),
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(context, mine),
                ),
                IconButton(
                  tooltip: l10n.translate('delete'),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (!await confirmDialog(context, 'confirmDelete')) return;
                    if (!context.mounted) return;
                    final ok = await runAction(
                      context,
                      () =>
                          ref.read(servicesApiProvider).deleteRating(rating.id),
                    );
                    if (ok && context.mounted) onChanged();
                  },
                ),
              ],
            ],
          ),
          if (comment.isNotEmpty) ...[const SizedBox(height: 8), Text(comment)],
        ],
      ),
    );
  }
}

class _ReviewSheet extends ConsumerStatefulWidget {
  const _ReviewSheet({required this.serviceId, this.existing});

  final String serviceId;
  final Rating? existing;

  @override
  ConsumerState<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<_ReviewSheet> {
  late int _value = widget.existing?.value ?? 0;
  late final _comment = TextEditingController(text: widget.existing?.comment);
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => ref
          .read(servicesApiProvider)
          .rate(
            serviceId: widget.serviceId,
            value: _value,
            comment: _comment.text.trim(),
            existingId: widget.existing?.id,
          ),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.translate('ratingComment'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        // Scales down rather than overflowing on very narrow phones.
        FittedBox(
          child: Row(
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  iconSize: 42,
                  onPressed: () => setState(() => _value = star),
                  icon: AnimatedScale(
                    scale: star <= _value ? 1.15 : 1,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      star <= _value
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: _gold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        TextField(
          controller: _comment,
          maxLines: 3,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: context.l10n.translate('reviewHint'),
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _busy || _value == 0 ? null : _save,
          child: Text(context.l10n.translate('save')),
        ),
      ],
    ),
  );
}
