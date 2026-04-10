import 'package:equatable/equatable.dart';

enum UserRole { client, technician, admin }

UserRole userRoleFromApi(String? raw) {
  switch ((raw ?? '').toLowerCase()) {
    case 'technician':
      return UserRole.technician;
    case 'admin':
      return UserRole.admin;
    default:
      return UserRole.client;
  }
}

String userRoleToApi(UserRole role) {
  switch (role) {
    case UserRole.technician:
      return 'technician';
    case UserRole.admin:
      return 'admin';
    case UserRole.client:
      return 'client';
  }
}

enum UserStatus { available, working }

UserStatus userStatusFromApi(String? raw) {
  switch ((raw ?? '').toLowerCase()) {
    case 'working':
      return UserStatus.working;
    default:
      return UserStatus.available;
  }
}

String userStatusToApi(UserStatus status) =>
    status == UserStatus.working ? 'working' : 'available';

class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.status = UserStatus.available,
    this.specialization = 'none',
    this.profileImage,
    this.bio,
    this.lat,
    this.lng,
    this.isOnline = false,
    this.isPhoneVerified = false,
    this.ratingAvg = 0.0,
    this.totalReviews = 0,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final UserStatus status;
  final String specialization;
  final String? profileImage;
  final String? bio;
  final double? lat;
  final double? lng;
  final bool isOnline;
  final bool isPhoneVerified;
  final double ratingAvg;
  final int totalReviews;
  final DateTime? createdAt;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] ?? json['currentLocation'];
    double? la;
    double? ln;

    if (loc is Map) {
      if (loc['coordinates'] is List) {
        final c = loc['coordinates'] as List;
        if (c.length >= 2) {
          ln = _toDouble(c[0]);
          la = _toDouble(c[1]);
        }
      }
      la ??= _toDouble(loc['lat'] ?? loc['latitude'] ?? loc['latit']);
      ln ??= _toDouble(loc['lng'] ?? loc['longitude'] ?? loc['longi'] ?? loc['long']);
    }

    la ??= _toDouble(json['lat'] ?? json['latitude'] ?? json['latit']);
    ln ??= _toDouble(json['lng'] ?? json['longitude'] ?? json['longi'] ?? json['long']);

    if (la == 0.0 && ln == 0.0) {
      la = null;
      ln = null;
    }

    return UserModel(
      id: '${json['_id'] ?? json['id'] ?? ''}',
      fullName: '${json['fullName'] ?? ''}',
      email: '${json['email'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      role: userRoleFromApi(json['role']?.toString()),
      status: userStatusFromApi(json['status']?.toString()),
      specialization: '${json['specialization'] ?? 'none'}',
      profileImage: json['profileImage']?.toString(),
      bio: json['bio']?.toString(),
      lat: la,
      lng: ln,
      isOnline: json['isOnline'] == true,
      isPhoneVerified: json['isPhoneVerified'] == true,
      ratingAvg: _toDouble(json['ratingAvg']) ?? 0.0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': userRoleToApi(role),
        'status': userStatusToApi(status),
        'specialization': specialization,
        'profileImage': profileImage,
        'bio': bio,
        'lat': lat,
        'lng': lng,
        'isOnline': isOnline,
        'isPhoneVerified': isPhoneVerified,
        'ratingAvg': ratingAvg,
        'totalReviews': totalReviews,
        'createdAt': createdAt?.toIso8601String(),
      };

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    UserRole? role,
    UserStatus? status,
    String? specialization,
    String? profileImage,
    String? bio,
    double? lat,
    double? lng,
    bool? isOnline,
    bool? isPhoneVerified,
    double? ratingAvg,
    int? totalReviews,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      specialization: specialization ?? this.specialization,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isOnline: isOnline ?? this.isOnline,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      totalReviews: totalReviews ?? this.totalReviews,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        email,
        phone,
        role,
        status,
        specialization,
        profileImage,
        bio,
        lat,
        lng,
        isOnline,
        isPhoneVerified,
        ratingAvg,
        totalReviews,
        createdAt,
      ];
}

