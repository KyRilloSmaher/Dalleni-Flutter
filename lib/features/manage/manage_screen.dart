import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/jwt_utils.dart';
import '../../core/providers/core_providers.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/form_screen.dart';
import '../users/presentation/screens/user_profile_screen.dart';

typedef Json = Map<String, dynamic>;

const _roleClaim =
    'http://schemas.microsoft.com/ws/2008/06/identity/claims/role';

/// The entity the person belongs to, or null. The server still enforces
/// every permission; this only decides what to show.
final myEntityProvider = FutureProvider.autoDispose<Json?>((ref) async {
  try {
    return await ref
            .read(apiClientProvider)
            .get('/official-entities/my-entities')
        as Json?;
  } on ApiException catch (e) {
    if (e.statusCode == 404 || e.statusCode == 400) return null;
    rethrow;
  }
});

final _entityServicesProvider = FutureProvider.autoDispose
    .family<List<Json>, String>(
      (ref, id) => ref
          .read(apiClientProvider)
          .list('/services/official-entity/$id', (json) => json),
    );

bool _isAdmin(WidgetRef ref) {
  final token = ref.read(localStorageServiceProvider).getToken();
  if (token == null) return false;
  final role = JwtUtils.decodePayload(token)[_roleClaim];
  return (role is List ? role : [role]).any(
    (r) => '$r'.toUpperCase() == 'ADMIN',
  );
}

Future<FormData> _multipart(Map<String, Object?> values) async {
  final map = <String, Object>{};
  for (final entry in values.entries) {
    final value = entry.value;
    if (value is XFile) {
      map[entry.key] = await MultipartFile.fromFile(
        value.path,
        filename: value.name,
      );
    } else if (value != null && '$value'.isNotEmpty) {
      map[entry.key] = value;
    }
  }
  return FormData.fromMap(map);
}

List<FieldSpec> _entityFields(Json? e) => [
  FieldSpec('Name', label: 'name', initial: e?['name']),
  FieldSpec(
    'Description',
    label: 'description',
    initial: e?['description'],
    lines: 4,
  ),
  FieldSpec(
    'WebsiteUrl',
    label: 'website',
    initial: e?['websiteUrl'],
    required: false,
    keyboard: TextInputType.url,
  ),
  const FieldSpec('Logo', label: 'logo', required: false, isImage: true),
];

/// Entity management, invitations and (for admins) platform administration.
class ManageScreen extends ConsumerWidget {
  const ManageScreen({super.key});

