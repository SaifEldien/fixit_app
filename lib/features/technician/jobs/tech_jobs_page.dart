import 'dart:async';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:fixit_app/features/technician/jobs/tech_jobs_cubit.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/error_state.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:fixit_app/shared/widgets/confirm_dialog.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fixit_app/shared/utils/map_utils.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'dart:ui' as ui;

class TechJobsPage extends StatefulWidget {
  const TechJobsPage({super.key, required this.bookingRepository});

  final BookingRepository bookingRepository;

  @override
  State<TechJobsPage> createState() => _TechJobsPageState();
}

class _TechJobsPageState extends State<TechJobsPage> {
  Future<(double, double)?>? _coordsFuture;

  @override
  void initState() {
    super.initState();
    _coordsFuture = _getCoords();
  }

  Future<(double, double)?> _getCoords() async {
    try {
      final pos = await Geolocator.getCurrentPosition();
      return (pos.latitude, pos.longitude);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(double, double)?>(
      future: _coordsFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const _TechJobsShimmer();
        }

        if (snap.hasError || snap.data == null) {
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.jobMap)),
            body: ErrorState(
              message: context.l10n.enableLocation,
              onRetry: () {
                setState(() {
                  _coordsFuture = _getCoords();
                });
              },
            ),
          );
        }

        final coords = snap.data;
        return BlocProvider(
          create: (_) => TechJobsCubit(
            widget.bookingRepository,
            context.read<SocketService>(),
          )..refresh(lat: coords?.$1, lng: coords?.$2),
          child: _TechJobsScaffold(coords: coords),
        );
      },
    );
  }
}

class _TechJobsShimmer extends StatelessWidget {
  const _TechJobsShimmer();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Stack(
        children: [
          LoadingShimmer(width: double.infinity, height: double.infinity),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LoadingShimmer.rectangular(width: 120, height: 28),
                  SizedBox(height: 8),
                  LoadingShimmer.rectangular(width: 180, height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TechJobsScaffold extends StatefulWidget {
  const _TechJobsScaffold({this.coords});
  final (double, double)? coords;

  @override
  State<_TechJobsScaffold> createState() => _TechJobsScaffoldState();
}

class _TechJobsScaffoldState extends State<_TechJobsScaffold>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  Timer? _poll;
  String? _selectedBookingId;
  bool _isFabExpanded = false;
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;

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
    _poll = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      final cubit = context.read<TechJobsCubit>();
      cubit.refresh(
        lat: widget.coords?.$1,
        lng: widget.coords?.$2,
        radius: cubit.state.radius,
        silent: true,
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.coords != null) {
        _updateMapZoom(context.read<TechJobsCubit>().state.radius);
      }
    });
  }

  void _onRadiusChanged(double value) {
    final radius = value.toInt();
    context.read<TechJobsCubit>().updateRadius(
      radius,
      lat: widget.coords?.$1,
      lng: widget.coords?.$2,
    );
    _updateMapZoom(radius);
  }

