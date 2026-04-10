import 'package:equatable/equatable.dart';

class TechnicianCard extends Equatable {
  const TechnicianCard({
    required this.id,
    required this.fullName,
    required this.specialization,
    required this.rating,
    this.profileImage,
    this.distanceKm,
    this.hourlyRate,
    this.isOnline = false,
    this.status = 'available',
    this.lat,
    this.lng,
  });

  final String id;
  final String fullName;
  final String specialization;
  final double rating;
  final String? profileImage;
  final double? distanceKm;
  final double? hourlyRate;
  final bool isOnline;
  final String status;
  final double? lat;
  final double? lng;

  factory TechnicianCard.fromGraphql(Map<String, dynamic> m) {
    final tech = m['technician'] is Map ? m['technician'] as Map<String, dynamic> : 
                 (m['user'] is Map ? m['user'] as Map<String, dynamic> : m);

    double? la;
    double? ln;

    final possibleLocs = [tech['location'], m['location'], tech['currentLocation'], m['currentLocation']];
    for (final loc in possibleLocs) {
      if (loc is Map) {
        if (loc['coordinates'] is List) {
          final coords = loc['coordinates'] as List;
          if (coords.length >= 2) {
            ln = _toDouble(coords[0]);
            la = _toDouble(coords[1]);
            if (la != null && ln != null) break;
          }
        }
        final latVal = loc['lat'] ?? loc['latitude'] ?? loc['latit'];
        final lngVal = loc['lng'] ?? loc['longitude'] ?? loc['longi'] ?? loc['long'];
        if (latVal != null && lngVal != null) {
          la = _toDouble(latVal);
          ln = _toDouble(lngVal);
          break;
        }
      }
    }

    la ??= _toDouble(tech['lat'] ?? m['lat'] ?? tech['latitude'] ?? m['latitude'] ?? tech['techLat'] ?? m['techLat']);
    ln ??= _toDouble(tech['lng'] ?? m['lng'] ?? tech['longitude'] ?? m['longitude'] ?? tech['techLng'] ?? m['techLng']);

    if (la == 0.0 && ln == 0.0) {
      la = null;
      ln = null;
    }

    return TechnicianCard(
      id: '${tech['id'] ?? tech['_id'] ?? m['id'] ?? m['_id'] ?? ''}',
      fullName: '${tech['fullName'] ?? m['fullName'] ?? ''}',
      specialization: '${tech['specialization'] ?? m['specialization'] ?? ''}',
      rating: _toDouble(tech['ratingAvg'] ?? tech['rating'] ?? m['ratingAvg'] ?? m['rating']) ?? 0.0,
      profileImage: (tech['profileImage'] ?? m['profileImage'])?.toString(),
      distanceKm: _toDouble(m['distanceKm'] ?? m['distance'] ?? m['dist']),
      hourlyRate: _toDouble(tech['price'] ?? tech['hourlyRate'] ?? m['price'] ?? m['hourlyRate']),
      isOnline: tech['isOnline'] == true || m['isOnline'] == true,
      status: tech['status']?.toString() ?? m['status']?.toString() ?? 'available',
      lat: la,
      lng: ln,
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

  @override
  List<Object?> get props =>
      [id, fullName, specialization, rating, profileImage, distanceKm, hourlyRate, isOnline, status, lat, lng];

  TechnicianCard copyWith({
    String? id,
    String? fullName,
    String? specialization,
    double? rating,
    String? profileImage,
    double? distanceKm,
    double? hourlyRate,
    bool? isOnline,
    String? status,
    double? lat,
    double? lng,
  }) {
    return TechnicianCard(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      specialization: specialization ?? this.specialization,
      rating: rating ?? this.rating,
      profileImage: profileImage ?? this.profileImage,
      distanceKm: distanceKm ?? this.distanceKm,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      isOnline: isOnline ?? this.isOnline,
      status: status ?? this.status,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

