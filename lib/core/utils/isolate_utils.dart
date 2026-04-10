import 'package:flutter/foundation.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/models/technician_card.dart';

class IsolateUtils {
  static Future<List<BookingModel>> parseBookings(List<dynamic> rawList) {
    return compute(_parseBookingList, rawList);
  }

  static Future<List<TechnicianCard>> parseTechnicians(List<dynamic> rawList) {
    return compute(_parseTechnicianList, rawList);
  }

  static Future<List<BookingModel>> parseBookingMap(Map<String, dynamic> data) {
    return compute(_parseBookingMap, data);
  }
}

List<BookingModel> _parseBookingList(List<dynamic> rawList) {
  return rawList
      .map((e) => BookingModel.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
}

List<TechnicianCard> _parseTechnicianList(List<dynamic> rawList) {
  return rawList
      .map((e) => TechnicianCard.fromGraphql(Map<String, dynamic>.from(e as Map)))
      .toList();
}

List<BookingModel> _parseBookingMap(Map<String, dynamic> data) {
  final results = <BookingModel>[];
  final seenIds = <String>{};

  void addAll(List? list) {
    if (list == null) return;
    for (final e in list) {
      final booking = BookingModel.fromJson(Map<String, dynamic>.from(e as Map));
      if (seenIds.add(booking.id)) {
        results.add(booking);
      }
    }
  }

  final rawData = data['data'] ?? data;
  if (rawData is List) {
    addAll(rawData);
  } else if (rawData is Map) {
    addAll(rawData['available'] as List?);
    addAll(rawData['active'] as List?);
    addAll(rawData['bookings'] as List?);
  }

  return results;
}

