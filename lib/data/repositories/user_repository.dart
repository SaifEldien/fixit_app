import 'package:dio/dio.dart';
import 'package:fixit_app/data/models/user_model.dart';

class UserRepository {
  UserRepository(this._dio);

  final Dio _dio;

  Future<UserModel?> getUser(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/users/$id');
      final data = res.data?['user'] ?? res.data?['data'] ?? res.data;
      if (data is Map<String, dynamic>) return UserModel.fromJson(data);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<UserModel?> findByContact(String contact) async {
    final encoded = Uri.encodeComponent(contact);
    final res = await _dio.get<Map<String, dynamic>>('/users/find/$encoded');
    final d = res.data;
    if (d == null) return null;
    final u = d['user'] ?? d['data'] ?? d;
    if (u is Map<String, dynamic>) return UserModel.fromJson(u);
    if (u is Map) return UserModel.fromJson(Map<String, dynamic>.from(u));
    return null;
  }

  Future<void> updateLocation(double lat, double lng) async {
    await _dio.put('/users/update-location', data: {
      'lat': lat,
      'lng': lng,
      'location': {
        'type': 'Point',
        'coordinates': [lng, lat],
      },
    });
  }

  Future<UserModel> updateProfile({
    String? fullName,
    String? email,
    String? specialization,
    String? bio,
    Map<String, dynamic>? location,
    String? status,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/users/profile',
      data: {
        'fullName': fullName,
        'email': email,
        'specialization': specialization,
        'bio': bio,
        'location': location,
        'status': status,
      },
    );
    final u = res.data?['user'] ?? res.data?['data'] ?? res.data;
    return UserModel.fromJson(Map<String, dynamic>.from(u));
  }

  Future<UserModel> updateProfileImageUrl(String imageUrl) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/users/profile-image',
      data: {'imageUrl': imageUrl},
    );
    final u = res.data?['user'] ?? res.data?['data'] ?? res.data;
    return UserModel.fromJson(Map<String, dynamic>.from(u));
  }

  Future<String?> uploadProfileImage(String filePath) async {
    final form = FormData.fromMap({
      'image': await MultipartFile.fromFile(filePath),
    });
    final res = await _dio.put<Map<String, dynamic>>(
      '/users/profile-image',
      data: form,
    );
    final url = res.data?['profileImage'] ?? res.data?['url'];
    return url?.toString();
  }
}

