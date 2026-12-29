import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/dalleni_theme.dart';
import '../../../../core/utils_documents.dart';

/// Required documents as a list. With [checkable] the person can tick off
/// what they already have; [limit] shortens the list for cards.
class RequiredDocumentsList extends StatefulWidget {
  const RequiredDocumentsList({
    super.key,
    required this.documents,
    this.checkable = false,
    this.limit,
  });

  final String? documents;
  final bool checkable;
  final int? limit;

  @override
  State<RequiredDocumentsList> createState() => _RequiredDocumentsListState();
}

class _RequiredDocumentsListState extends State<RequiredDocumentsList> {
  final _ready = <int>{};

  @override
  Widget build(BuildContext context) {
    final items = parseDocuments(widget.documents);
    if (items.isEmpty) return const SizedBox.shrink();
    final colors = context.dalleniColors;
    final shown = items.take(widget.limit ?? items.length).toList();
    final hidden = items.length - shown.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.fact_check_outlined, size: 18, color: colors.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                context.l10n.translate('requiredDocuments'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text(
              widget.checkable
                  ? '${_ready.length}/${items.length}'
                  : '${items.length}',
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (var i = 0; i < shown.length; i++)
          InkWell(
            onTap: widget.checkable
                ? () => setState(() {
                    if (!_ready.remove(i)) _ready.add(i);
                  })
                : null,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: widget.checkable ? 10 : 4,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      _ready.contains(i)
                          ? Icons.check_circle_rounded
                          : widget.checkable
                          ? Icons.radio_button_unchecked_rounded
                          : Icons.description_outlined,
                      key: ValueKey(_ready.contains(i)),
                      size: widget.checkable ? 22 : 16,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(shown[i])),
                ],
              ),
            ),
          ),
        if (hidden > 0)
          Text(
            '+$hidden ${context.l10n.translate('more')}',
            style: TextStyle(color: colors.primary),
          ),
      ],
    );
  }
}
