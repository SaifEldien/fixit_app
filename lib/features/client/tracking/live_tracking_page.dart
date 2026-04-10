import 'package:fixit_app/data/services/payment_service.dart';
import 'package:fixit_app/features/client/technicians/technician_list_bloc.dart';
import 'package:fixit_app/data/models/technician_card.dart';
import 'package:fixit_app/data/repositories/technician_repository.dart';
import 'package:fixit_app/shared/widgets/confirm_dialog.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/data/repositories/user_repository.dart';
import 'package:fixit_app/features/client/tracking/live_tracking_cubit.dart';
import 'package:fixit_app/features/client/review/widgets/review_bottom_sheet.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'dart:ui' as ui;
import 'package:geolocator/geolocator.dart';
import 'package:fixit_app/shared/utils/map_utils.dart';

class LiveTrackingPage extends StatelessWidget {
  const LiveTrackingPage({
    super.key,
    required this.bookingId,
    required this.clientLat,
    required this.clientLng,
    required this.socketService,
    required this.bookingRepository,
    required this.userRepository,
    required this.technicianRepository,
    this.initialBooking,
  });

  final String bookingId;
  final double clientLat;
  final double clientLng;
  final SocketService socketService;
  final BookingRepository bookingRepository;
  final UserRepository userRepository;
  final TechnicianRepository technicianRepository;
  final BookingModel? initialBooking;

  @override
  Widget build(BuildContext context) {
    double effectiveLat = clientLat;
    double effectiveLng = clientLng;
    if ((effectiveLat == 0.0 && effectiveLng == 0.0) && initialBooking?.lat != null && initialBooking?.lng != null) {
      effectiveLat = initialBooking!.lat!;
      effectiveLng = initialBooking!.lng!;
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => LiveTrackingCubit(
            socketService,
            bookingRepository,
            userRepository,
            bookingId: bookingId,
            paymentService: StripePaymentService(bookingRepository),
          )..start(
              initialBooking: initialBooking,
              clientLat: clientLat,
              clientLng: clientLng,
            ),
        ),
        BlocProvider(
          create: (_) => TechnicianListBloc(technicianRepository)
            ..add(TechnicianListLoad(
              lat: effectiveLat,
              lng: effectiveLng,
              initialFilter: const TechnicianListFilter(maxDistanceKm: 1000),
            )),
        ),
      ],
      child: _LiveTrackingView(
        clientLat: effectiveLat,
        clientLng: effectiveLng,
        bookingId: bookingId,
      ),
    );
  }
}

class _LiveTrackingView extends StatefulWidget {
  const _LiveTrackingView({
    required this.clientLat,
    required this.clientLng,
    required this.bookingId,
  });

  final double clientLat;
  final double clientLng;
  final String bookingId;

  @override
  State<_LiveTrackingView> createState() => _LiveTrackingViewState();
}

