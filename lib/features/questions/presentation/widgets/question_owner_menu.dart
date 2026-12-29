import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/async_view.dart';
import '../../domain/entities/question_entity.dart';
import '../providers/home_feed_controller.dart';

/// Edit, close/reopen and delete, shown to the question's author.
class QuestionOwnerMenu extends ConsumerStatefulWidget {
  const QuestionOwnerMenu({super.key, required this.question});

  final Question question;

  @override
  ConsumerState<QuestionOwnerMenu> createState() => _QuestionOwnerMenuState();
}

class _QuestionOwnerMenuState extends ConsumerState<QuestionOwnerMenu> {
  late bool _closed = widget.question.isClosed;

  String get _path => '/questions/${widget.question.id}';

  Future<void> _onSelected(String action) async {
    final api = ref.read(apiClientProvider);
    switch (action) {
      case 'toggle':
        final ok = await runAction(
          context,
          () => api.post('$_path/${_closed ? 'reopen' : 'close'}'),
          successKey: _closed ? 'questionReopened' : 'questionClosed',
        );
        if (ok && mounted) setState(() => _closed = !_closed);
      case 'edit':
        final saved = await showDialog<bool>(
          context: context,
          builder: (_) => _EditQuestionDialog(question: widget.question),
        );
        if (saved == true && mounted) _leave();
      case 'delete':
        if (!await confirmDialog(context, 'confirmDelete')) return;
        if (!mounted) return;
        final ok = await runAction(context, () => api.delete(_path));
        if (ok && mounted) _leave();
    }
  }

  /// Back to the list, which reloads so it shows the change.
  void _leave() {
    ref.invalidate(homeFeedControllerProvider);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<String>(
      onSelected: _onSelected,
      itemBuilder: (_) => [
        PopupMenuItem(value: 'edit', child: Text(l10n.translate('edit'))),
        PopupMenuItem(
          value: 'toggle',
          child: Text(
            l10n.translate(_closed ? 'reopenQuestion' : 'closeQuestion'),
          ),
        ),
        PopupMenuItem(value: 'delete', child: Text(l10n.translate('delete'))),
      ],
    );
  }
}

class _EditQuestionDialog extends ConsumerStatefulWidget {
  const _EditQuestionDialog({required this.question});

  final Question question;

  @override
  ConsumerState<_EditQuestionDialog> createState() =>
      _EditQuestionDialogState();
}

class _EditQuestionDialogState extends ConsumerState<_EditQuestionDialog> {
  late final _title = TextEditingController(text: widget.question.title);
  late final _content = TextEditingController(text: widget.question.content);

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.translate('edit')),
      content: Column(
        children: [
          TextField(controller: _title),
          const SizedBox(height: 12),
          TextField(controller: _content, minLines: 4, maxLines: 8),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.translate('cancel')),
        ),
        TextButton(
          onPressed: () async {
            final ok = await runAction(
              context,
              () => ref
                  .read(apiClientProvider)
                  .put(
                    '/questions/${widget.question.id}',
                    body: {
                      'title': _title.text.trim(),
                      'content': _content.text.trim(),
                      'categoryId': widget.question.categoryId,
                    },
                  ),
            );
            if (ok && context.mounted) Navigator.pop(context, true);
          },
          child: Text(l10n.translate('save')),
        ),
      ],
    );
  }
}
