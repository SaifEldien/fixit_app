import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:fixit_app/core/graphql/documents.dart';
import 'package:fixit_app/data/models/technician_card.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class TechnicianRepository {
  TechnicianRepository(this._dio, this._client);

  final Dio _dio;
  final GraphQLClient? _client;

  Future<List<TechnicianCard>> nearbyTechnicians({
    required double lat,
    required double lng,
    required double distance,
    String? category,
  }) async {
    try {
      final response = await _dio.get('/services/nearby', queryParameters: {
        'lat': lat,
        'lng': lng,
        'distance': (distance * 1000).toInt(),
        'category': ?category,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        List<dynamic> list = [];
        if (data is List) {
          list = data;
        } else if (data is Map) {
          list = data['data'] ?? data['technicians'] ?? [];
        }
        return list
            .map((e) => TechnicianCard.fromGraphql(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('❌ [TechnicianRepository.nearby] Error: $e');
      return [];
    }
  }

  Future<List<TechnicianCard>> featuredTechnicians({
    required double lat,
    required double lng,
    int limit = 8,
  }) async {
    final c = _client;
    if (c != null) {
      final result = await c.query(
        QueryOptions(
          document: gql(GraphqlDocuments.featuredTechnicians),
          variables: {'lat': lat, 'lng': lng, 'limit': limit},
          fetchPolicy: FetchPolicy.networkOnly,
        ),
      );
      if (!result.hasException && result.data != null) {
        final list = result.data!['featuredTechnicians'] as List<dynamic>?;
        if (list != null) {
          return list
              .map((e) => TechnicianCard.fromGraphql(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
      }
    }
    return [];
  }

  Future<List<TechnicianCard>> listTechnicians({
    required double lat,
    required double lng,
    double maxDistanceKm = 50,
    double minRating = 0,
    double? maxHourlyRate,
  }) async {
    final all = await nearbyTechnicians(lat: lat, lng: lng, distance: maxDistanceKm);

    return all.where((t) {
      if (t.rating < minRating) return false;
      if (maxHourlyRate != null && (t.hourlyRate ?? 9999) > maxHourlyRate) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final da = a.distanceKm ?? 999;
        final db = b.distanceKm ?? 999;
        return da.compareTo(db);
      });
  }
}

