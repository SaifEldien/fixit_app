part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeLoadRequested extends HomeEvent {
  const HomeLoadRequested({
    required this.lat, 
    required this.lng,
    this.radiusKm,
    this.category,
    this.silent = false,
  });

  final double lat;
  final double lng;
  final double? radiusKm;
  final String? category;
  final bool silent;

  @override
  List<Object?> get props => [lat, lng, radiusKm, category, silent];
}

class HomeCategorySelected extends HomeEvent {
  const HomeCategorySelected({
    required this.category,
    required this.lat,
    required this.lng,
  });

  final String? category;
  final double lat;
  final double lng;

  @override
  List<Object?> get props => [category, lat, lng];
}

class HomeRadiusChanged extends HomeEvent {
  const HomeRadiusChanged({
    required this.radiusKm,
    required this.lat,
    required this.lng,
  });

  final double radiusKm;
  final double lat;
  final double lng;

  @override
  List<Object?> get props => [radiusKm, lat, lng];
}

class HomeBookingStatusUpdated extends HomeEvent {
  const HomeBookingStatusUpdated(this.data);
  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [data];
}

class HomeLocationUpdated extends HomeEvent {
  const HomeLocationUpdated(this.data);
  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [data];
}

class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested({this.silent = true});
  final bool silent;

  @override
  List<Object?> get props => [silent];
}

