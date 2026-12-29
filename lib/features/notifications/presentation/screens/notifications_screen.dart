import 'package:dalleni/features/questions/data/models/question_model.dart';
import 'package:dalleni/features/questions/presentation/screens/question_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../widgets/notification_bell.dart';

class AppNotification {
  AppNotification.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      title = json['title'] as String? ?? '',
      message = json['message'] as String? ?? '',
      isRead = json['isRead'] as bool? ?? false,
      entityType = json['entityType'],
      entityId = json['entityId']?.toString();

  final String id;
  final String title;
  final String message;
  final bool isRead;
  final Object? entityType;
  final String? entityId;

  bool get opensQuestion => entityId != null && '$entityType' == '1';
  bool get opensAnswer => entityId != null && '$entityType' == '2';
}

final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>(
  (ref) => ref
      .read(apiClientProvider)
      .list(
        '/notifications/my-notifications',
        AppNotification.fromJson,
        query: {'PageNumber': 1, 'PageSize': 50},
      ),
);

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('notifications')),
        actions: [
          IconButton(
            tooltip: l10n.translate('markAllRead'),
            icon: const Icon(Icons.done_all_rounded),
            onPressed: () async {
              final ok = await runAction(
                context,
                () => ref
                    .read(apiClientProvider)
                    .put('/notifications/mark-all-as-read'),
              );
              if (ok && context.mounted) {
                ref
                  ..invalidate(notificationsProvider)
                  ..invalidate(unreadCountProvider);
              }
            },
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(notificationsProvider),
        onRetry: () => ref.invalidate(notificationsProvider),
        builder: (items) => RefreshIndicator(
          onRefresh: () => ref.refresh(notificationsProvider.future),
          child: items.isEmpty
              ? ListView(
                  children: [
                    const SizedBox(height: 120),
                    AppEmptyState(
                      title: l10n.translate('noNotificationsTitle'),
                      subtitle: l10n.translate('noNotificationsBody'),
                    ),
                  ],
                )
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      leading: Icon(
                        item.isRead
                            ? Icons.notifications_none_rounded
                            : Icons.notifications_active_rounded,
                        color: item.isRead
                            ? null
                            : Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: item.isRead
                              ? FontWeight.w400
                              : FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(item.message),
                      onTap: () async {
                        final api = ref.read(apiClientProvider);
                        if (!item.isRead) {
                          final ok = await runAction(
                            context,
                            () => api.put(
                              '/notifications/${item.id}/mark-as-read',
                            ),
                          );
                          if (ok && context.mounted) {
                            ref
                              ..invalidate(notificationsProvider)
                              ..invalidate(unreadCountProvider);
                          }
                        }
                        if (context.mounted &&
                            (item.opensQuestion || item.opensAnswer)) {
                          await openFromNotification(context, api, item);
                        }
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// Opens the question behind a question or answer notification.
Future<void> openFromNotification(
  BuildContext context,
  ApiClient api,
  AppNotification item,
) => runAction(context, () async {
  var questionId = item.entityId!;
  if (item.opensAnswer) {
    final answer =
        await api.get('/answers/${item.entityId}') as Map<String, dynamic>;
    questionId = '${answer['questionId']}';
  }
  final question = QuestionModel.fromJson(
    await api.get('/questions/$questionId') as Map<String, dynamic>,
  );
  if (context.mounted) {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuestionDetailsScreen(question: question),
      ),
    );
  }
  return null;
});
