import 'package:dio/dio.dart';
import 'package:fixit_app/data/local/session_store.dart';
import 'package:fixit_app/data/models/user_model.dart';

class AuthRepository {
  AuthRepository(this._dio, this._session);

  final Dio _dio;
  final SessionStore _session;

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    double? lat,
    double? lng,
    String specialization = 'none',
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'role': userRoleToApi(role),
        'lat': lat,
        'lng': lng,
        if (lat != null && lng != null)
          'location': {
            'type': 'Point',
            'coordinates': [lng, lat],
          },
        'specialization': role == UserRole.technician ? specialization : 'none',
        'status': 'available',
      },
    );
    return _persistFromResponse(res.data);
  }

  Future<UserModel> login({
    required String emailOrPhone,
    required String password,
  }) async {
    final body = emailOrPhone.contains('@')
        ? {'email': emailOrPhone, 'password': password}
        : {'phone': emailOrPhone, 'password': password};
    final res = await _dio.post<Map<String, dynamic>>('/auth/login', data: body);
    return _persistFromResponse(res.data);
  }

  Future<void> forgotPasswordEmail(String email) async {
    await _dio.post('/auth/forgot-password-email', data: {'email': email});
  }

  Future<void> forgotPasswordPhone(String phone) async {
    await _dio.post('/auth/forgot-password-phone', data: {'phone': phone});
  }

  Future<void> resetPasswordEmail({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    await _dio.post(
      '/auth/reset-password-email',
      data: {'email': email, 'otp': otp, 'newPassword': newPassword},
    );
  }

  Future<UserModel> _persistFromResponse(Map<String, dynamic>? data) async {
    if (data == null) throw StateError('Empty auth response');
    final token = '${data['token'] ?? data['accessToken'] ?? ''}';
    final userRaw = data['user'] ?? data['data'];
    if (token.isEmpty || userRaw is! Map) {
      throw StateError('Invalid auth response shape');
    }
    final user = UserModel.fromJson(Map<String, dynamic>.from(userRaw));
    await _session.writeToken(token);
    await _session.writeUser(user);
    return user;
  }

  Future<void> logout() => _session.clearSession();

  Future<UserModel?> currentUser() => _session.readUser();

  Future<String?> token() => _session.readToken();
}

