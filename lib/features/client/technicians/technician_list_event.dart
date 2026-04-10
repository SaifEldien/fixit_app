part of 'technician_list_bloc.dart';

abstract class TechnicianListEvent extends Equatable {
  const TechnicianListEvent();

  @override
  List<Object?> get props => [];
}

class TechnicianListLoad extends TechnicianListEvent {
  const TechnicianListLoad({
    required this.lat,
    required this.lng,
    this.initialFilter,
  });

  final double lat;
  final double lng;
  final TechnicianListFilter? initialFilter;

  @override
  List<Object?> get props => [lat, lng, initialFilter];
}

enum TechnicianSort { distance, rating, price }

class TechnicianListFilter extends Equatable {
  const TechnicianListFilter({
    this.maxDistanceKm = 25,
    this.minRating = 0,
    this.maxHourlyRate,
    this.sort = TechnicianSort.distance,
    this.category,
    this.isOnlineOnly = false,
  });

  final double maxDistanceKm;
  final double minRating;
  final double? maxHourlyRate;
  final TechnicianSort sort;
  final String? category;
  final bool isOnlineOnly;

  @override
  List<Object?> get props => [maxDistanceKm, minRating, maxHourlyRate, sort, category, isOnlineOnly];
}

class TechnicianListFilterChanged extends TechnicianListEvent {
  const TechnicianListFilterChanged(this.filter);

  final TechnicianListFilter filter;

  @override
  List<Object?> get props => [filter];
}

class TechnicianListRefresh extends TechnicianListEvent {
  const TechnicianListRefresh();
}

