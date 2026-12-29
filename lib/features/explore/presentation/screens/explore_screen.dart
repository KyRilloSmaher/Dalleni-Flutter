import 'package:dalleni/core/network/api_exception.dart';
import 'package:dalleni/features/questions/data/models/question_model.dart';
import 'package:dalleni/features/questions/presentation/widgets/related_questions.dart';
import '../../../../core/network/api_client.dart';
import '../../../official_entities/data/models/official_entity_model.dart';
import '../../../official_entities/presentation/screens/official_entity_details_screen.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../../official_entities/data/models/service_model.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../services/data/services_api.dart';
import '../../../services/presentation/screens/service_details_screen.dart';
import '../../../users/data/users_api.dart';
import '../../../users/presentation/screens/user_profile_screen.dart';

final _queryProvider = StateProvider.autoDispose<String>((ref) => '');

final _categoryProvider = StateProvider.autoDispose<String?>((ref) => null);

final _categoriesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
      (ref) => ref.read(apiClientProvider).list('/categories', (json) => json),
    );

final _categoryInfoProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>(
      (ref, id) async =>
          await ref.read(apiClientProvider).get('/categories/$id')
              as Map<String, dynamic>,
    );

final _tagsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((
  ref,
) {
  final query = ref.watch(_queryProvider);
  return ref
      .read(apiClientProvider)
      .list(
        query.isEmpty ? '/tags' : '/tags/search',
        (json) => json,
        query: query.isEmpty ? null : {'query': query},
      );
});

final _servicesProvider = FutureProvider.autoDispose<List<ServiceModel>>((ref) {
  final query = ref.watch(_queryProvider);
  final api = ref.read(servicesApiProvider);
  final category = ref.watch(_categoryProvider);
  if (category != null) return api.byCategory(category);
  return query.isEmpty ? api.all() : api.search(query);
});

final _peopleProvider = FutureProvider.autoDispose<List<UserProfile>>((ref) {
  final query = ref.watch(_queryProvider);
  final api = ref.read(usersApiProvider);
  return query.isEmpty ? api.topUsers() : api.search(query);
});

final _contributorsProvider = FutureProvider.autoDispose<List<UserProfile>>(
  (ref) => ref.read(usersApiProvider).topContributors(),
);

final _entitiesProvider = FutureProvider.autoDispose<List<OfficialEntityModel>>(
  (ref) {
    final query = ref.watch(_queryProvider);
    return ref
        .read(apiClientProvider)
        .list(
          query.isEmpty
              ? '/official-entities/verified'
              : '/official-entities/search',
          OfficialEntityModel.fromJson,
          query: query.isEmpty
              ? {'PageNumber': 1, 'PageSize': 30}
              : {'keyword': query},
        );
  },
);

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(_queryProvider.notifier).state = value.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searching = ref.watch(_queryProvider).isNotEmpty;
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.translate('navExplore')),
          actions: const [NotificationBell()],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l10n.translate('services')),
              Tab(text: l10n.translate('entities')),
              Tab(text: l10n.translate(searching ? 'people' : 'topUsers')),
              Tab(text: l10n.translate('topContributors')),
              Tab(text: l10n.translate('tags')),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                onChanged: _onChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: l10n.translate('exploreSearchHint'),
                ),
              ),
            ),
            const _CategoryBar(),
            Expanded(
              child: TabBarView(
                children: [
                  AsyncView(
                    value: ref.watch(_servicesProvider),
                    onRetry: () => ref.invalidate(_servicesProvider),
                    builder: (items) => _list(
                      items.length,
                      () => ref.refresh(_servicesProvider.future),
                      (context, i) => ListTile(
                        leading: const Icon(Icons.miscellaneous_services),
                        title: Text(items[i].name ?? ''),
                        subtitle: Text(items[i].officialEntityName ?? ''),
                        onTap: () =>
                            _open(ServiceDetailsScreen(serviceId: items[i].id)),
                      ),
                    ),
                  ),
                  AsyncView(
                    value: ref.watch(_entitiesProvider),
                    onRetry: () => ref.invalidate(_entitiesProvider),
                    builder: (items) => _list(
                      items.length,
                      () => ref.refresh(_entitiesProvider.future),
                      (context, i) => ListTile(
                        leading: const Icon(Icons.account_balance_outlined),
                        title: Text(items[i].name ?? ''),
                        subtitle: Text(
                          items[i].description ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => _open(
                          OfficialEntityDetailsScreen(
                            officialEntityId: items[i].id,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _people(_peopleProvider),
                  _people(_contributorsProvider),
                  AsyncView(
                    value: ref.watch(_tagsProvider),
                    onRetry: () => ref.invalidate(_tagsProvider),
                    builder: (tags) => _list(
                      tags.length,
                      () => ref.refresh(_tagsProvider.future),
                      (context, i) => ListTile(
                        leading: const Icon(Icons.tag_rounded),
                        title: Text('${tags[i]['name']}'),
                        onTap: () => _open(
                          TagQuestionsScreen(
                            tagId: '${tags[i]['id']}',
                            name: '${tags[i]['name']}',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _people(AutoDisposeFutureProvider<List<UserProfile>> provider) =>
      AsyncView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        builder: (users) => _list(
          users.length,
          () => ref.refresh(provider.future),
          (context, i) => ListTile(
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(users[i].fullName),
            subtitle: Text(
              '${context.l10n.translate('reputation')}: ${users[i].reputation}',
            ),
            onTap: () => _open(UserProfileScreen(userId: users[i].id)),
          ),
        ),
      );

  Widget _list(
    int count,
    Future<Object?> Function() onRefresh,
    IndexedWidgetBuilder itemBuilder,
  ) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView.builder(
      // Leave room for the floating bottom bar.
      padding: const EdgeInsets.only(bottom: 110),
      itemCount: count == 0 ? 1 : count,
      itemBuilder: count == 0
          ? (context, _) => Padding(
              padding: const EdgeInsets.all(48),
              child: Center(child: Text(context.l10n.translate('nothingYet'))),
            )
          : itemBuilder,
    ),
  );

  void _open(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}

/// Filters the services tab by category.
class _CategoryBar extends ConsumerWidget {
  const _CategoryBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(_categoriesProvider).valueOrNull ?? const [];
    final selected = ref.watch(_categoryProvider);
    final controller = DefaultTabController.of(context);
    final info = selected == null
        ? null
        : ref.watch(_categoryInfoProvider(selected)).valueOrNull;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => controller.index != 0 || items.isEmpty
          ? const SizedBox.shrink()
          : Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      for (final c in items)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: FilterChip(
                            label: Text('${c['name']}'),
                            selected: selected == '${c['id']}',
                            onSelected: (on) =>
                                ref.read(_categoryProvider.notifier).state = on
                                ? '${c['id']}'
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
                if ((info?['description'] ?? '').toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('${info!['description']}'),
                  ),
              ],
            ),
    );
  }
}

class TagQuestionsScreen extends ConsumerWidget {
  const TagQuestionsScreen({
    super.key,
    required this.tagId,
    required this.name,
  });

  final String tagId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions = ref
        .read(apiClientProvider)
        .list('/tags/$tagId/questions', QuestionModel.fromJson);
    return Scaffold(
      appBar: AppBar(title: Text('#$name')),
      body: FutureBuilder(
        future: questions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(errorText(snapshot.error!)));
          }
          final items = snapshot.data;
          if (items == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              for (final question in items) QuestionLink(question: question),
            ],
          );
        },
      ),
    );
  }
}