  void _updateMapZoom(int radius) {
    final cubit = context.read<TechJobsCubit>();
    final lat = cubit.state.lat ?? widget.coords?.$1;
    final lng = cubit.state.lng ?? widget.coords?.$2;
    if (lat == null || lng == null) return;

    final radiusKm = radius.toDouble();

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

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(southWest, northEast),
        padding: const EdgeInsets.all(50),
      ),
    );
  }

  double _getZoomForRadius(int radius) {
    if (radius >= 100) return 8.0;
    if (radius >= 50) return 9.0;
    if (radius >= 25) return 10.0;
    if (radius >= 15) return 11.0;
    if (radius >= 10) return 12.0;
    return 13.0;
  }

  @override
  void dispose() {
    _mapController.dispose();
    _fabController.dispose();
    _poll?.cancel();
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

  void _showRadiusPicker(BuildContext context, TechJobsState state) {
    final l10n = context.l10n;
    double localRadius = state.radius.toDouble();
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
                            _onRadiusChanged(val);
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
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.jobMap,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  l10n.findExpertToday,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color?.withValues(
                      alpha: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          BlocBuilder<TechJobsCubit, TechJobsState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: InkWell(
                  onTap: () => _showRadiusPicker(context, state),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.cardColor.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.brand.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: AppTheme.brand,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.kmShort(state.radius.toString()),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.brand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_isFabExpanded) ...[
            _FabMenuItem(
              animation: _fabAnimation,
              label: l10n.logout,
              icon: Icons.logout_rounded,
              onPressed: () async {
                _toggleFab();
                final confirmed = await ConfirmDialog.show(
                  context,
                  title: l10n.logout,
                  content: l10n.logoutConfirmation,
                  confirmLabel: l10n.logout.toUpperCase(),
                  isDestructive: true,
                );
                if (confirmed == true && context.mounted) {
                  context.read<AuthBloc>().add(const AuthLogoutRequested());
                }
              },
            ),
            const SizedBox(height: 12),
            _FabMenuItem(
              animation: _fabAnimation,
              label: l10n.earningsTitle,
              icon: Icons.payments_rounded,
              onPressed: () {
                _toggleFab();
                context.push('/tech/earnings');
              },
            ),
            const SizedBox(height: 12),
            _FabMenuItem(
              animation: _fabAnimation,
              label: l10n.settings,
              icon: Icons.settings_rounded,
              onPressed: () {
                _toggleFab();
                context.push('/settings');
              },
            ),
            const SizedBox(height: 12),
          ],
          if (widget.coords != null) ...[
            FloatingActionButton.small(
              heroTag: 'center_loc',
              onPressed: () {
                final state = context.read<TechJobsCubit>().state;
                _updateMapZoom(state.radius);
              },
              backgroundColor: theme.cardColor,
              foregroundColor: AppTheme.brand,
              child: const Icon(Icons.my_location_rounded),
            ),
            const SizedBox(height: 12),
          ],
          FloatingActionButton.extended(
            heroTag: 'tech_main_fab',
            onPressed: _toggleFab,
            backgroundColor: AppTheme.brand,
            foregroundColor: Colors.white,
            icon: AnimatedRotation(
              turns: _isFabExpanded ? 0.125 : 0,
              duration: const Duration(milliseconds: 250),
              child: const Icon(Icons.add_rounded, size: 28),
            ),
            label: Text(_isFabExpanded ? l10n.close : l10n.quickActions),
          ),
        ],
      ),
      body: BlocListener<TechJobsCubit, TechJobsState>(
        listenWhen: (prev, curr) {
          final wasActiveRedir = prev.active.any(
            (b) =>
                b.status == BookingStatus.confirmed ||
                b.status == BookingStatus.onWay ||
                b.status == BookingStatus.started,
          );
          final isActiveRedir = curr.active.any(
            (b) =>
                b.status == BookingStatus.confirmed ||
                b.status == BookingStatus.onWay ||
                b.status == BookingStatus.started,
          );

          return (curr.redirectBookingId != null &&
                  prev.redirectBookingId != curr.redirectBookingId) ||
              (!wasActiveRedir && isActiveRedir);
        },
        listener: (context, state) {
          if (state.redirectBookingId != null) {
            final id = state.redirectBookingId!;
            final booking = [
              ...state.active,
              ...state.available,
            ].where((b) => b.id == id).firstOrNull;
            if (booking == null) return;
            context.read<TechJobsCubit>().clearRedirect();
            context.go('/tech/task/$id', extra: booking);
            return;
          }

          final confirmedBooking = state.active
              .where(
                (b) =>
                    b.status == BookingStatus.confirmed ||
                    b.status == BookingStatus.onWay ||
                    b.status == BookingStatus.started,
              )
              .firstOrNull;
          if (confirmedBooking != null) {
            context.go(
              '/tech/task/${confirmedBooking.id}',
              extra: confirmedBooking,
            );
          }
        },
        child: BlocBuilder<TechJobsCubit, TechJobsState>(
          buildWhen: (prev, curr) =>
              prev.loading != curr.loading ||
              prev.tasks != curr.tasks ||
              prev.available != curr.available ||
              prev.radius != curr.radius ||
              (prev.lat != curr.lat || prev.lng != curr.lng) &&
                  (prev.lat != null &&
                      curr.lat != null &&
                      (prev.lat! - curr.lat!).abs() > 0.001),
          builder: (context, state) {
            final activeTasks = state.active;
            final allBookings = [...activeTasks, ...state.available];

            final centerLat = state.lat ?? widget.coords?.$1 ?? 0.0;
            final centerLng = state.lng ?? widget.coords?.$2 ?? 0.0;

            return RepaintBoundary(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: LatLng(centerLat, centerLng),
                      initialZoom: _getZoomForRadius(state.radius),
                      onTap: (_, _) =>
                          setState(() => _selectedBookingId = null),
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
                      CircleLayer(
                        circles: [
                          if (centerLat != 0.0)
                            CircleMarker(
                              point: LatLng(centerLat, centerLng),
                              radius: state.radius * 1000.0,
                              useRadiusInMeter: true,
                              color: AppTheme.brand.withValues(alpha: 0.05),
                              borderColor: AppTheme.brand.withValues(
                                alpha: 0.15,
                              ),
                              borderStrokeWidth: 1,
                            ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          if (centerLat != 0.0)
                            Marker(
                              point: LatLng(centerLat, centerLng),
                              width: 60,
                              height: 60,
                              alignment: Alignment.center,
                              child: const _UserLocationMarker(),
                            ),
                          ...allBookings.map((b) {
                            final isAvailable =
                                b.status == BookingStatus.pending;

                            final markerLat = b.lat;
                            final markerLng = b.lng;

                            if (markerLat == null || markerLng == null) {
                              return null;
                            }

                            final isExpanded = _selectedBookingId == b.id;

                            Color color;
                            switch (b.status) {
                              case BookingStatus.pending:
                                color = Colors.orange;
                                break;
                              case BookingStatus.accepted:
                              case BookingStatus.confirmed:
                              case BookingStatus.onWay:
                              case BookingStatus.arrived:
                              case BookingStatus.started:
                                color = AppTheme.brand;
                                break;
                              case BookingStatus.completed:
                                color = Colors.green;
                                break;
                              case BookingStatus.cancelled:
                                color = Colors.red;
                                break;
                            }

                            final iconData = _getServiceIcon(b.serviceType);

                            return Marker(
                              key: ValueKey('booking_${b.id}'),
                              point: LatLng(markerLat, markerLng),
                              width: isExpanded ? 320 : 60,
                              height: isExpanded ? 540 : 80,
                              alignment: Alignment.topCenter,
                              child: RepaintBoundary(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  layoutBuilder:
                                      (currentChild, previousChildren) {
                                        return Stack(
                                          alignment: Alignment.bottomCenter,
                                          children: [
                                            ...previousChildren,
                                            ?currentChild,
                                          ],
                                        );
                                      },
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutBack,
                                        ),
                                        alignment: Alignment.bottomCenter,
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: isExpanded
                                      ? OverflowBox(
                                          maxWidth: 320,
                                          maxHeight: 540,
                                          alignment: Alignment.bottomCenter,
                                          child: Builder(
                                            builder: (context) {
                                              String? distanceStr;
                                              if (centerLat != 0.0) {
                                                final d =
                                                    Geolocator.distanceBetween(
                                                      centerLat,
                                                      centerLng,
                                                      markerLat,
                                                      markerLng,
                                                    ) /
                                                    1000;
                                                distanceStr = l10n.kmAway(
                                                  d.toStringAsFixed(1),
                                                );
                                              }
                                              return Container(
                                                key: ValueKey(
                                                  'expanded_${b.id}',
                                                ),
                                                constraints:
                                                    const BoxConstraints(
                                                      maxHeight: 540,
                                                      maxWidth: 320,
                                                    ),
                                                child: SingleChildScrollView(
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      _CompactJobCard(
                                                        booking: b,
                                                        isAvailable:
                                                            isAvailable,
                                                        distance: distanceStr,
                                                        onClose: () => setState(
                                                          () =>
                                                              _selectedBookingId =
                                                                  null,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      _CompactMarker(
                                                        icon: iconData,
                                                        color: color,
                                                        imageUrl: b.clientImage,
                                                        isActive: !isAvailable,
                                                        isUpsideDown: false,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        )
                                      : GestureDetector(
                                          key: ValueKey('compact_${b.id}'),
                                          onTap: () => setState(
                                            () => _selectedBookingId = b.id,
                                          ),
                                          child: _CompactMarker(
                                            icon: iconData,
                                            color: color,
                                            imageUrl: b.clientImage,
                                            isActive: !isAvailable,
                                            isUpsideDown: false,
                                          ),
                                        ),
                                ),
                              ),
                            );
                          }).whereType<Marker>(),
                        ],
                      ),
                    ],
                  ),
                  if (state.loading)
                    Positioned(
                      top: 100,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const LoadingShimmer.circular(size: 16),
                                const SizedBox(width: 12),
                                Text(
                                  l10n.refreshingJobs,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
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
}

class _CompactMarker extends StatelessWidget {
  const _CompactMarker({
    required this.icon,
    required this.color,
    this.imageUrl,
    this.isActive = false,
    this.isUpsideDown = false,
  });

  final IconData icon;
  final Color color;
  final String? imageUrl;
  final bool isActive;
  final bool isUpsideDown;

  @override
  Widget build(BuildContext context) {
    if (isUpsideDown) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: const Size(12, 8),
            painter: _TrianglePainter(color: color, isUpsideDown: true),
          ),
          _buildBulb(context),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildBulb(context),
        CustomPaint(
          size: const Size(12, 8),
          painter: _TrianglePainter(color: color, isUpsideDown: false),
        ),
      ],
    );
  }

  Widget _buildBulb(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: isActive ? 0.4 : 0.2),
                blurRadius: isActive ? 12 : 8,
                spreadRadius: isActive ? 4 : 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => _buildFallbackIcon(),
                    errorWidget: (context, url, error) => _buildFallbackIcon(),
                  )
                : _buildFallbackIcon(),
          ),
        ),
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Theme.of(context).cardColor, width: 1.5),
          ),
          child: Icon(icon, color: Colors.white, size: 10),
        ),
      ],
    );
  }

  Widget _buildFallbackIcon() {
    return Container(
      color: Colors.grey.withValues(alpha: 0.1),
      child: Icon(Icons.person, color: Colors.grey[400], size: 24),
    );
  }
}

