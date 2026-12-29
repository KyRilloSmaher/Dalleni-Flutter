import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../theme/dalleni_theme.dart';

/// Lets non-widget code (the network layer) show dialogs.
final appNavigatorKey = GlobalKey<NavigatorState>();

bool _errorOpen = false;

/// Animated dialog telling the person why an action failed.
/// Calls made while it is open are ignored.
Future<void> showAppError(String message) async {
  final context = appNavigatorKey.currentContext;
  if (context == null || _errorOpen) return;
  _errorOpen = true;
  try {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.translate('ok'),
      barrierColor: const Color(0x99031633),
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (context, _, _) => _ErrorDialog(message: message),
      transitionBuilder: (context, animation, _, child) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.7, end: 1).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          ),
          child: child,
        ),
      ),
    );
  } finally {
    _errorOpen = false;
  }
}

class _ErrorDialog extends StatelessWidget {
  const _ErrorDialog({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.dalleniColors;
    return AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      icon: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (context, value, child) =>
            Transform.scale(scale: value, child: child),
        child: CircleAvatar(
          radius: 34,
          backgroundColor: colors.primary.withValues(alpha: 0.15),
          child: Icon(
            Icons.info_outline_rounded,
            size: 40,
            color: colors.primary,
          ),
        ),
      ),
      title: Text(context.l10n.translate('oops'), textAlign: TextAlign.center),
      content: Text(message, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.translate('ok')),
        ),
      ],
    );
  }
}
