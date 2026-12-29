import 'package:flutter/foundation.dart';
import 'package:dalleni/features/notifications/presentation/providers/notification_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/dio_client.dart';
import '../providers/core_providers.dart';

enum AppStartState { loading, onboarding, auth, main }

final appEntryControllerProvider =
    NotifierProvider<AppEntryController, AppStartState>(AppEntryController.new);

class AppEntryController extends Notifier<AppStartState> {
  bool _didScheduleInit = false;

  @override
  AppStartState build() {
    ref.listen(sessionExpiredProvider, (_, _) => state = AppStartState.auth);
    if (!_didScheduleInit) {
      _didScheduleInit = true;
      Future.microtask(_init);
    }
    return AppStartState.loading;
  }

  Future<void> _init() async {
    final storage = ref.read(localStorageServiceProvider);

    final isFirst = storage.isFirstLaunch();
    final hasToken = storage.getToken()?.isNotEmpty ?? false;

    if (isFirst) {
      state = AppStartState.onboarding;
    } else if (hasToken) {
      await ref.read(authRepositoryProvider).restoreSession();
      state = AppStartState.main;
    } else {
      state = AppStartState.auth;
    }
  }

  Future<void> completeOnboarding() async {
    final storage = ref.read(localStorageServiceProvider);

    await storage.setFirstLaunchDone();

    state = AppStartState.auth;
  }

  void completeLogin() {
    state = AppStartState.main;
  }

  Future<void> logout() async {
    // Deactivate push first: it needs the token and device id that
    // the repository logout wipes.
    try {
      await ref
          .read(notificationControllerProvider.notifier)
          .deactivateDeviceOnLogout();
    } catch (error) {
      debugPrint('Device deactivation failed: $error');
    }
    await ref.read(authRepositoryProvider).logout();
    state = AppStartState.auth;
  }
}
