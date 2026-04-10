import 'package:equatable/equatable.dart';

class ReviewModel extends Equatable {
  const ReviewModel({
    required this.id,
    required this.technicianId,
    required this.clientId,
    required this.clientName,
    this.clientImage,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String technicianId;
  final String clientId;
  final String clientName;
  final String? clientImage;
  final double rating;
  final String comment;
  final DateTime createdAt;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final client = json['client'];
    return ReviewModel(
      id: json['_id'] ?? json['id'] ?? '',
      technicianId: json['technician'] ?? '',
      clientId: client is Map ? (client['_id'] ?? client['id'] ?? '') : (json['client'] ?? ''),
      clientName: client is Map ? (client['fullName'] ?? 'User') : 'User',
      clientImage: client is Map ? client['profileImage']?.toString() : null,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'technician': technicianId,
      'rating': rating,
      'comment': comment,
    };
  }

  @override
  List<Object?> get props => [
        id,
        technicianId,
        clientId,
        clientName,
        clientImage,
        rating,
        comment,
        createdAt,
      ];
}

