import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app/app_entry_controller.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/async_view.dart';

/// Change password and delete account.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  /// Signs out and returns to the root so the auth flow is visible.
  Future<void> _leave() async {
    final navigator = Navigator.of(context);
    final entry = ref.read(appEntryControllerProvider.notifier);
    navigator.popUntil((route) => route.isFirst);
    await entry.logout();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await runAction(context, () async {
      final api = ref.read(apiClientProvider);
      final me = await api.get('/users/me') as Map<String, dynamic>;
      await api.post(
        '/auth/change-password',
        body: {
          'currentPassword': _current.text,
          'newPassword': _next.text,
          'email': me['email'],
        },
      );
      return null;
    }, successKey: 'passwordChanged');
    if (!mounted) return;
    if (ok) {
      await _leave();
    } else {
      setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    if (!await confirmDialog(context, 'confirmDeleteAccount')) return;
    if (!mounted) return;
    final userId = ref.read(localStorageServiceProvider).getUserId();
    final ok = await runAction(
      context,
      () => ref.read(apiClientProvider).delete('/users/$userId/delete'),
    );
    if (ok && mounted) await _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    Widget field(
      TextEditingController controller,
      String key,
      String? Function(String) validate,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: true,
        decoration: InputDecoration(labelText: l10n.translate(key)),
        validator: (v) => validate(v ?? ''),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('changePassword'))),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            field(
              _current,
              'currentPassword',
              (v) => v.isEmpty ? l10n.translate('requiredField') : null,
            ),
            field(
              _next,
              'newPassword',
              (v) => v.length < 8 ? l10n.translate('passwordTooShort') : null,
            ),
            field(
              _repeat,
              'confirmPassword',
              (v) => v != _next.text
                  ? l10n.translate('passwordsDoNotMatch')
                  : null,
            ),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: Text(l10n.translate('changePassword')),
            ),
            const SizedBox(height: 48),
            OutlinedButton.icon(
              onPressed: _deleteAccount,
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              icon: const Icon(Icons.delete_forever_outlined),
              label: Text(l10n.translate('deleteAccount')),
            ),
          ],
        ),
      ),
    );
  }
}
