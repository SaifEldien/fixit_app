import 'dart:convert';
import 'package:equatable/equatable.dart';

enum BookingStatus {
  pending,
  accepted,
  confirmed,
  onWay,
  arrived,
  started,
  completed,
  cancelled,
}

BookingStatus bookingStatusFromApi(String? s) {
  switch ((s ?? '').toLowerCase()) {
    case 'accepted':
      return BookingStatus.accepted;
    case 'confirmed':
      return BookingStatus.confirmed;
    case 'onway':
      return BookingStatus.onWay;
    case 'arrived':
      return BookingStatus.arrived;
    case 'started':
      return BookingStatus.started;
    case 'completed':
      return BookingStatus.completed;
    case 'cancelled':
      return BookingStatus.cancelled;
    default:
      return BookingStatus.pending;
  }
}

String bookingStatusToApi(BookingStatus st) {
  switch (st) {
    case BookingStatus.pending:
      return 'pending';
    case BookingStatus.accepted:
      return 'accepted';
    case BookingStatus.confirmed:
      return 'confirmed';
    case BookingStatus.onWay:
      return 'onway';
    case BookingStatus.arrived:
      return 'arrived';
    case BookingStatus.started:
      return 'started';
    case BookingStatus.completed:
      return 'completed';
    case BookingStatus.cancelled:
      return 'cancelled';
  }
}

enum PaymentMethod {
  cash,
  card,
  wallet,
}

enum PaymentStatus {
  pending,
  paid,
  failed,
  refunded,
}

PaymentMethod paymentMethodFromApi(String? s) {
  switch ((s ?? '').toLowerCase()) {
    case 'card':
      return PaymentMethod.card;
    case 'wallet':
      return PaymentMethod.wallet;
    default:
      return PaymentMethod.cash;
  }
}

String paymentMethodToApi(PaymentMethod m) {
  switch (m) {
    case PaymentMethod.cash:
      return 'cash';
    case PaymentMethod.card:
      return 'card';
    case PaymentMethod.wallet:
      return 'wallet';
  }
}

PaymentStatus paymentStatusFromApi(String? s) {
  switch ((s ?? '').toLowerCase()) {
    case 'paid':
      return PaymentStatus.paid;
    case 'failed':
      return PaymentStatus.failed;
    case 'refunded':
      return PaymentStatus.refunded;
    default:
      return PaymentStatus.pending;
  }
}

String paymentStatusToApi(PaymentStatus s) {
  switch (s) {
    case PaymentStatus.pending:
      return 'pending';
    case PaymentStatus.paid:
      return 'paid';
    case PaymentStatus.failed:
      return 'failed';
    case PaymentStatus.refunded:
      return 'refunded';
  }
}

class BookingModel extends Equatable {
  const BookingModel({
    required this.id,
    required this.clientId,
    this.technicianId,
    this.technicianName,
    this.technicianImage,
    this.technicianPhone,
    this.clientName,
    this.clientImage,
    this.clientPhone,
    required this.serviceType,
    required this.description,
    required this.images,
    required this.status,
    required this.address,
    this.lat,
    this.lng,
    this.price,
    this.estimatedHours,
    this.paymentMethod = PaymentMethod.cash,
    this.paymentStatus = PaymentStatus.pending,
    this.transactionId,
    this.createdAt,
    this.scheduledAt,
    this.completedAt,
    this.cancelledBy,
    this.cancelReason,
    this.proofImages = const [],
  });

  final String id;
  final String clientId;
  final String? technicianId;
  final String? technicianName;
  final String? technicianImage;
  final String? technicianPhone;
  final String? clientName;
  final String? clientImage;
  final String? clientPhone;
  final String serviceType;
  final String description;
  final List<String> images;
  final BookingStatus status;
  final String address;
  final double? lat;
  final double? lng;
  final double? price;
  final double? estimatedHours;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? transactionId;
  final DateTime? createdAt;
  final DateTime? scheduledAt;
  final DateTime? completedAt;
  final String? cancelledBy;
  final String? cancelReason;
  final List<String> proofImages;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    double? la;
    double? ln;

    void parseLoc(dynamic loc) {
      if (loc == null) return;
      var data = loc;
      if (data is String && data.trim().startsWith('{')) {
        try {
          data = jsonDecode(data);
        } catch (_) {}
      }

      if (data is Map) {
        if (data['coordinates'] is List) {
          final coords = data['coordinates'] as List;
          if (coords.length >= 2) {
            final double? lon = _toDouble(coords[0]);
            final double? lat = _toDouble(coords[1]);
            if (_isValid(lat, lon)) {
              ln ??= lon;
              la ??= lat;
            }
          }
        }
        final double? lat = _toDouble(data['lat'] ?? data['latitude'] ?? data['latit']);
        final double? lon = _toDouble(data['lng'] ?? data['longitude'] ?? data['longi'] ?? data['long']);
        if (_isValid(lat, lon)) {
          la ??= lat;
          ln ??= lon;
        }
      } else if (data is List && data.length >= 2) {
        final double? lon = _toDouble(data[0]);
        final double? lat = _toDouble(data[1]);
        if (_isValid(lat, lon)) {
          ln ??= lon;
          la ??= lat;
        }
      }
    }

    parseLoc(json['location']);

    final double? rootLat = _toDouble(json['lat'] ?? json['latitude'] ?? json['latit']);
    final double? rootLng = _toDouble(json['lng'] ?? json['longitude'] ?? json['longi'] ?? json['long']);
    if (_isValid(rootLat, rootLng)) {
      la ??= rootLat;
      ln ??= rootLng;
    }