  Future<void> _form(
    BuildContext context,
    WidgetRef ref,
    String title,
    List<FieldSpec> fields,
    Future<Object?> Function(ApiClient api, Map<String, Object?> v) submit,
  ) async {
    final api = ref.read(apiClientProvider);
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FormScreen(
          titleKey: title,
          fields: fields,
          onSubmit: (v) => submit(api, v),
        ),
      ),
    );
    if (saved == true && context.mounted) ref.invalidate(myEntityProvider);
  }

  Future<void> _serviceForm(
    BuildContext context,
    WidgetRef ref,
    String entityId, [
    Json? service,
  ]) async {
    final api = ref.read(apiClientProvider);
    Map<Object, String> categories = {};
    final loaded = await runAction(context, () async {
      final items = await api.list('/categories', (json) => json);
      categories = {for (final c in items) '${c['id']}': '${c['name']}'};
      return null;
    });
    if (!loaded || !context.mounted) return;

    await _form(
      context,
      ref,
      service == null ? 'addService' : 'edit',
      [
        FieldSpec('name', initial: service?['name']),
        FieldSpec('description', initial: service?['description'], lines: 3),
        FieldSpec(
          'requiredDocuments',
          initial: service?['requiredDocuments'],
          lines: 3,
        ),
        FieldSpec(
          'fees',
          initial: service?['fees'],
          required: false,
          keyboard: TextInputType.number,
        ),
        FieldSpec(
          'categoryId',
          label: 'category',
          initial: service?['categoryId'],
          options: categories,
        ),
        FieldSpec(
          'isAvailable',
          label: 'available',
          initial: service?['isAvailable'],
          isSwitch: true,
        ),
      ],
      (api, v) {
        final body = {
          ...v,
          'fees': num.tryParse('${v['fees'] ?? ''}'),
          'officialEntityId': entityId,
          if (service != null) 'id': service['id'],
        };
        return service == null
            ? api.post('/services/create', body: body)
            : api.put('/services/${service['id']}', body: body);
      },
    );
    if (context.mounted) ref.invalidate(_entityServicesProvider(entityId));
  }

  Future<void> _invite(
    BuildContext context,
    WidgetRef ref,
    String entityId,
  ) async {
    final api = ref.read(apiClientProvider);
    Map<Object, String> roles = {};
    final loaded = await runAction(context, () async {
      final raw = await api.get('/v1/lookups/entity-roles') as List<dynamic>;
      roles = {
        for (final r in raw.cast<Json>())
          r['value'] as Object: '${r['displayName']}',
      };
      return null;
    });
    if (!loaded || !context.mounted) return;
    await _form(
      context,
      ref,
      'inviteMember',
      [
        const FieldSpec('email', keyboard: TextInputType.emailAddress),
        FieldSpec('role', options: roles),
      ],
      (api, v) =>
          api.post('/official-entity-members/$entityId/invite', body: v),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entity = ref.watch(myEntityProvider);
    final admin = _isAdmin(ref);
    final api = ref.read(apiClientProvider);

    Widget action(IconData icon, String key, VoidCallback onTap) => Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(l10n.translate(key)),
        onTap: onTap,
      ),
    );

    Widget heading(String key) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(
        l10n.translate(key),
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );

    // Ask for one id, then run a destructive or restoring call on it.
    void byId(String title, Future<Object?> Function(String id) run) => _form(
      context,
      ref,
      title,
      const [FieldSpec('id')],
      (_, v) => run('${v['id']}'),
    );

    Future<void> confirmed(
      String message,
      Future<Object?> Function() run,
    ) async {
      if (!await confirmDialog(context, message)) return;
      if (!context.mounted) return;
      final ok = await runAction(context, run, successKey: 'done');
      if (ok && context.mounted) ref.invalidate(myEntityProvider);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('manage'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          heading('myEntity'),
          AsyncView(
            value: entity,
            onRetry: () => ref.invalidate(myEntityProvider),
            builder: (e) {
              if (e == null) return Text(l10n.translate('noEntity'));
              final id = '${e['id']}';
              final services = ref.watch(_entityServicesProvider(id));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: ListTile(
                      title: Text('${e['name']}'),
                      subtitle: Text('${e['description']}', maxLines: 2),
                      trailing: e['isVerified'] == true
                          ? const Icon(Icons.verified_rounded)
                          : null,
                    ),
                  ),
                  action(
                    Icons.edit_outlined,
                    'editEntity',
                    () => _form(
                      context,
                      ref,
                      'editEntity',
                      _entityFields(e),
                      (api, v) async => api.put(
                        '/official-entities/$id',
                        body: await _multipart(v),
                      ),
                    ),
                  ),
                  action(
                    Icons.person_add_alt,
                    'inviteMember',
                    () => _invite(context, ref, id),
                  ),
                  action(
                    Icons.add_circle_outline,
                    'addService',
                    () => _serviceForm(context, ref, id),
                  ),
                  action(
                    Icons.delete_outline,
                    'deleteEntity',
                    () => confirmed(
                      'confirmDelete',
                      () => api.delete('/official-entities/$id'),
                    ),
                  ),
                  heading('services'),
                  for (final s in services.valueOrNull ?? const <Json>[])
                    Card(
                      child: ListTile(
                        title: Text('${s['name']}'),
                        subtitle: Text(
                          l10n.translate(
                            s['isAvailable'] == true
                                ? 'available'
                                : 'unavailable',
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (choice) async {
                            if (choice == 'edit') {
                              await _serviceForm(context, ref, id, s);
                              return;
                            }
                            if (choice == 'delete' &&
                                !await confirmDialog(
                                  context,
                                  'confirmDelete',
                                )) {
                              return;
                            }
                            if (!context.mounted) return;
                            await runAction(
                              context,
                              () => choice == 'delete'
                                  ? api.delete('/services/${s['id']}')
                                  : api.patch(
                                      '/services/${s['id']}/toggle-availability',
                                    ),
                              successKey: 'done',
                            );
                            if (context.mounted) {
                              ref.invalidate(_entityServicesProvider(id));
                            }
                          },
                          itemBuilder: (_) => [
                            for (final (value, key) in const [
                              ('edit', 'edit'),
                              ('toggle', 'toggleAvailability'),
                              ('delete', 'delete'),
                            ])
                              PopupMenuItem(
                                value: value,
                                child: Text(l10n.translate(key)),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          heading('invitations'),
          action(
            Icons.mark_email_read_outlined,
            'acceptInvitation',
            () => _form(
              context,
              ref,
              'acceptInvitation',
              const [FieldSpec('token', label: 'invitationCode')],
              (api, v) => api.get(
                '/official-entity-members/invitations/accept?Token='
                '${Uri.encodeQueryComponent('${v['token']}')}',
              ),
            ),
          ),
          if (admin) ...[
            heading('administration'),
            action(
              Icons.add_business_outlined,
              'createEntity',
              () => _form(
                context,
                ref,
                'createEntity',
                _entityFields(null),
                (api, v) async => api.post(
                  '/admin/official-entities/create',
                  body: await _multipart(v),
                ),
              ),
            ),
            action(
              Icons.verified_outlined,
              'verifyEntity',
              () => byId(
                'verifyEntity',
                (id) => api.post('/official-entities/$id/verify'),
              ),
            ),
            action(
              Icons.restore,
              'restoreEntity',
              () => byId(
                'restoreEntity',
                (id) => api.post('/official-entities/$id/restore'),
              ),
            ),
            action(
              Icons.manage_accounts_outlined,
              'createOwner',
              () => _form(
                context,
                ref,
                'createOwner',
                const [
                  FieldSpec('id', label: 'entityId'),
                  FieldSpec('FirstName', label: 'firstName'),
                  FieldSpec('LastName', label: 'lastName'),
                  FieldSpec('UserName', label: 'userName'),
                  FieldSpec(
                    'PhoneNumber',
                    label: 'phoneNumber',
                    keyboard: TextInputType.phone,
                  ),
                  FieldSpec(
                    'Email',
                    label: 'email',
                    keyboard: TextInputType.emailAddress,
                  ),
                  FieldSpec('Password', label: 'password', obscure: true),
                ],
                (api, v) async {
                  final body = {...v}..remove('id');
                  return api.post(
                    '/admin/official-entity/${v['id']}/create-owner',
                    body: await _multipart(body),
                  );
                },
              ),
            ),
            action(
              Icons.settings_backup_restore,
              'restoreService',
              () => byId(
                'restoreService',
                (id) => api.post('/services/$id/restore'),
              ),
            ),
            action(
              Icons.person_search_outlined,
              'findByEmail',
              () => _form(
                context,
                ref,
                'findByEmail',
                const [
                  FieldSpec('email', keyboard: TextInputType.emailAddress),
                ],
                (api, v) async {
                  final navigator = Navigator.of(context);
                  final user =
                      await api.get(
                            '/users/by-email/${Uri.encodeComponent('${v['email']}')}',
                          )
                          as Json;
                  // Open after the form has closed itself.
                  Future.microtask(
                    () => navigator.push(
                      MaterialPageRoute(
                        builder: (_) =>
                            UserProfileScreen(userId: '${user['id']}'),
                      ),
                    ),
                  );
                  return null;
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
