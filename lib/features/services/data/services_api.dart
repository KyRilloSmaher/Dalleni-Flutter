import 'package:dalleni/core/network/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../official_entities/data/models/service_model.dart';

class Rating {
  Rating.fromJson(Map<String, dynamic> json)
    : id = '${json['id']}',
      userId = '${json['userId']}',
      serviceId = '${json['serviceId']}',
      value = (json['value'] as num?)?.toInt() ?? 0,
      comment = json['comment'] as String?,
      userName = json['userName'] as String?;

  final String id;
  final String userId;
  final String serviceId;
  final int value;
  final String? comment;
  final String? userName;
}

/// Services and service ratings.
class ServicesApi {
  ServicesApi(this._client);

  final ApiClient _client;

  Future<List<ServiceModel>> all({int page = 1}) => _client.list(
    '/services',
    ServiceModel.fromJson,
    query: {'PageNumber': page, 'PageSize': 30},
  );

  Future<List<ServiceModel>> search(String keyword) => _client.list(
    '/services/search',
    ServiceModel.fromJson,
    query: {'keyword': keyword},
  );

  Future<ServiceModel> byId(String id) async => ServiceModel.fromJson(
    await _client.get('/services/$id') as Map<String, dynamic>,
  );

  Future<List<ServiceModel>> byCategory(String categoryId) =>
      _client.list('/services/category/$categoryId', ServiceModel.fromJson);

  Future<List<Rating>> ratings(String serviceId) =>
      _client.list('/service/$serviceId/ratings', Rating.fromJson);

  Future<List<Rating>> myRatings() =>
      _client.list('/ratings/user-ratings', Rating.fromJson);

  Future<Rating> ratingById(String id) async => Rating.fromJson(
    await _client.get('/ratings/$id') as Map<String, dynamic>,
  );

  /// The signed-in person's rating for a service, or null.
  Future<Rating?> myRatingFor(String serviceId) async {
    try {
      final data = await _client.get('/ratings/service/$serviceId/user-rate');
      return data is Map<String, dynamic> ? Rating.fromJson(data) : null;
    } on ApiException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 400) return null;
      rethrow;
    }
  }

  /// Creates the rating, or updates it when [existingId] is given.
  Future<void> rate({
    required String serviceId,
    required int value,
    String? comment,
    String? existingId,
  }) => existingId == null
      ? _client.post(
          '/ratings/create',
          body: {'serviceId': serviceId, 'value': value, 'comment': comment},
        )
      : _client.put(
          '/ratings/$existingId/update',
          body: {'rateId': existingId, 'value': value, 'comment': comment},
        );

  Future<void> deleteRating(String id) => _client.delete('/ratings/$id/delete');
}

final servicesApiProvider = Provider<ServicesApi>(
  (ref) => ServicesApi(ref.read(apiClientProvider)),
);

final serviceProvider = FutureProvider.autoDispose.family<ServiceModel, String>(
  (ref, id) => ref.read(servicesApiProvider).byId(id),
);

final serviceRatingsProvider = FutureProvider.autoDispose
    .family<List<Rating>, String>(
      (ref, id) => ref.read(servicesApiProvider).ratings(id),
    );

final myRatingProvider = FutureProvider.autoDispose.family<Rating?, String>(
  (ref, id) => ref.read(servicesApiProvider).myRatingFor(id),
);
final myRatingsProvider = FutureProvider.autoDispose<List<Rating>>(
  (ref) => ref.read(servicesApiProvider).myRatings(),
);
