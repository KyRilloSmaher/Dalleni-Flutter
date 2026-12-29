import 'package:dalleni/core/widgets/app_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../localization/app_localizations.dart';
import '../network/api_exception.dart';
import 'state_widgets.dart';

/// Standard loading / error / data rendering for an [AsyncValue].
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () => const AppLoadingState(),
    error: (error, _) =>
        AppErrorState(message: errorText(error), onRetry: onRetry),
  );
}

/// Runs [action] and reports the outcome in a snack bar.
/// Returns whether it succeeded.
Future<bool> runAction(
  BuildContext context,
  Future<Object?> Function() action, {
  String? successKey,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final success = successKey == null
      ? null
      : context.l10n.translate(successKey);
  try {
    await action();
    if (success != null) {
      messenger.showSnackBar(SnackBar(content: Text(success)));
    }
    return true;
  } catch (error) {
    // Ignored if the network layer already opened the dialog.
    showAppError(errorText(error));
    return false;
  }
}

/// Yes / cancel dialog for destructive actions.
Future<bool> confirmDialog(BuildContext context, String messageKey) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(l10n.translate(messageKey)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.translate('cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.translate('confirm')),
        ),
      ],
    ),
  );
  return result ?? false;
}
