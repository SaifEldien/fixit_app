import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/models/technician_card.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/data/repositories/technician_repository.dart';

import 'package:fixit_app/features/client/home/home_bloc.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/locale/category_labels.dart';
import 'package:fixit_app/features/location/bloc/location_cubit.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:fixit_app/shared/widgets/confirm_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/widgets/technician_tile.dart';
import '../../../shared/utils/map_utils.dart';

class ClientHomePage extends StatelessWidget {
  const ClientHomePage({
    super.key,
    required this.technicianRepository,
    required this.bookingRepository,
  });

  final TechnicianRepository technicianRepository;
  final BookingRepository bookingRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final loc = context.read<LocationCubit>().state;
        final bloc = HomeBloc(
          technicianRepository,
          bookingRepository,
          context.read<SocketService>(),
        );
        if (loc.lat != null && loc.lng != null) {
          bloc.add(HomeLoadRequested(lat: loc.lat!, lng: loc.lng!));
        }
        return bloc;
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<LocationCubit, LocationState>(
            listenWhen: (prev, curr) {
              if (prev.lat == null || prev.lng == null) {
                return curr.lat != null && curr.lng != null;
              }
              if (curr.lat == null || curr.lng == null) return false;
              return (prev.lat! - curr.lat!).abs() > 0.001 ||
                  (prev.lng! - curr.lng!).abs() > 0.001;
            },
            listener: (context, loc) {
              if (loc.lat != null && loc.lng != null) {
                context.read<HomeBloc>().add(
                  HomeLoadRequested(lat: loc.lat!, lng: loc.lng!),
                );
              }
              if (loc.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(loc.error!),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
          ),
        ],
        child: const _ClientHomeBody(),
      ),
    );
  }
}

class _ClientHomeBody extends StatefulWidget {
  const _ClientHomeBody();

  @override
  State<_ClientHomeBody> createState() => _ClientHomeBodyState();
}

