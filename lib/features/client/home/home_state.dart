part of 'home_bloc.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.featured,
    required this.lat,
    required this.lng,
    this.activeBookings = const [],
    this.techLocations = const {},
    this.radiusKm = 20.0,
    this.selectedCategory,
    this.isRefreshing = false,
  });

  final List<TechnicianCard> featured;
  final double lat;
  final double lng;
  final List<BookingModel> activeBookings;
  final Map<String, LatLng> techLocations;
  final double radiusKm;
  final String? selectedCategory;
  final bool isRefreshing;

  @override
  List<Object?> get props => [
        featured,
        lat,
        lng,
        activeBookings,
        techLocations,
        radiusKm,
        selectedCategory,
        isRefreshing,
      ];

  HomeLoaded copyWith({
    List<TechnicianCard>? featured,
    double? lat,
    double? lng,
    List<BookingModel>? activeBookings,
    Map<String, LatLng>? techLocations,
    double? radiusKm,
    String? Function()? selectedCategory,
    bool? isRefreshing,
  }) {
    return HomeLoaded(
      featured: featured ?? this.featured,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      activeBookings: activeBookings ?? this.activeBookings,
      techLocations: techLocations ?? this.techLocations,
      radiusKm: radiusKm ?? this.radiusKm,
      selectedCategory:
          selectedCategory != null ? selectedCategory() : this.selectedCategory,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}

class HomeFailure extends HomeState {
  const HomeFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

