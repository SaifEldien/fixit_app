import 'package:equatable/equatable.dart';
import 'package:fixit_app/data/models/technician_card.dart';
import 'package:fixit_app/data/repositories/technician_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'technician_list_event.dart';
part 'technician_list_state.dart';

class TechnicianListBloc extends Bloc<TechnicianListEvent, TechnicianListState> {
  TechnicianListBloc(this._repo) : super(const TechnicianListInitial()) {
    on<TechnicianListLoad>(_onLoad);
    on<TechnicianListFilterChanged>(_onFilter);
    on<TechnicianListRefresh>(_onRefresh);
  }

  final TechnicianRepository _repo;
  List<TechnicianCard> _all = const [];
  double? _lastLat;
  double? _lastLng;

  Future<void> _onLoad(TechnicianListLoad event, Emitter<TechnicianListState> emit) async {
    _lastLat = event.lat;
    _lastLng = event.lng;
    emit(const TechnicianListLoading());
    try {
      final filter = event.initialFilter ?? const TechnicianListFilter(maxDistanceKm: 25);

      _all = await _repo.nearbyTechnicians(
        lat: event.lat,
        lng: event.lng,
        distance: filter.maxDistanceKm,
        category: null,
      );

      emit(_apply(filter));
    } catch (e) {
      emit(TechnicianListFailure('$e'));
    }
  }

  Future<void> _onRefresh(TechnicianListRefresh event, Emitter<TechnicianListState> emit) async {
    if (_lastLat == null || _lastLng == null) return;
    try {
      final currentFilter = state is TechnicianListReady 
          ? (state as TechnicianListReady).filter 
          : const TechnicianListFilter(maxDistanceKm: 25);

      _all = await _repo.nearbyTechnicians(
        lat: _lastLat!,
        lng: _lastLng!,
        distance: currentFilter.maxDistanceKm,
        category: null,
      );
      emit(_apply(currentFilter));
    } catch (_) {}
  }

  void _onFilter(TechnicianListFilterChanged event, Emitter<TechnicianListState> emit) {
    emit(_apply(event.filter));
  }

  TechnicianListReady _apply(TechnicianListFilter f) {
    var list = _all.where((t) {
      if (f.category != null) {
        final cat = f.category!.toLowerCase();
        final spec = t.specialization.toLowerCase();
        bool match = spec == cat || 
                    spec.contains(cat) || 
                    cat.contains(spec) ||
                    (cat.startsWith('plumb') && spec.startsWith('plumb')) ||
                    (cat.startsWith('electr') && spec.startsWith('electr')) ||
                    (cat.startsWith('carpen') && spec.startsWith('carpen')) ||
                    (cat.startsWith('paint') && spec.startsWith('paint')) ||
                    (cat.startsWith('clean') && spec.startsWith('clean')) ||
                    (cat == 'hvac' && spec == 'hvac');

        if (!match) return false;
      }

      final d = t.distanceKm ?? 0; 
      if (d > f.maxDistanceKm) return false;

      if (t.rating < f.minRating) return false;
      if (f.isOnlineOnly && !t.isOnline) return false;
      if (f.maxHourlyRate != null && (t.hourlyRate ?? 0) > f.maxHourlyRate!) {
        return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      switch (f.sort) {
        case TechnicianSort.distance:
          return (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999);
        case TechnicianSort.rating:
          return b.rating.compareTo(a.rating);
        case TechnicianSort.price:
          return (a.hourlyRate ?? 0).compareTo(b.hourlyRate ?? 0);
      }
    });

    return TechnicianListReady(technicians: list, filter: f);
  }
}

