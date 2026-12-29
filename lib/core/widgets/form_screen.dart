import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../localization/app_localizations.dart';
import 'async_view.dart';

/// One input of a [FormScreen].
class FieldSpec {
  const FieldSpec(
    this.name, {
    this.label,
    this.initial,
    this.required = true,
    this.lines = 1,
    this.obscure = false,
    this.keyboard,
    this.options,
    this.isSwitch = false,
    this.isImage = false,
  });

  /// Key in the submitted map.
  final String name;

  /// Translation key; defaults to [name].
  final String? label;
  final Object? initial;
  final bool required;
  final int lines;
  final bool obscure;
  final TextInputType? keyboard;

  /// Value → display text, shown as a drop-down.
  final Map<Object, String>? options;
  final bool isSwitch;

  /// Submits an [XFile] when picked.
  final bool isImage;
}

/// A small create/edit form. Pops with `true` once [onSubmit] succeeds.
class FormScreen extends StatefulWidget {
  const FormScreen({
    super.key,
    required this.titleKey,
    required this.fields,
    required this.onSubmit,
  });

  final String titleKey;
  final List<FieldSpec> fields;
  final Future<Object?> Function(Map<String, Object?> values) onSubmit;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _form = GlobalKey<FormState>();
  late final Map<String, Object?> _values = {
    for (final f in widget.fields)
      f.name: f.isSwitch ? (f.initial ?? true) : f.initial,
  };
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => widget.onSubmit(_values),
      successKey: 'done',
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => _busy = false);
    }
  }

  Widget _field(FieldSpec f) {
    final l10n = context.l10n;
    final label = l10n.translate(f.label ?? f.name);
    String? check(Object? v) => f.required && (v == null || '$v'.trim().isEmpty)
        ? l10n.translate('requiredField')
        : null;

    if (f.isSwitch) {
      return SwitchListTile(
        title: Text(label),
        value: _values[f.name]! as bool,
        onChanged: (v) => setState(() => _values[f.name] = v),
      );
    }
    if (f.isImage) {
      return OutlinedButton.icon(
        icon: const Icon(Icons.image_outlined),
        label: Text(
          _values[f.name] == null ? label : (_values[f.name]! as XFile).name,
        ),
        onPressed: () async {
          final file = await ImagePicker().pickImage(
            source: ImageSource.gallery,
          );
          if (file != null && mounted) setState(() => _values[f.name] = file);
        },
      );
    }
    final options = f.options;
    if (options != null) {
      return DropdownButtonFormField<Object>(
        initialValue: options.containsKey(f.initial) ? f.initial : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final e in options.entries)
            DropdownMenuItem(value: e.key, child: Text(e.value)),
        ],
        onChanged: (v) => _values[f.name] = v,
        validator: check,
      );
    }
    return TextFormField(
      initialValue: f.initial?.toString(),
      obscureText: f.obscure,
      minLines: f.lines,
      maxLines: f.lines,
      keyboardType: f.keyboard,
      decoration: InputDecoration(labelText: label),
      validator: check,
      onSaved: (v) => _values[f.name] = v?.trim(),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.translate(widget.titleKey))),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final f in widget.fields)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _field(f),
              ),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: Text(context.l10n.translate('save')),
            ),
          ],
        ),
      ),
    ),
  );
}