class _ClientHomeBodyState extends State<_ClientHomeBody>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  String? _selectedTechnicianId;
  String? _selectedBookingId;
  bool _showTechnicians = true;
  bool _isFabExpanded = false;
  bool _isMapReady = false;
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;

  void _fitMapToRadius(double lat, double lng, double radiusKm) {
    final latDelta = radiusKm / 111.0;
    final lngDelta = radiusKm / (111.0 * (lat.abs() > 80 ? 0.1 : 1.0));

    if (!lat.isFinite ||
        !lng.isFinite ||
        !latDelta.isFinite ||
        !lngDelta.isFinite) {
      return;
    }

    final southWest = LatLng(lat - latDelta, lng - lngDelta);
    final northEast = LatLng(lat + latDelta, lng + lngDelta);

    if (southWest.latitude == northEast.latitude &&
        southWest.longitude == northEast.longitude) {
      return;
    }

    if (!_isMapReady) return;

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(southWest, northEast),
        padding: const EdgeInsets.fromLTRB(60, 180, 60, 220),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _toggleFab() {
    setState(() {
      _isFabExpanded = !_isFabExpanded;
      if (_isFabExpanded) {
        _fabController.forward();
      } else {
        _fabController.reverse();
      }
    });
  }

  void _showRadiusPicker(
    BuildContext context,
    double radiusKm,
    double lat,
    double lng,
  ) {
    final l10n = context.l10n;
    double localRadius = radiusKm;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.searchRadius,
                    style: Theme.of(sheetContext).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.searchRadiusDescription(localRadius.round()),
                    style: Theme.of(
                      sheetContext,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.near_me, color: AppTheme.brand),
                      Expanded(
                        child: Slider(
                          value: localRadius,
                          min: 5,
                          max: 100,
                          divisions: 19,
                          label: l10n.kmShort(localRadius.round().toString()),
                          onChanged: (val) {
                            setModalState(() {
                              localRadius = val;
                            });
                            context.read<HomeBloc>().add(
                              HomeRadiusChanged(
                                radiusKm: val,
                                lat: lat,
                                lng: lng,
                              ),
                            );
                          },
                        ),
                      ),
                      Text(
                        l10n.kmShort(localRadius.round().toString()),
                        style: Theme.of(sheetContext).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.brand,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: Text(l10n.done),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationCubit, LocationState>(
          listenWhen: (prev, curr) {
            if (prev.lat == null || prev.lng == null) {
              return curr.lat != null && curr.lng != null;
            }
            if (curr.lat == null || curr.lng == null) return false;
            return (prev.lat! - curr.lat!).abs() > 0.001 ||
                (prev.lng! - curr.lng!).abs() > 0.001;
          },
          listener: (context, state) {
            if (_isMapReady && state.lat != null && state.lng != null) {
              _mapController.move(
                LatLng(state.lat!, state.lng!),
                _mapController.camera.zoom,
              );
            }
          },
        ),
        BlocListener<HomeBloc, HomeState>(
          listenWhen: (prev, curr) {
            if (curr is! HomeLoaded) return false;
            if (prev is! HomeLoaded) return true;

            if (prev.radiusKm != curr.radiusKm) return true;

            final currCompleted = curr.activeBookings.any(
              (b) => b.status == BookingStatus.completed,
            );
            final prevCompleted = prev.activeBookings.any(
              (b) => b.status == BookingStatus.completed,
            );
            return (currCompleted && !prevCompleted) ||
                (curr.activeBookings.length != prev.activeBookings.length);
          },
          listener: (context, state) {
            if (state is HomeLoaded) {
              final loc = context.read<LocationCubit>().state;

              if (loc.lat != null && loc.lng != null) {
                _fitMapToRadius(loc.lat!, loc.lng!, state.radiusKm);
              }

              final completed = state.activeBookings
                  .where((b) => b.status == BookingStatus.completed)
                  .toList();
              if (completed.isNotEmpty) {
                final b = completed.first;
                context.push('/client/review/${b.id}', extra: b);
              }
            }
          },
        ),
      ],
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            RepaintBoundary(
              child: BlocBuilder<LocationCubit, LocationState>(
                buildWhen: (prev, curr) =>
                    (prev.lat != curr.lat) || (prev.lng != curr.lng),
                builder: (context, locState) {
                  return BlocBuilder<HomeBloc, HomeState>(
                    buildWhen: (prev, curr) {
                      if (prev is! HomeLoaded || curr is! HomeLoaded) {
                        return true;
                      }
                      return !listEquals(prev.featured, curr.featured) ||
                          !listEquals(
                            prev.activeBookings,
                            curr.activeBookings,
                          ) ||
                          !mapEquals(prev.techLocations, curr.techLocations) ||
                          prev.radiusKm != curr.radiusKm;
                    },
                    builder: (context, homeState) {
                      if (homeState is HomeInitial ||
                          homeState is HomeLoading) {
                        return const _HomeShimmer();
                      }

                      final lat = locState.lat ?? 0.0;
                      final lng = locState.lng ?? 0.0;

                      return FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: LatLng(lat, lng),
                          initialZoom: locState.lat != null ? 13 : 2,
                          onMapReady: () {
                            setState(() => _isMapReady = true);
                            final homeState = context.read<HomeBloc>().state;
                            if (homeState is HomeLoaded &&
                                locState.lat != null &&
                                locState.lng != null) {
                              _fitMapToRadius(
                                locState.lat!,
                                locState.lng!,
                                homeState.radiusKm,
                              );
                            }
                          },
                          onTap: (_, _) {
                            if (_selectedTechnicianId != null ||
                                _selectedBookingId != null) {
                              setState(() {
                                _selectedTechnicianId = null;
                                _selectedBookingId = null;
                              });
                            }
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: MapConfig.getUrl(context),
                            subdomains: MapConfig.subdomains,
                            userAgentPackageName: MapConfig.userAgent,
                            retinaMode: RetinaMode.isHighDensity(context),
                            tileProvider: CachedTileProvider(
                              userAgent: MapConfig.userAgent,
                            ),
                          ),
                          if (homeState is HomeLoaded)
                            CircleLayer(
                              circles: [
                                CircleMarker(
                                  point: LatLng(lat, lng),
                                  radius: homeState.radiusKm * 1000,
                                  useRadiusInMeter: true,
                                  color: AppTheme.brand.withValues(alpha: 0.05),
                                  borderColor: AppTheme.brand.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderStrokeWidth: 1,
                                ),
                              ],
                            ),
                          _MapMarkersLayer(
                            homeState: homeState,
                            locState: locState,
                            selectedTechnicianId: _selectedTechnicianId,
                            selectedBookingId: _selectedBookingId,
                            showTechnicians: _showTechnicians,
                            onTechnicianTap: (id) => setState(() {
                              _selectedBookingId = null;
                              _selectedTechnicianId = id;
                            }),
                            onBookingTap: (id) => setState(() {
                              _selectedTechnicianId = null;
                              _selectedBookingId = id;
                            }),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            const _HomeUIOverlay(),

            _DynamicUIOverlay(
              isMapReady: _isMapReady,
              isFabExpanded: _isFabExpanded,
              fabAnimation: _fabAnimation,
              toggleFab: _toggleFab,
              showTechnicians: _showTechnicians,
              onToggleTechnicians: () =>
                  setState(() => _showTechnicians = !_showTechnicians),
              onCenterLocation: () {
                if (!_isMapReady) return;
                final loc = context.read<LocationCubit>().state;
                if (loc.lat != null && loc.lng != null) {
                  _mapController.move(LatLng(loc.lat!, loc.lng!), 14);
                }
              },
              onSelectBooking: (id) => setState(() => _selectedBookingId = id),
              mapController: _mapController,
            ),
          ],
        ),
      ),
    );
  }
}

class _MapMarkersLayer extends StatelessWidget {
  const _MapMarkersLayer({
    required this.homeState,
    required this.locState,
    required this.selectedTechnicianId,
    required this.selectedBookingId,
    required this.showTechnicians,
    required this.onTechnicianTap,
    required this.onBookingTap,
  });

  final HomeState homeState;
  final LocationState locState;
  final String? selectedTechnicianId;
  final String? selectedBookingId;
  final bool showTechnicians;
  final Function(String) onTechnicianTap;
  final Function(String) onBookingTap;

  @override
  Widget build(BuildContext context) {
    if (homeState is! HomeLoaded) return const SizedBox.shrink();
    final state = homeState as HomeLoaded;
    final theme = Theme.of(context);

    return MarkerLayer(
      markers: [
        if (locState.lat != null && locState.lng != null)
          Marker(
            point: LatLng(locState.lat!, locState.lng!),
            width: 40,
            height: 40,
            alignment: Alignment.center,
            child: const RepaintBoundary(child: _UserLocationMarker()),
          ),

        ...state.activeBookings.map((b) {
          final isTracking =
              b.status == BookingStatus.onWay ||
              b.status == BookingStatus.started;
          final pos = isTracking ? state.techLocations[b.id] : null;
          final mLat = pos?.latitude ?? b.lat;
          final mLng = pos?.longitude ?? b.lng;
          if (mLat == null || mLng == null) return null;

          final isExpanded = selectedBookingId == b.id;
          return Marker(
            key: ValueKey('booking_${b.id}'),
            point: LatLng(mLat, mLng),
            width: isExpanded ? 320 : 60,
            height: isExpanded ? 500 : 60,
            alignment: Alignment.topCenter,
            child: RepaintBoundary(
              child: _AnimatedMarker(
                isExpanded: isExpanded,
                onTap: () => onBookingTap(b.id),
                compactChild: _CompactBookingMarker(
                  icon: _getServiceIcon(b.serviceType),
                  color: _statusColor(theme, b.status),
                ),
                expandedChild: OverflowBox(
                  maxWidth: 320,
                  maxHeight: 500,
                  alignment: Alignment.bottomCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 500,
                      maxWidth: 320,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _ActiveBookingCard(booking: b),
                        const SizedBox(height: 4),
                        _CompactBookingMarker(
                          icon: _getServiceIcon(b.serviceType),
                          color: _statusColor(theme, b.status),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).whereType<Marker>(),

        if (showTechnicians)
          ...state.featured.where((t) => t.lat != null && t.lng != null).map((
            t,
          ) {
            final isExpanded = selectedTechnicianId == t.id;
            return Marker(
              key: ValueKey('tech_${t.id}'),
              point: LatLng(t.lat!, t.lng!),
              width: isExpanded ? 320 : 60,
              height: isExpanded ? 500 : 80,
              alignment: Alignment.topCenter,
              child: RepaintBoundary(
                child: _AnimatedMarker(
                  isExpanded: isExpanded,
                  onTap: () => onTechnicianTap(t.id),
                  compactChild: _CompactTechMarker(
                    technician: t,
                    icon: _getServiceIcon(t.specialization),
                  ),
                  expandedChild: OverflowBox(
                    maxWidth: 320,
                    maxHeight: 500,
                    alignment: Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxHeight: 500,
                        maxWidth: 320,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _ExpandedTechCard(
                            technician: t,
                            onBook: () => _handleBooking(context, t),
                          ),
                          const SizedBox(height: 4),
                          _CompactTechMarker(
                            technician: t,
                            icon: _getServiceIcon(t.specialization),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).whereType<Marker>(),
      ],
    );
  }

  void _handleBooking(BuildContext context, TechnicianCard t) {
    if (!t.isOnline) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.techOffline)));
      return;
    }
    context.push(
      Uri(
        path: '/client/book',
        queryParameters: {
          'category': t.specialization,
          'technicianId': t.id,
          'techName': t.fullName,
          if (t.profileImage != null) 'techImage': t.profileImage,
          if (t.hourlyRate != null) 'price': t.hourlyRate!.toStringAsFixed(0),
        },
      ).toString(),
    );
  }
}

class _AnimatedMarker extends StatelessWidget {
  const _AnimatedMarker({
    required this.isExpanded,
    required this.onTap,
    required this.compactChild,
    required this.expandedChild,
  });

  final bool isExpanded;
  final VoidCallback onTap;
  final Widget compactChild;
  final Widget expandedChild;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
        return Stack(
          alignment: Alignment.bottomCenter,
          children: <Widget>[...previousChildren, ?currentChild],
        );
      },
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          alignment: Alignment.bottomCenter,
          child: child,
        ),
      ),
      child: GestureDetector(
        key: ValueKey(isExpanded),
        onTap: isExpanded ? null : onTap,
        child: isExpanded ? expandedChild : compactChild,
      ),
    );
  }
}

class _HomeUIOverlay extends StatelessWidget {
  const _HomeUIOverlay();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.onSurface,
                        letterSpacing: -1,
                      ),
                    ),
                    Text(
                      l10n.findExpertToday,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _HomeSearchBar(),
          ],
        ),
      ),
    );
  }
}

