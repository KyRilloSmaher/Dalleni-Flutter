import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../profile/data/models/user_response_model.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../questions/data/models/question_model.dart';
import '../../questions/domain/entities/question_entity.dart';

/// Public user directory: search, leaderboards, stats and activity.
class UsersApi {
  UsersApi(this._client);

  final ApiClient _client;

  Future<List<UserProfile>> search(String query) => _client.list(
    '/users/search',
    UserResponseDto.fromJson,
    query: {'query': query},
  );

  Future<List<UserProfile>> topUsers() => _client.list(
    '/users/top-users',
    UserResponseDto.fromJson,
    query: {'count': 10},
  );

  Future<List<UserProfile>> topContributors() => _client.list(
    '/users/top-contributors',
    UserResponseDto.fromJson,
    query: {'count': 10},
  );

  Future<UserProfile> byId(String id) async => UserResponseDto.fromJson(
    await _client.get('/users/$id') as Map<String, dynamic>,
  );

  Future<List<Question>> questions(String userId) =>
      _client.list('/user/$userId/questions', QuestionModel.fromJson);

  Future<List<Answer>> answers(String userId) =>
      _client.list('/user/$userId/answers', AnswerModel.fromJson);
}

final usersApiProvider = Provider<UsersApi>(
  (ref) => UsersApi(ref.read(apiClientProvider)),
);
final userProvider = FutureProvider.autoDispose.family<UserProfile, String>(
  (ref, id) => ref.read(usersApiProvider).byId(id),
);
final userQuestionsProvider = FutureProvider.autoDispose
    .family<List<Question>, String>(
      (ref, id) => ref.read(usersApiProvider).questions(id),
    );
final userAnswersProvider = FutureProvider.autoDispose
    .family<List<Answer>, String>(
      (ref, id) => ref.read(usersApiProvider).answers(id),
    );
