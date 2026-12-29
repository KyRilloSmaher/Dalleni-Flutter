import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';

/// Frequently asked questions about using the app.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.translate('settingsHelp'))),
    body: ListView(
      children: [
        for (var i = 1; i <= 4; i++)
          ExpansionTile(
            title: Text(context.l10n.translate('faqQ$i')),
            childrenPadding: const EdgeInsets.all(16),
            children: [Text(context.l10n.translate('faqA$i'))],
          ),
      ],
    ),
  );
}

/// Plain summary of the data the app handles. Not a legal policy.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.translate('settingsPrivacy'))),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [Text(context.l10n.translate('privacySummary'))],
    ),
  );
}