class _HomeSearchBar extends StatelessWidget {
  const _HomeSearchBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) =>
          (p is HomeLoaded && c is HomeLoaded && p.radiusKm != c.radiusKm),
      builder: (context, state) {
        final theme = Theme.of(context);
        final radius = state is HomeLoaded ? state.radiusKm : 20.0;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                const Icon(Icons.search, color: AppTheme.brand),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    readOnly: true,
                    onTap: () => context.push('/client/technicians'),
                    decoration: InputDecoration(
                      hintText: context.l10n.searchHint,
                      hintStyle: const TextStyle(fontSize: 12),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, indent: 10, endIndent: 10),
                _RadiusButton(radius: radius),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RadiusButton extends StatelessWidget {
  const _RadiusButton({required this.radius});
  final double radius;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        final home = context.read<HomeBloc>().state;
        final loc = context.read<LocationCubit>().state;
        if (home is HomeLoaded && loc.lat != null) {
          context
              .findAncestorStateOfType<_ClientHomeBodyState>()
              ?._showRadiusPicker(context, radius, loc.lat!, loc.lng!);
        }
      },
      child: Row(
        children: [
          const Icon(Icons.tune_rounded, size: 20, color: AppTheme.brand),
          const SizedBox(width: 4),
          Text(
            context.l10n.kmShort(radius.round().toString()),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.brand,
            ),
          ),
        ],
      ),
    );
  }
}

