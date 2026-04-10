import 'package:dio/dio.dart';
import 'package:fixit_app/data/models/booking_model.dart';

class BookingRepository {
  BookingRepository(this._dio);

  final Dio _dio;

  Future<BookingModel> createBooking({
    required String serviceType,
    required String description,
    required double lat,
    required double lng,
    required String address,
    String? technicianId,
    List<String>? imagePaths,
    double? price,
    double? estimatedHours,
    DateTime? scheduledAt,
    PaymentMethod paymentMethod = PaymentMethod.cash,
  }) async {
    final locationData = {
      'type': 'Point',
      'coordinates': [lng, lat],
    };

    if (imagePaths != null && imagePaths.isNotEmpty) {
      final form = FormData();
      form.fields.addAll([
        MapEntry('serviceType', serviceType),
        MapEntry('description', description),
        MapEntry('lat', '$lat'),
        MapEntry('lng', '$lng'),
        MapEntry('location', '{"type":"Point","coordinates":[$lng,$lat]}'),
        MapEntry('address', address),
        MapEntry('paymentMethod', paymentMethodToApi(paymentMethod)),
        if (technicianId != null) ...[
          MapEntry('technician', technicianId),
          MapEntry('technicianId', technicianId),
        ],
        if (price != null) MapEntry('price', '$price'),
        if (estimatedHours != null) MapEntry('estimatedHours', '$estimatedHours'),
        if (estimatedHours != null) MapEntry('hours', '$estimatedHours'),
        if (scheduledAt != null) MapEntry('scheduledAt', scheduledAt.toIso8601String()),
      ]);
      for (final path in imagePaths) {
        form.files.add(MapEntry('images', await MultipartFile.fromFile(path)));
      }
      final res = await _dio.post<Map<String, dynamic>>(
        '/bookings/create',
        data: form,
      );
      return BookingModel.fromJson(_unwrapBooking(res.data));
    }

    final body = <String, dynamic>{
      'serviceType': serviceType,
      'description': description,
      'location': locationData,
      'lat': lat,
      'lng': lng,
      'address': address,
      'paymentMethod': paymentMethodToApi(paymentMethod),
      'technician': technicianId,
      'technicianId': technicianId,
      'price': price,
      'estimatedHours': estimatedHours,
      'hours': estimatedHours,
      'scheduledAt': scheduledAt?.toIso8601String(),
    };
    body.removeWhere((key, value) => value == null);

    final res = await _dio.post<Map<String, dynamic>>(
      '/bookings/create',
      data: body,
    );
    return BookingModel.fromJson(_unwrapBooking(res.data));
  }

  Map<String, dynamic> _unwrapBooking(Map<String, dynamic>? data) {
    if (data == null) return {};
    final b = data['booking'] ?? data['data'];
    if (b is Map) return Map<String, dynamic>.from(b);
    return Map<String, dynamic>.from(data);
  }

  Future<List<BookingModel>> myBookings() async {
    final res = await _dio.get<dynamic>('/bookings/available');
    final data = res.data;
    if (data == null) return const [];

    final rawData = (data is Map && data.containsKey('data')) ? data['data'] : data;

    if (rawData is List) {
      return rawData
          .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    if (rawData is Map) {
      final dataMap = Map<String, dynamic>.from(rawData);
      final allRaw = <dynamic>[];
      if (dataMap['available'] is List) allRaw.addAll(dataMap['available'] as List);
      if (dataMap['active'] is List) allRaw.addAll(dataMap['active'] as List);
      if (dataMap['bookings'] is List) allRaw.addAll(dataMap['bookings'] as List);

      if (allRaw.isNotEmpty) {
        return allRaw
            .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    }

    return const [];
  }

  Future<BookingModel> getBooking(String id) async {
    final bookings = await myBookings();
    return bookings.firstWhere(
      (e) => e.id == id,
      orElse: () => throw Exception('Booking not found: $id'),
    );
  }

  Future<BookingModel> updateStatus({
    required String bookingId,
    required BookingStatus status,
    double? price,
    double? estimatedHours,
    String? cancelReason,
    String? cancelledBy,
    List<String>? proofImagePaths,
  }) async {
    final data = {
      'bookingId': bookingId,
      'status': bookingStatusToApi(status),
      'price': price,
      'hours': estimatedHours,
      'cancelReason': cancelReason,
      'cancelledBy': cancelledBy,
    };

    data.removeWhere((key, value) => value == null);

    if (proofImagePaths != null && proofImagePaths.isNotEmpty) {
      final form = FormData();
      data.forEach((key, value) {
        form.fields.add(MapEntry(key, value.toString()));
      });
      for (final path in proofImagePaths) {
        form.files.add(MapEntry('proofImages', await MultipartFile.fromFile(path)));
      }
      final res = await _dio.put<Map<String, dynamic>>(
        '/bookings/status',
        data: form,
      );
      return BookingModel.fromJson(_unwrapBooking(res.data));
    }

    final res = await _dio.put<Map<String, dynamic>>(
      '/bookings/status',
      data: data,
    );
    return BookingModel.fromJson(_unwrapBooking(res.data));
  }

  Future<BookingModel> updatePaymentStatus({
    required String bookingId,
    required PaymentStatus status,
    String? transactionId,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/bookings/payment-status',
      data: {
        'bookingId': bookingId,
        'paymentStatus': paymentStatusToApi(status),
        'transactionId': transactionId,
      },
    );
    return BookingModel.fromJson(_unwrapBooking(res.data));
  }

  Future<Map<String, String>> initializePayment({
    required String bookingId,
    required double amount,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/bookings/initiate-payment',
      data: {
        'bookingId': bookingId,
        'amount': amount,
      },
    );
    final data = res.data?['data'] ?? res.data ?? {};
    return Map<String, String>.from(data);
  }

  Future<Map<String, List<BookingModel>>> getAvailableJobs({double? lat, double? lng, int radius = 10}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/bookings/available',
      queryParameters: {
        'lat': lat,
        'lng': lng,
        'radius': radius,
      },
    );
    final data = res.data;
    if (data == null) return {'available': [], 'active': []};

    final rawData = data['data'] ?? data;

    if (rawData is List) {
      final list = rawData.map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      return {
        'available': [],
        'active': list,
      };
    }

    if (rawData is Map) {
      final dataMap = Map<String, dynamic>.from(rawData);
      final availableList = dataMap['available'] as List? ?? [];
      final activeList = dataMap['active'] as List? ?? [];
      final otherBookings = dataMap['bookings'] as List? ?? [];

      return {
        'available': availableList.map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
        'active': activeList.map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
        'bookings': otherBookings.map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      };
    }

    return {'available': [], 'active': []};
  }
}