    if (la == null || ln == null) {
      parseLoc(json['currentLocation']);
    }

    if (la == 0.0 && ln == 0.0) {
      la = null;
      ln = null;
    }

    final tech = json['technician'];
    final techId = _optionalId(tech ?? json['technicianId'] ?? json['technician_id']);

    String? tName;
    String? tImg;
    String? tPhone;

    if (tech is Map) {
      tName = tech['fullName']?.toString();
      tImg = tech['profileImage']?.toString();
      tPhone = tech['phone']?.toString();
    }
    tName ??= json['technicianName']?.toString() ?? json['technician_name']?.toString();
    tImg ??= json['technicianImage']?.toString() ?? json['technician_image']?.toString();
    tPhone ??= json['technicianPhone']?.toString() ?? json['technician_phone']?.toString();

    final client = json['client'];
    final clientId = _idOf(client ?? json['clientId'] ?? json['client_id']);

    String? cName;
    String? cImg;
    String? cPhone;
    if (client is Map) {
      cName = client['fullName']?.toString();
      cImg = client['profileImage']?.toString();
      cPhone = client['phone']?.toString();
    }
    cName ??= json['clientName']?.toString() ?? json['client_name']?.toString();
    cImg ??= json['clientImage']?.toString() ?? json['client_image']?.toString();
    cPhone ??= json['clientPhone']?.toString() ?? json['client_phone']?.toString();

    final imgs = json['images'];
    final proofImgs = json['proofImages'];
    return BookingModel(
      id: '${json['_id'] ?? json['id'] ?? ''}',
      clientId: clientId,
      technicianId: techId,
      technicianName: tName,
      technicianImage: tImg,
      technicianPhone: tPhone,
      clientName: cName,
      clientImage: cImg,
      clientPhone: cPhone,
      serviceType: '${json['serviceType'] ?? ''}',
      description: '${json['description'] ?? ''}',
      images: imgs is List ? imgs.map((e) => '$e').toList() : const [],
      proofImages: proofImgs is List ? proofImgs.map((e) => '$e').toList() : const [],
      status: bookingStatusFromApi(json['status']?.toString()),
      address: '${json['address'] ?? ''}',
      lat: la,
      lng: ln,
      price: _toDouble(json['price']),
      estimatedHours: _toDouble(json['hours']),
      createdAt: json['createdAt'] != null ? DateTime.tryParse('${json['createdAt']}') : null,
      scheduledAt: json['scheduledAt'] != null ? DateTime.tryParse('${json['scheduledAt']}') : null,
      completedAt: json['completedAt'] != null ? DateTime.tryParse('${json['completedAt']}') : null,
      cancelledBy: json['cancelledBy']?.toString(),
      cancelReason: json['cancelReason']?.toString(),
    );
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    double? res;
    if (v is num) res = v.toDouble();
    if (v is String) res = double.tryParse(v);
    if (res == null || !res.isFinite) return null;
    return res;
  }

  static bool _isValid(double? lat, double? lng) {
    if (lat == null || lng == null) return false;
    if (lat == 0.0 && lng == 0.0) return false;
    return true;
  }

  static String _idOf(dynamic ref) {
    if (ref is Map) return '${ref['_id'] ?? ref['id'] ?? ''}';
    return '$ref';
  }

  static String? _optionalId(dynamic ref) {
    if (ref == null) return null;
    if (ref is Map && (ref['_id'] != null || ref['id'] != null)) {
      return '${ref['_id'] ?? ref['id']}';
    }
    final s = '$ref';
    return s.isEmpty ? null : s;
  }

  @override
  List<Object?> get props => [
        id,
        clientId,
        technicianId,
        technicianName,
        technicianImage,
        technicianPhone,
        clientName,
        clientImage,
        clientPhone,
        serviceType,
        description,
        images,
        status,
        address,
        lat,
        lng,
        price,
        estimatedHours,
        createdAt,
        scheduledAt,
        completedAt,
        cancelledBy,
        cancelReason,
        proofImages,
      ];

  BookingModel copyWith({
    String? id,
    String? clientId,
    String? technicianId,
    String? technicianName,
    String? technicianImage,
    String? technicianPhone,
    String? clientName,
    String? clientImage,
    String? clientPhone,
    String? serviceType,
    String? description,
    List<String>? images,
    List<String>? proofImages,
    BookingStatus? status,
    String? address,
    double? lat,
    double? lng,
    double? price,
    double? estimatedHours,
    DateTime? createdAt,
    DateTime? scheduledAt,
    DateTime? completedAt,
    String? cancelledBy,
    String? cancelReason,
  }) {
    return BookingModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      technicianId: technicianId ?? this.technicianId,
      technicianName: technicianName ?? this.technicianName,
      technicianImage: technicianImage ?? this.technicianImage,
      technicianPhone: technicianPhone ?? this.technicianPhone,
      clientName: clientName ?? this.clientName,
      clientImage: clientImage ?? this.clientImage,
      clientPhone: clientPhone ?? this.clientPhone,
      serviceType: serviceType ?? this.serviceType,
      description: description ?? this.description,
      images: images ?? this.images,
      proofImages: proofImages ?? this.proofImages,
      status: status ?? this.status,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      price: price ?? this.price,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      cancelReason: cancelReason ?? this.cancelReason,
    );
  }
}