class _DynamicUIOverlay extends StatelessWidget {
  const _DynamicUIOverlay({
    required this.isFabExpanded,
    required this.fabAnimation,
    required this.toggleFab,
    required this.showTechnicians,
    required this.onToggleTechnicians,
    required this.onCenterLocation,
    required this.onSelectBooking,
    required this.mapController,
    required this.isMapReady,
  });

  final bool isFabExpanded;
  final Animation<double> fabAnimation;
  final VoidCallback toggleFab;
  final bool showTechnicians;
  final VoidCallback onToggleTechnicians;
  final VoidCallback onCenterLocation;
  final Function(String) onSelectBooking;
  final MapController mapController;
  final bool isMapReady;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) {
        if (p is! HomeLoaded || c is! HomeLoaded) return true;
        return !listEquals(p.activeBookings, c.activeBookings);
      },
      builder: (context, state) {
        final active = state is HomeLoaded
            ? state.activeBookings
            : <BookingModel>[];
        final l10n = context.l10n;

        return Stack(
          children: [
            if (active.isNotEmpty)
              Positioned(
                left: 16,
                right: 16,
                bottom: isFabExpanded ? 160 : 140,
                child: _PersistentActiveBookingOverlay(
                  bookings: active,
                  onTap: (b) {
                    onSelectBooking(b.id);
                    if (isMapReady && b.lat != null && b.lng != null) {
                      mapController.move(LatLng(b.lat!, b.lng!), 15);
                    }
                  },
                ),
              ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (isFabExpanded) ...[
                    _FabMenuItem(
                      animation: fabAnimation,
                      label: l10n.settings,
                      icon: Icons.settings_rounded,
                      onPressed: () {
                        toggleFab();
                        context.push('/settings');
                      },
                    ),
                    const SizedBox(height: 12),
                    _FabMenuItem(
                      animation: fabAnimation,
                      label: showTechnicians
                          ? l10n.hideExperts
                          : l10n.showExperts,
                      icon: showTechnicians
                          ? Icons.person_off_rounded
                          : Icons.person_search_rounded,
                      onPressed: () {
                        toggleFab();
                        onToggleTechnicians();
                      },
                    ),
                    const SizedBox(height: 12),
                    _FabMenuItem(
                      animation: fabAnimation,
                      label: l10n.myLocation,
                      icon: Icons.my_location,
                      onPressed: () {
                        toggleFab();
                        onCenterLocation();
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    children: [
                      if (!isFabExpanded)
                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.push('/client/book'),
                            child: Container(
                              height: 56,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.inverseSurface,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.shadowColor.withValues(
                                      alpha: 0.2,
                                    ),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.bolt_rounded,
                                    color: theme.colorScheme.onInverseSurface,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      l10n.requestService,
                                      style: TextStyle(
                                        color:
                                            theme.colorScheme.onInverseSurface,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (!isFabExpanded) const SizedBox(width: 12),
                      GestureDetector(
                        onTap: toggleFab,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          height: 56,
                          width: isFabExpanded
                              ? MediaQuery.of(context).size.width - 32
                              : 56,
                          decoration: BoxDecoration(
                            color: isFabExpanded
                                ? theme.colorScheme.surface
                                : AppTheme.brand,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (isFabExpanded
                                            ? theme.shadowColor
                                            : AppTheme.brand)
                                        .withValues(alpha: 0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            border: isFabExpanded
                                ? Border.all(
                                    color: AppTheme.brand.withValues(
                                      alpha: 0.2,
                                    ),
                                  )
                                : null,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (isFabExpanded)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.close_rounded,
                                      color: AppTheme.brand,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.close,
                                      style: const TextStyle(
                                        color: AppTheme.brand,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _UserLocationMarker extends StatelessWidget {
  const _UserLocationMarker();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.brand.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 12,
          height: 12,
          decoration: const BoxDecoration(
            color: AppTheme.brand,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeShimmer extends StatelessWidget {
  const _HomeShimmer();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surface,
      child: Stack(
        children: [
          const LoadingShimmer(width: double.infinity, height: double.infinity),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LoadingShimmer.rectangular(width: 150, height: 32),
                  const SizedBox(height: 8),
                  const LoadingShimmer.rectangular(width: 200, height: 16),
                  const SizedBox(height: 24),
                  LoadingShimmer.rectangular(
                    width: double.infinity,
                    height: 56,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactBookingMarker extends StatelessWidget {
  const _CompactBookingMarker({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        CustomPaint(
          size: const Size(12, 8),
          painter: _TrianglePainter(
            color: color,
            borderColor: Colors.white.withValues(alpha: 0.5),
            isUpsideDown: false,
          ),
        ),
      ],
    );
  }
}

class _CompactTechMarker extends StatelessWidget {
  const _CompactTechMarker({required this.technician, required this.icon});
  final TechnicianCard technician;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: AppTheme.brand.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: Center(child: Icon(icon, color: AppTheme.brand, size: 24)),
            ),
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: technician.isOnline
                    ? (technician.status == 'working'
                          ? Colors.orange
                          : Colors.green)
                    : Colors.grey,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ],
        ),
        CustomPaint(
          size: const Size(10, 6),
          painter: _TrianglePainter(
            color: Colors.white,
            borderColor: AppTheme.brand.withValues(alpha: 0.1),
            isUpsideDown: false,
          ),
        ),
      ],
    );
  }
}

class _ExpandedTechCard extends StatelessWidget {
  const _ExpandedTechCard({required this.technician, required this.onBook});
  final TechnicianCard technician;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return TechnicianTile(card: technician, onBook: onBook);
  }
}

class _ActiveBookingCard extends StatelessWidget {
  const _ActiveBookingCard({required this.booking});
  final BookingModel booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPending = booking.status == BookingStatus.pending;
    final isAccepted = booking.status == BookingStatus.accepted;
    final isConfirmed = booking.status == BookingStatus.confirmed;
    final isOnWay = booking.status == BookingStatus.onWay;
    final isArrived = booking.status == BookingStatus.arrived;
    final isStarted = booking.status == BookingStatus.started;
    final isTracking = isOnWay || isArrived || isStarted;
    final canCancel =
        isPending || isAccepted || isConfirmed || isOnWay || isArrived;

    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _statusColor(theme, booking.status).withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _statusColor(
                      theme,
                      booking.status,
                    ).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getStatusIcon(booking.status),
                    color: _statusColor(theme, booking.status),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getStatusText(
                          context,
                          booking.status,
                          booking.serviceType,
                          booking,
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: _statusColor(theme, booking.status),
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (booking.scheduledAt != null)
                        Text(
                          context.l10n.scheduledFor(
                            booking.scheduledAt!.toLocal().toString().split(
                              ' ',
                            )[0],
                          ),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (booking.technicianId != null) ...[
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                        backgroundImage: booking.technicianImage != null
                            ? CachedNetworkImageProvider(
                                booking.technicianImage!,
                              )
                            : null,
                        child: booking.technicianImage == null
                            ? Icon(
                                Icons.person,
                                color: theme.colorScheme.primary,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.technicianName ??
                                  context.l10n.assignedTechnician,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  context.formatRating(4.9),
                                  style: theme.textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.filledTonal(
                            onPressed: () =>
                                context.push('/chat/${booking.id}'),
                            icon: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: () {
                              if (booking.technicianPhone != null) {
                                launchUrl(
                                  Uri.parse('tel:${booking.technicianPhone}'),
                                );
                              }
                            },
                            icon: const Icon(Icons.phone_outlined, size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _DetailColumn(
                      label: context.l10n.pricePerHourLabel,
                      value: context.formatPrice(booking.price),
                      icon: Icons.attach_money_rounded,
                      color: Colors.green[700]!,
                    ),
                    _DetailColumn(
                      label: context.l10n.estDuration,
                      value: context.l10n.hoursShort(
                        (booking.estimatedHours ?? 1).toStringAsFixed(1),
                      ),
                      icon: Icons.timer_outlined,
                      color: AppTheme.brand,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (canCancel)
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => _cancelBooking(context, booking),
                          child: Text(context.l10n.cancel),
                        ),
                      ),
                    if (isAccepted) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _confirmTechnician(context, booking),
                          child: Text(context.l10n.confirm),
                        ),
                      ),
                    ],
                    if (isTracking)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => context.push(
                            '/client/track/${booking.id}?lat=${booking.lat}&lng=${booking.lng}',
                            extra: booking,
                          ),
                          icon: const Icon(Icons.gps_fixed_rounded, size: 18),
                          label: Flexible(
                            child: Text(
                              context.l10n.liveTracking,
                              style: const TextStyle(fontSize: 9),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailColumn extends StatelessWidget {
  const _DetailColumn({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 18, color: color.withValues(alpha: 0.7)),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.grey[600],
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

class _FabMenuItem extends StatelessWidget {
  const _FabMenuItem({
    required this.animation,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final Animation<double> animation;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: animation,
        alignment: Alignment.bottomRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  margin: const EdgeInsetsDirectional.only(end: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.shadowColor.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: onPressed,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: AppTheme.brand.withValues(alpha: 0.1),
                  ),
                ),
                child: Icon(icon, color: AppTheme.brand, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersistentActiveBookingOverlay extends StatelessWidget {
  const _PersistentActiveBookingOverlay({
    required this.bookings,
    required this.onTap,
  });
  final List<BookingModel> bookings;
  final Function(BookingModel) onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = bookings
        .where(
          (b) =>
              b.status != BookingStatus.completed &&
              b.status != BookingStatus.cancelled,
        )
        .toList();
    if (filtered.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filtered
            .map(
              (b) => Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ActionChip(
                  avatar: Icon(
                    _getStatusIcon(b.status),
                    size: 14,
                    color: _statusColor(theme, b.status),
                  ),
                  label: Text(
                    '${localizedCategory(context.l10n, b.serviceType)}: ${_getStatusLabel(context, b.status)}',
                  ),
                  onPressed: () => onTap(b),
                  backgroundColor: theme.colorScheme.surface.withValues(
                    alpha: 0.9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.2,
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

IconData _getServiceIcon(String serviceType) {
  final normalized = serviceType.toLowerCase();
  if (normalized.contains('plumb')) return Icons.plumbing_rounded;
  if (normalized.contains('electr')) return Icons.electrical_services_rounded;
  if (normalized.contains('carpen')) return Icons.carpenter_rounded;
  if (normalized.contains('hvac')) return Icons.ac_unit_rounded;
  if (normalized.contains('paint')) return Icons.format_paint_rounded;
  if (normalized.contains('clean')) return Icons.cleaning_services_rounded;
  return Icons.build_rounded;
}

Color _statusColor(ThemeData theme, BookingStatus status) {
  switch (status) {
    case BookingStatus.pending:
      return Colors.orange;
    case BookingStatus.accepted:
    case BookingStatus.confirmed:
    case BookingStatus.onWay:
    case BookingStatus.arrived:
    case BookingStatus.started:
      return AppTheme.brand;
    case BookingStatus.completed:
      return Colors.green;
    case BookingStatus.cancelled:
      return theme.colorScheme.error;
  }
}

IconData _getStatusIcon(BookingStatus status) {
  switch (status) {
    case BookingStatus.pending:
      return Icons.hourglass_empty_rounded;
    case BookingStatus.accepted:
      return Icons.person_search_rounded;
    case BookingStatus.confirmed:
      return Icons.handshake_rounded;
    case BookingStatus.onWay:
      return Icons.directions_bike_rounded;
    case BookingStatus.arrived:
      return Icons.location_on_rounded;
    case BookingStatus.started:
      return Icons.build_circle_rounded;
    case BookingStatus.completed:
      return Icons.check_circle_rounded;
    case BookingStatus.cancelled:
      return Icons.cancel_rounded;
  }
}

String _getStatusText(
  BuildContext context,
  BookingStatus status,
  String service,
  BookingModel booking,
) {
  final l10n = context.l10n;
  final localizedService = localizedCategory(l10n, service);
  if (status == BookingStatus.pending) {
    return booking.technicianId != null
        ? l10n.waitingForTech(booking.technicianName ?? l10n.expertDefault)
        : l10n.searchingForService(localizedService);
  }
  switch (status) {
    case BookingStatus.accepted:
      return l10n.bookingStatusAccepted(localizedService);
    case BookingStatus.confirmed:
      return l10n.statusConfirmed;
    case BookingStatus.onWay:
      return l10n.bookingStatusOnWay(localizedService);
    case BookingStatus.arrived:
      return l10n.statusArrived;
    case BookingStatus.started:
      return l10n.workInProgress;
    case BookingStatus.completed:
      return l10n.serviceCompleted;
    default:
      return '';
  }
}

String _getStatusLabel(BuildContext context, BookingStatus status) {
  final l10n = context.l10n;
  switch (status) {
    case BookingStatus.pending:
      return l10n.pending;
    case BookingStatus.accepted:
      return l10n.statusWaitingConfirmation;
    case BookingStatus.confirmed:
      return l10n.statusConfirmed;
    case BookingStatus.onWay:
      return l10n.statusOnWay;
    case BookingStatus.arrived:
      return l10n.statusArrived;
    case BookingStatus.started:
      return l10n.statusStarted;
    case BookingStatus.completed:
      return l10n.statusCompleted;
    case BookingStatus.cancelled:
      return l10n.statusCancelled;
  }
}

void _cancelBooking(BuildContext context, BookingModel booking) async {
  final l10n = context.l10n;
  final confirmed = await ConfirmDialog.show(
    context,
    title: l10n.cancel,
    content: l10n.cancelBookingConfirmation,
    isDestructive: true,
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await context.read<BookingRepository>().updateStatus(
      bookingId: booking.id,
      status: BookingStatus.cancelled,
    );
    if (context.mounted) {
      final loc = context.read<LocationCubit>().state;
      context.read<HomeBloc>().add(
        HomeLoadRequested(lat: loc.lat ?? 0, lng: loc.lng ?? 0),
      );
    }
  } catch (_) {}
}

void _confirmTechnician(BuildContext context, BookingModel booking) async {
  try {
    await context.read<BookingRepository>().updateStatus(
      bookingId: booking.id,
      status: BookingStatus.confirmed,
    );
    if (context.mounted) {
      final loc = context.read<LocationCubit>().state;
      context.read<HomeBloc>().add(
        HomeLoadRequested(
          lat: loc.lat ?? 0,
          lng: loc.lng ?? 0,
          silent: true,
        ),
      );
    }
  } catch (_) {}
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter({
    required this.color,
    this.borderColor = Colors.transparent,
    this.isUpsideDown = false,
  });
  final Color color;
  final Color borderColor;
  final bool isUpsideDown;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = ui.Path();
    if (isUpsideDown) {
      path.moveTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width / 2, size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
    if (borderColor != Colors.transparent) canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