class _CompactJobCard extends StatefulWidget {
  const _CompactJobCard({
    required this.booking,
    required this.isAvailable,
    this.distance,
    required this.onClose,
  });

  final BookingModel booking;
  final bool isAvailable;
  final String? distance;
  final VoidCallback onClose;

  @override
  State<_CompactJobCard> createState() => _CompactJobCardState();
}

class _CompactJobCardState extends State<_CompactJobCard> {
  late TextEditingController _priceController;
  late TextEditingController _hoursController;
  String? _priceError;
  String? _hoursError;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: (widget.booking.price ?? 0).toStringAsFixed(0),
    );
    _hoursController = TextEditingController(
      text: (widget.booking.estimatedHours ?? 1).toStringAsFixed(0),
    );
  }

  bool _validate() {
    final l10n = context.l10n;
    setState(() {
      final price = double.tryParse(_priceController.text);
      _priceError = (price == null || price <= 0) ? l10n.invalidPrice : null;

      final hours = double.tryParse(_hoursController.text);
      _hoursError = (hours == null || hours <= 0) ? l10n.invalidHours : null;
    });
    return _priceError == null && _hoursError == null;
  }

  @override
  void dispose() {
    _priceController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Container(
      width: 320,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppTheme.brand.withValues(alpha: 0.1),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.booking.serviceType.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppTheme.brand,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.distance != null)
                          Text(
                            widget.distance!,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: widget.onClose,
                    style: IconButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(32, 32),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.dividerColor,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child:
                              widget.booking.clientImage != null &&
                                  widget.booking.clientImage!.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: widget.booking.clientImage!,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, _, error) => Icon(
                                    Icons.person,
                                    size: 18,
                                    color: theme.hintColor,
                                  ),
                                  placeholder: (_, url) =>
                                      const LoadingShimmer.circular(size: 18),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 18,
                                  color: theme.hintColor,
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.booking.clientName ?? l10n.roleClient,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (widget.booking.scheduledAt != null)
                              Text(
                                context.formatDateTime(
                                  widget.booking.scheduledAt!,
                                ),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.grey,
                                  fontSize: 9,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Text(
                    widget.booking.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodyMedium?.color,
                      height: 1.2,
                      fontSize: 11,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  if (widget.booking.images.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 50,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.booking.images.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) => ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: CachedNetworkImage(
                            imageUrl: widget.booking.images[index],
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.image_not_supported,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (widget.isAvailable) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _RoundedInput(
                            label: l10n.price,
                            controller: _priceController,
                            prefix: NumberFormat.simpleCurrency(
                              name: '',
                            ).currencySymbol,
                            error: _priceError != null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _RoundedInput(
                            label: l10n.hours,
                            controller: _hoursController,
                            suffix: ' ${l10n.hours.toLowerCase()}',
                            error: _hoursError != null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton(
                        onPressed: () async {
                          if (!_validate()) return;
                          final cubit = context.read<TechJobsCubit>();
                          final confirmed = await ConfirmDialog.show(
                            context,
                            title: l10n.acceptJob,
                            content: l10n.acceptJobConfirmation,
                            confirmLabel: l10n.confirm.toUpperCase(),
                          );
                          if (confirmed != true || !mounted) return;

                          final price =
                              double.tryParse(_priceController.text) ??
                              widget.booking.price ??
                              0;
                          final hours =
                              double.tryParse(_hoursController.text) ??
                              widget.booking.estimatedHours ??
                              1;
                          cubit.accept(
                            widget.booking.id,
                            price: price,
                            estimatedHours: hours,
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.brand,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          l10n.accept.toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 10,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ] else if (widget.booking.status == BookingStatus.accepted ||
                      widget.booking.status == BookingStatus.confirmed) ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final cubit = context.read<TechJobsCubit>();
                              final confirmed = await ConfirmDialog.show(
                                context,
                                title: l10n.cancel,
                                content: l10n.cancelJobConfirmation,
                                confirmLabel: l10n.confirm.toUpperCase(),
                                isDestructive: true,
                              );
                              if (confirmed != true || !mounted) return;
                              await cubit.cancel(widget.booking.id);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(l10n.cancel.toUpperCase()),
                          ),
                        ),
                        if (widget.booking.status ==
                            BookingStatus.confirmed) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => context
                                  .read<TechJobsCubit>()
                                  .start(widget.booking.id),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.brand,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(l10n.start.toUpperCase()),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: _StatusBadge(status: widget.booking.status),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonalIcon(
                          onPressed: () => context.push(
                            '/tech/task/${widget.booking.id}',
                            extra: widget.booking,
                          ),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                          ),
                          label: Text(
                            l10n.openTask,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.brand.withValues(
                              alpha: 0.1,
                            ),
                            foregroundColor: AppTheme.brand,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Color color;
    IconData icon;
    String label;

    switch (status) {
      case BookingStatus.accepted:
        color = Colors.orange;
        icon = Icons.hourglass_empty_rounded;
        label = l10n.statusWaitingConfirmation;
        break;
      case BookingStatus.confirmed:
        color = AppTheme.brand;
        icon = Icons.check_circle_outline_rounded;
        label = l10n.statusConfirmed;
        break;
      case BookingStatus.onWay:
        color = AppTheme.brand;
        icon = Icons.directions_run_rounded;
        label = l10n.statusOnWay;
        break;
      case BookingStatus.started:
        color = AppTheme.brand;
        icon = Icons.play_arrow_rounded;
        label = "Started";
        break;
      case BookingStatus.completed:
        color = Colors.green;
        icon = Icons.done_all_rounded;
        label = l10n.statusCompleted;
        break;
      case BookingStatus.cancelled:
        color = Colors.red;
        icon = Icons.cancel_outlined;
        label = l10n.statusCancelled;
        break;
      default:
        color = Colors.grey;
        icon = Icons.info_outline_rounded;
        label = status.name;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: color,
                letterSpacing: 0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundedInput extends StatelessWidget {
  const _RoundedInput({
    required this.label,
    required this.controller,
    this.prefix,
    this.suffix,
    this.error = false,
  });

  final String label;
  final TextEditingController controller;
  final String? prefix;
  final String? suffix;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: error ? Colors.red : theme.hintColor,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            prefixText: prefix,
            suffixText: suffix,
            filled: true,
            fillColor: error
                ? Colors.red.withValues(alpha: 0.05)
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: error ? Colors.red : theme.dividerColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: error ? Colors.red : AppTheme.brand,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _JobDetailSheet extends StatefulWidget {
  const _JobDetailSheet({required this.booking});
  final BookingModel booking;

  @override
  State<_JobDetailSheet> createState() => _JobDetailSheetState();
}

class _JobDetailSheetState extends State<_JobDetailSheet> {
  late TextEditingController _priceController;
  late TextEditingController _hoursController;
  String? _priceError;
  String? _hoursError;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: (widget.booking.price ?? 0).toStringAsFixed(0),
    );
    _hoursController = TextEditingController(
      text: (widget.booking.estimatedHours ?? 1).toStringAsFixed(0),
    );
  }

  bool _validate() {
    final l10n = context.l10n;
    setState(() {
      final price = double.tryParse(_priceController.text);
      _priceError = (price == null || price <= 0) ? l10n.invalidPrice : null;

      final hours = double.tryParse(_hoursController.text);
      _hoursError = (hours == null || hours <= 0) ? l10n.invalidHours : null;
    });
    return _priceError == null && _hoursError == null;
  }

  @override
  void dispose() {
    _priceController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isAvailable = widget.booking.status == BookingStatus.pending;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.booking.serviceType,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: widget.booking.status),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  backgroundImage:
                      widget.booking.clientImage != null &&
                          widget.booking.clientImage!.isNotEmpty
                      ? CachedNetworkImageProvider(widget.booking.clientImage!)
                      : null,
                  child:
                      (widget.booking.clientImage == null ||
                          widget.booking.clientImage!.isEmpty)
                      ? Icon(Icons.person, size: 24, color: theme.hintColor)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.booking.clientName ?? l10n.roleClient,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.booking.scheduledAt != null)
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 12,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              context.formatDateTime(
                                widget.booking.scheduledAt!,
                              ),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Text(
              l10n.description,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (widget.booking.images.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.booking.images.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: widget.booking.images[index],
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Icon(Icons.broken_image, color: theme.hintColor),
                      ),
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: AppTheme.brand,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.booking.address,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.booking.lat != null && widget.booking.lng != null)
              SizedBox(
                height: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(
                        widget.booking.lat!,
                        widget.booking.lng!,
                      ),
                      initialZoom: 14,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.none,
                      ),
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
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(
                              widget.booking.lat!,
                              widget.booking.lng!,
                            ),
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.location_on,
                              color: AppTheme.brand,
                              size: 44,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),
            if (isAvailable) ...[
              Row(
                children: [
                  Expanded(
                    child: _RoundedInput(
                      label: l10n.price,
                      controller: _priceController,
                      prefix: NumberFormat.simpleCurrency(
                        name: '',
                      ).currencySymbol,
                      error: _priceError != null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RoundedInput(
                      label: l10n.hours,
                      controller: _hoursController,
                      suffix: ' ${l10n.hours.toLowerCase()}',
                      error: _hoursError != null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    if (!_validate()) return;
                    final cubit = context.read<TechJobsCubit>();
                    final confirmed = await ConfirmDialog.show(
                      context,
                      title: l10n.acceptJob,
                      content: l10n.acceptJobConfirmation,
                      confirmLabel: l10n.confirm.toUpperCase(),
                    );
                    if (confirmed != true || !mounted) return;

                    final price =
                        double.tryParse(_priceController.text) ??
                        widget.booking.price ??
                        0;
                    final hours =
                        double.tryParse(_hoursController.text) ??
                        widget.booking.estimatedHours ??
                        1;

                    await cubit.accept(
                      widget.booking.id,
                      price: price,
                      estimatedHours: hours,
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.brand,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    l10n.acceptJob.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ] else if (widget.booking.status == BookingStatus.accepted ||
                widget.booking.status == BookingStatus.confirmed)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final cubit = context.read<TechJobsCubit>();
                        final confirmed = await ConfirmDialog.show(
                          context,
                          title: l10n.cancel,
                          content: l10n.cancelJobConfirmation,
                          confirmLabel: l10n.confirm.toUpperCase(),
                          isDestructive: true,
                        );
                        if (confirmed != true || !context.mounted) return;

                        await cubit.cancel(widget.booking.id);
                        if (context.mounted) {
                          Navigator.pop(context);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        l10n.cancel.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  if (widget.booking.status == BookingStatus.confirmed) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          context.read<TechJobsCubit>().start(
                            widget.booking.id,
                          );
                          Navigator.pop(context);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.brand,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          l10n.start.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    context.push(
                      '/tech/task/${widget.booking.id}',
                      extra: widget.booking,
                    );
                    Navigator.pop(context);
                  },
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    l10n.openTask.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: const EdgeInsetsDirectional.only(end: 12),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            FloatingActionButton.small(
              heroTag: 'fab_$label',
              onPressed: onPressed,
              backgroundColor: theme.cardColor,
              foregroundColor: AppTheme.brand,
              child: Icon(icon),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserLocationMarker extends StatefulWidget {
  const _UserLocationMarker();

  @override
  State<_UserLocationMarker> createState() => _UserLocationMarkerState();
}

class _UserLocationMarkerState extends State<_UserLocationMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
    _animation = Tween<double>(
      begin: 1.0,
      end: 1.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 40 * _animation.value,
              height: 40 * _animation.value,
              decoration: BoxDecoration(
                color: AppTheme.brand.withValues(
                  alpha: 0.2 * (1.5 - _animation.value),
                ),
                shape: BoxShape.circle,
              ),
            ),
            Container(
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
          ],
        );
      },
    );
  }
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter({required this.color, this.isUpsideDown = false});
  final Color color;
  final bool isUpsideDown;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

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
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
