import 'package:flutter/foundation.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/providers/core_providers.dart';
import 'core/storage/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localStorageService = await LocalStorageService.create();

  runApp(
    ProviderScope(
      overrides: <Override>[
        localStorageServiceProvider.overrideWithValue(localStorageService),
      ],
      child: DevicePreview(
        // Opt in with --dart-define=DEVICE_PREVIEW=true (never in release).
        enabled: !kReleaseMode && const bool.fromEnvironment('DEVICE_PREVIEW'),
        builder: (context) => const DalleniApp(),
      ),
    ),
  );
}