class _LiveTrackingViewState extends State<_LiveTrackingView> {
  final MapController _mapController = MapController();
  bool _hasFittedCamera = false;
  bool _hasMovedToHome = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l10n.liveTracking),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: BlocBuilder<LiveTrackingCubit, LiveTrackingState>(
        buildWhen: (prev, curr) =>
            prev.status != curr.status ||
            prev.isLoading != curr.isLoading ||
            prev.connected != curr.connected ||
            prev.techLatLng != curr.techLatLng ||
            prev.clientLatLng != curr.clientLatLng ||
            prev.routePoints != curr.routePoints,
        builder: (context, trackingState) {
          final home = (trackingState.clientLatLng != null && (trackingState.clientLatLng!.latitude != 0 || trackingState.clientLatLng!.longitude != 0))
              ? trackingState.clientLatLng!
              : LatLng(
                  widget.clientLat.isFinite ? widget.clientLat : 0.0,
                  widget.clientLng.isFinite ? widget.clientLng : 0.0,
                );

          return BlocBuilder<TechnicianListBloc, TechnicianListState>(
            buildWhen: (prev, curr) => prev.runtimeType != curr.runtimeType || (curr is TechnicianListReady && prev is TechnicianListReady && prev.technicians != curr.technicians),
            builder: (context, techListState) {
              final b = trackingState.booking;
              TechnicianCard? liveTech;

              if (b != null && techListState is TechnicianListReady) {
                try {
                  liveTech = techListState.technicians.firstWhere(
                    (t) => t.id == b.technicianId,
                  );
                } catch (_) {}
              }

              final tech = (trackingState.techLatLng != null && trackingState.techLatLng!.latitude != 0 && trackingState.techLatLng!.longitude != 0)
                  ? trackingState.techLatLng
                  : (liveTech != null && liveTech.lat != null && liveTech.lng != null && (liveTech.lat != 0 || liveTech.lng != 0))
                      ? LatLng(liveTech.lat!, liveTech.lng!)
                      : null;

              return BlocListener<LiveTrackingCubit, LiveTrackingState>(
                listenWhen: (prev, curr) =>
                    prev.techLatLng != curr.techLatLng ||
                    prev.status != curr.status ||
                    prev.clientLatLng != curr.clientLatLng,
                listener: (context, state) {
                  if (state.status == BookingStatus.completed) {
                    final b = state.booking;
                    if (b != null) {
                      ReviewBottomSheet.show(
                        context,
                        technicianId: b.technicianId ?? '',
                        technicianName: b.technicianName ?? 'Technician',
                        technicianImage: b.technicianImage,
                        onReviewSubmitted: () => context.go('/client/home'),
                        bookingId: b.id,
                      ).then((_) {
                        if (context.mounted) {
                          context.go('/client/home');
                        }
                      });
                    } else {
                      context.go('/client/home');
                    }
                  }
                  if (state.status == BookingStatus.cancelled) {
                    context.pop();
                  }

                  final isHomeMeaningful = home.latitude != 0 || home.longitude != 0;
                  if (isHomeMeaningful && !_hasMovedToHome && !_hasFittedCamera) {
                    _hasMovedToHome = true;
                    _mapController.move(home, 15);
                  }

                  final currentTech = (state.techLatLng != null && state.techLatLng!.latitude != 0)
                      ? state.techLatLng
                      : (liveTech != null && liveTech.lat != null && liveTech.lng != null && (liveTech.lat != 0 || liveTech.lng != 0))
                          ? LatLng(liveTech.lat!, liveTech.lng!)
                          : null;

                  if (currentTech != null && !_hasFittedCamera) {
                    final isTechValid = currentTech.latitude.isFinite && currentTech.longitude.isFinite && (currentTech.latitude != 0 || currentTech.longitude != 0);
                    final isHomeValid = home.latitude.isFinite && home.longitude.isFinite && (home.latitude != 0 || home.longitude != 0);

                    if (isTechValid && isHomeValid) {
                      _hasFittedCamera = true;
                      debugPrint('📍 [LiveTracking] Fitting camera: Home($home) -> Tech($currentTech)');

                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!context.mounted) return;

                        try {
                          if (!currentTech.latitude.isFinite || !currentTech.longitude.isFinite || !home.latitude.isFinite || !home.longitude.isFinite) {
                             debugPrint('❌ [LiveTracking] Aborting fitCamera: Non-finite coordinates detected at runtime.');
                             return;
                          }

                          if (currentTech.latitude == home.latitude && currentTech.longitude == home.longitude) {
                            debugPrint('📍 [LiveTracking] Home and Tech are same point, moving instead of fitting.');
                            _mapController.move(home, 15);
                          } else {
                            final points = [home, currentTech];
                            if (state.routePoints.isNotEmpty) {
                              points.addAll(state.routePoints);
                            }
                            _mapController.fitCamera(
                              CameraFit.bounds(
                                bounds: LatLngBounds.fromPoints(points),
                                padding: const EdgeInsets.fromLTRB(80, 150, 80, 450),
                              ),
                            );
                          }
                        } catch (e) {
                          debugPrint('❌ [LiveTracking] Error fitting camera: $e');
                        }
                      });
                    }
                  }
                },
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: home,
                        initialZoom: 15,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: MapConfig.getUrl(context),
                          subdomains: MapConfig.subdomains,
                          userAgentPackageName: MapConfig.userAgent,
                          retinaMode: RetinaMode.isHighDensity(context),
                          tileProvider: CachedTileProvider(userAgent: MapConfig.userAgent),
                        ),
                        if (tech != null &&
                            tech.latitude.isFinite &&
                            tech.longitude.isFinite)
                          trackingState.routePoints.isNotEmpty
                              ? PolylineLayer(
                                  polylines: [
                                    Polyline<Object>(
                                      points: trackingState.routePoints,
                                      color: AppTheme.brand.withValues(alpha: 0.8),
                                      strokeWidth: 6,
                                      borderStrokeWidth: 2,
                                      borderColor: AppTheme.brand.withValues(
                                        alpha: 0.2,
                                      ),
                                      strokeCap: StrokeCap.round,
                                      strokeJoin: StrokeJoin.round,
                                    ),
                                  ],
                                )
                              : PolylineLayer(
                                  polylines: [
                                    Polyline<Object>(
                                      points: [tech, home],
                                      color: AppTheme.brand.withValues(alpha: 0.4),
                                      strokeWidth: 4,
                                      borderStrokeWidth: 1,
                                      borderColor: AppTheme.brand.withValues(
                                        alpha: 0.1,
                                      ),
                                      strokeCap: StrokeCap.round,
                                      strokeJoin: StrokeJoin.round,
                                      pattern: StrokePattern.dashed(
                                        segments: [1, 5],
                                      ),
                                    ),
                                  ],
                                ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: home,
                              width: 80,
                              height: 80,
                              alignment: Alignment.center,
                              child: const _HomeMarker(),
                            ),
                            if (tech != null && tech.latitude.isFinite && tech.longitude.isFinite)
                              Marker(
                                point: tech,
                                width: 80,
                                height: 80,
                                alignment: Alignment.center,
                                child: _CompactTechMarker(
                                  icon: _getServiceIcon(b?.serviceType ?? ''),
                                  isOnline: liveTech?.isOnline ?? trackingState.connected,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    if (trackingState.isLoading && trackingState.booking == null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 40,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 20),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const Row(
                                children: [
                                  LoadingShimmer.rectangular(width: 150, height: 20),
                                  Spacer(),
                                  LoadingShimmer.rectangular(
                                    width: 60,
                                    height: 20,
                                    borderRadius: BorderRadius.all(Radius.circular(12)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              const Divider(height: 1),
                              const SizedBox(height: 24),
                              const Row(
                                children: [
                                  LoadingShimmer.circular(size: 56),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        LoadingShimmer.rectangular(width: 140, height: 18),
                                        SizedBox(height: 8),
                                        LoadingShimmer.rectangular(width: 80, height: 14),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),
                              LoadingShimmer.rectangular(
                                width: double.infinity,
                                height: 50,
                                borderRadius: BorderRadius.all(Radius.circular(16)),
                              ),
                            ],
                          ),
                        ),
                      ),

                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 25,
                              offset: const Offset(0, -5),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),

                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 4,
                                            height: 4,
                                            decoration: BoxDecoration(color: Colors.grey.shade400, shape: BoxShape.circle),
                                          ),
                                          const SizedBox(width: 8),
                            Builder(
                              builder: (context) {
                                double? d = trackingState.distance;
                                if ((d == null || !d.isFinite || d == 0) && tech != null) {
                                  d = Geolocator.distanceBetween(
                                    tech.latitude,
                                    tech.longitude,
                                    home.latitude,
                                    home.longitude,
                                  );
                                }
                                String statusText;
                                if (trackingState.status == BookingStatus.onWay) {
                                  statusText = l10n.bookingStatusOnWay(b?.serviceType ?? '');
                                } else if (trackingState.status == BookingStatus.arrived) {
                                  statusText = l10n.statusArrived.toUpperCase();
                                } else if (trackingState.status == BookingStatus.started) {
                                  statusText = l10n.workInProgress.toUpperCase();
                                } else {
                                  statusText = 'TRACKING EXPERT';
                                }

                                final String distanceText = context.formatDistance(d);
                                final String durationText = trackingState.estimatedDuration != null && trackingState.estimatedDuration! > 0
                                    ? " · ${context.formatDuration(trackingState.estimatedDuration)}"
                                    : "";

                                return Text(
                                  "$statusText | $distanceText$durationText",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.brand,
                                  ),
                                );
                              },
                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: (liveTech?.isOnline ?? trackingState.connected) ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: (liveTech?.isOnline ?? trackingState.connected) ? Colors.green : Colors.orange,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        (liveTech?.isOnline ?? trackingState.connected) ? 'LIVE' : 'SYNCING',
                                        style: TextStyle(
                                          color: (liveTech?.isOnline ?? trackingState.connected) ? Colors.green.shade700 : Colors.orange.shade700,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),
                            const Divider(height: 1),
                            const SizedBox(height: 24),

                            if (b != null)
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: AppTheme.brand.withValues(alpha: 0.1),
                                    backgroundImage: (liveTech?.profileImage ?? b.technicianImage) != null
                                        ? CachedNetworkImageProvider(liveTech?.profileImage ?? b.technicianImage!)
                                        : null,
                                    child: (liveTech?.profileImage ?? b.technicianImage) == null
                                        ? Text((liveTech?.fullName ?? b.technicianName)?[0] ?? 'T', style: const TextStyle(fontWeight: FontWeight.bold))
                                        : null,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          liveTech?.fullName ?? b.technicianName ?? 'Technician',
                                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                                        ),
                                        Text(
                                          b.serviceType,
                                          style: TextStyle(color: AppTheme.brand, fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton.filledTonal(
                                    onPressed: () => context.push('/chat/${widget.bookingId}'),
                                    icon: const Icon(Icons.chat_bubble_rounded),
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppTheme.brand.withValues(alpha: 0.1),
                                      foregroundColor: AppTheme.brand,
                                      padding: const EdgeInsets.all(12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton.filledTonal(
                                    onPressed: () async {
                                      if (b.technicianPhone != null) {
                                        final url = Uri.parse('tel:${b.technicianPhone}');
                                        if (await canLaunchUrl(url)) await launchUrl(url);
                                      }
                                    },
                                    icon: const Icon(Icons.phone_enabled_rounded),
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.green.withValues(alpha: 0.1),
                                      foregroundColor: Colors.green,
                                      padding: const EdgeInsets.all(12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                ],
                              ),

                            if (b != null && b.proofImages.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  l10n.proofImages,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 90,
                                child: ListView.separated(
                                  padding: EdgeInsets.zero,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: b.proofImages.length,
                                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                                  itemBuilder: (context, index) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: CachedNetworkImage(
                                        imageUrl: b.proofImages[index],
                                        width: 120,
                                        height: 90,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const LoadingShimmer.rectangular(width: 120, height: 90),
                                        errorWidget: (context, url, error) => Container(
                                          width: 120,
                                          height: 90,
                                          color: Colors.grey.shade100,
                                          child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],

                            const SizedBox(height: 32),

                            if (b != null && b.paymentMethod != PaymentMethod.cash && b.paymentStatus == PaymentStatus.pending && b.status == BookingStatus.completed)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    onPressed: trackingState.isLoading ? null : () => context.read<LiveTrackingCubit>().initiatePayment(),
                                    icon: trackingState.isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.payment),
                                    label: Text(l10n.payNow),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.brand,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                ),
                              ),

                            if (b != null && b.status != BookingStatus.completed && b.status != BookingStatus.cancelled)
                              SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: () => _showCancelDialog(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red.shade700,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      side: BorderSide(color: Colors.red.withValues(alpha: 0.2)),
                                    ),
                                  ),
                                  child: Text(l10n.cancel, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    Positioned(
                      right: 20,
                      bottom: 380,
                      child: FloatingActionButton(
                        onPressed: () {
                          if (tech != null && tech.latitude != 0 && (tech.latitude != home.latitude || tech.longitude != home.longitude)) {
                            try {
                              final points = [home, tech];
                              if (trackingState.routePoints.isNotEmpty) {
                                points.addAll(trackingState.routePoints);
                              }
                              _mapController.fitCamera(
                                CameraFit.bounds(
                                  bounds: LatLngBounds.fromPoints(points),
                                  padding: const EdgeInsets.fromLTRB(80, 150, 80, 450),
                                ),
                              );
                            } catch (e) {
                              debugPrint('❌ [LiveTracking] FAB fitCamera error: $e');
                              _mapController.move(home, 15);
                            }
                          } else {
                            _mapController.move(home, 15);
                          }
                        },
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.brand,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: AppTheme.brand.withValues(alpha: 0.1), width: 1),
                        ),
                        child: const Icon(Icons.my_location_rounded),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showCancelDialog(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.cancel,
      content: l10n.cancelBookingConfirmation,
      confirmLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      context.read<LiveTrackingCubit>().cancelBooking();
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
}

class _CompactTechMarker extends StatelessWidget {
  const _CompactTechMarker({required this.icon, required this.isOnline});
  final IconData icon;
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
                border: Border.all(color: AppTheme.brand, width: 2),
              ),
              child: Center(
                child: Icon(icon, color: AppTheme.brand, size: 28),
              ),
            ),
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: isOnline ? Colors.green : Colors.grey,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
              ),
            ),
          ],
        ),
        CustomPaint(
          size: const Size(14, 10),
          painter: _TrianglePainter(
            color: AppTheme.brand,
            borderColor: Colors.transparent,
            isUpsideDown: false,
          ),
        ),
      ],
    );
  }
}

class _HomeMarker extends StatelessWidget {
  const _HomeMarker();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ],
              border: Border.all(color: AppTheme.brand, width: 2),
            ),
            child: const Icon(Icons.home_rounded, color: AppTheme.brand, size: 24),
          ),
          CustomPaint(
            size: const Size(12, 8),
            painter: _TrianglePainter(
              color: AppTheme.brand,
              borderColor: Colors.transparent,
              isUpsideDown: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter({required this.color, required this.borderColor, this.isUpsideDown = false});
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
    if (borderColor != Colors.transparent) {
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

