import 'package:dio/dio.dart';
import 'package:fixit_app/data/models/review_model.dart';

class ReviewRepository {
  ReviewRepository(this._dio);

  final Dio _dio;

  Future<void> addReview({
    required String technicianId,
    required String bookingId,
    required double rating,
    required String comment,
  }) async {
    await _dio.post('/reviews', data: {
      'technicianId': technicianId,
      'bookingId': bookingId,
      'rating': rating,
      'comment': comment,
    });
  }

  Future<List<ReviewModel>> getTechnicianReviews(String techId) async {
    final res = await _dio.get<List<dynamic>>('/reviews/tech/$techId');
    final data = res.data;
    if (data == null) return [];
    return data.map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }
}

