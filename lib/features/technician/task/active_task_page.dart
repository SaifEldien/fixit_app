import 'dart:io';

import 'package:fixit_app/core/network/socket_service.dart';
import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/data/repositories/user_repository.dart';
import 'package:fixit_app/features/auth/bloc/auth_bloc.dart';
import 'package:fixit_app/features/technician/task/active_task_cubit.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/widgets/confirm_dialog.dart';
import 'package:fixit_app/shared/widgets/error_state.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:fixit_app/shared/utils/map_utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ActiveTaskPage extends StatelessWidget {
  const ActiveTaskPage({
    super.key,
    required this.bookingId,
    required this.bookingRepository,
    required this.socketService,
    required this.userRepository,
    this.initialBooking,
  });

  final String bookingId;
  final BookingRepository bookingRepository;
  final SocketService socketService;
  final UserRepository userRepository;
  final BookingModel? initialBooking;

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final userId = authState is AuthAuthenticated ? authState.user.id : '';

    return BlocProvider(
      create: (_) => ActiveTaskCubit(
        bookingRepository,
        socketService,
        userRepository,
        bookingId: bookingId,
        userId: userId,
        initialBooking: initialBooking,
      )..load(),
      child: const _ActiveTaskView(),
    );
  }
}

class _ActiveTaskView extends StatefulWidget {
  const _ActiveTaskView();

  @override
  State<_ActiveTaskView> createState() => _ActiveTaskViewState();
}

class _ActiveTaskViewState extends State<_ActiveTaskView> {
  final List<XFile> _proofImages = [];
  final ImagePicker _picker = ImagePicker();
  final MapController _mapController = MapController();

  Future<void> _openMaps(BookingModel? b) async {
    if (b?.lat == null || b?.lng == null) return;
    final uri = Uri.parse(
      'https://www.openstreetmap.org/directions?engine=fossgis_osrm_car&route=;${b!.lat}%2C${b.lng}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _pickProofImage() async {
    final images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _proofImages.addAll(images);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ActiveTaskCubit, ActiveTaskState>(
      buildWhen: (previous, current) =>
          previous.booking?.status != current.booking?.status ||
          previous.isLoading != current.isLoading ||
          previous.message != current.message ||
          previous.ticking != current.ticking ||
          previous.currentLat != current.currentLat ||
          previous.currentLng != current.currentLng ||
          previous.routePoints != current.routePoints ||
          previous.distanceToDestination != current.distanceToDestination,
      builder: (context, state) {
        final b = state.booking;

        if (b != null &&
            (b.status == BookingStatus.cancelled ||
                b.status == BookingStatus.pending)) {
          return Scaffold(
            appBar: AppBar(),
            body: ErrorState(
              retryLabel: b.status == BookingStatus.cancelled
                  ? l10n.bookingCancelled
                  : l10n.bookingNoLongerActive,
              message: b.status == BookingStatus.cancelled
                  ? l10n.bookingCancelledByClient
                  : l10n.bookingMovedBackToPending,
              onRetry: () => context.go('/tech/jobs'),
            ),
          );
        }

        if (b == null && state.message == null) {
          return Scaffold(
            body: Stack(
              children: [
                const LoadingShimmer.rectangular(
                  width: double.infinity,
                  height: double.infinity,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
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
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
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
                                  LoadingShimmer.rectangular(
                                    width: 140,
                                    height: 18,
                                  ),
                                  SizedBox(height: 8),
                                  LoadingShimmer.rectangular(
                                    width: 80,
                                    height: 14,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        const LoadingShimmer.rectangular(
                          width: double.infinity,
                          height: 50,
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        if (b == null) {
          return Scaffold(
            appBar: AppBar(),
            body: ErrorState(
              message: state.message ?? l10n.bookingNotFound,
              onRetry: () => context.read<ActiveTaskCubit>().load(),
            ),
          );
        }

        final clientLatLng = (b.lat != null && b.lng != null)
            ? LatLng(b.lat!, b.lng!)
            : null;
        final techLatLng =
            (state.currentLat != null && state.currentLng != null)
            ? LatLng(state.currentLat!, state.currentLng!)
            : null;

        final isTransit =
            b.status == BookingStatus.onWay ||
            b.status == BookingStatus.arrived ||
            b.status == BookingStatus.started;
        final isStarted = b.status == BookingStatus.started;
        final isLocked = isTransit || isStarted;

        return PopScope(
          canPop: !isLocked,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
          },
          child: Builder(
            builder: (context) {
              if (isTransit) {
                return _buildNavigationMode(
                  context,
                  state,
                  b,
                  techLatLng,
                  clientLatLng,
                );
              }

              return Scaffold(
                appBar: AppBar(
                  title: Text(l10n.activeTaskTitle),
                  leading: isLocked ? const SizedBox.shrink() : null,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      onPressed: () => context.push('/chat/${b.id}'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => context.push('/settings'),
                    ),
                  ],
                ),
                body: Column(
                  children: [
                    Expanded(
                      flex: 3,
                      child: RepaintBoundary(
                        child: Stack(
                          children: [
                            FlutterMap(
                              mapController: _mapController,
                              options: MapOptions(
                                initialCenter:
                                    clientLatLng ?? const LatLng(0, 0),
                                initialZoom: 13,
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
                                    if (clientLatLng != null)
                                      Marker(
                                        point: clientLatLng,
                                        width: 120,
                                        height: 120,
                                        alignment: Alignment.center,
                                        child: const _ClientMarker(
                                          color: Colors.red,
                                        ),
                                      ),
                                    if (techLatLng != null)
                                      Marker(
                                        point: techLatLng,
                                        width: 40,
                                        height: 40,
                                        alignment: Alignment.center,
                                        child: const _TechMarker(),
                                      ),
                                  ],
                                ),
                                if (clientLatLng != null &&
                                    techLatLng != null) ...[
                                  if (state.routePoints.isNotEmpty)
                                    PolylineLayer(
                                      polylines: [
                                        Polyline<Object>(
                                          points: state.routePoints,
                                          color: AppTheme.brand,
                                          strokeWidth: 5,
                                        ),
                                      ],
                                    )
                                  else
                                    PolylineLayer(
                                      polylines: [
                                        Polyline<Object>(
                                          points: [techLatLng, clientLatLng],
                                          color: AppTheme.brand.withValues(
                                            alpha: 0.5,
                                          ),
                                          strokeWidth: 4,
                                          pattern: StrokePattern.dashed(
                                            segments: [1, 5],
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ],
                            ),
                            Positioned(
                              bottom: 16,
                              right: 16,
                              child: FloatingActionButton.small(
                                heroTag: 'recenter',
                                onPressed: () {
                                  if (techLatLng != null &&
                                      clientLatLng != null) {
                                    final points = [techLatLng, clientLatLng];
                                    if (state.routePoints.isNotEmpty) {
                                      points.addAll(state.routePoints);
                                    }
                                    _mapController.fitCamera(
                                      CameraFit.bounds(
                                        bounds: LatLngBounds.fromPoints(points),
                                        padding: const EdgeInsets.all(70),
                                      ),
                                    );
                                  } else if (techLatLng != null) {
                                    _mapController.move(techLatLng, 15);
                                  } else if (clientLatLng != null) {
                                    _mapController.move(clientLatLng, 15);
                                  }
                                },
                                backgroundColor: Colors.white,
                                foregroundColor: AppTheme.brand,
                                child: const Icon(Icons.my_location),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Expanded(
                      flex: 4,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b.serviceType,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        b.address,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                if (b.price != null)
                                  Text(
                                    context.formatPrice(b.price),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(b.description),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Chip(
                                  label: Text(
                                    l10n.statusLabel(
                                      b.status == BookingStatus.arrived
                                          ? l10n.statusArrived
                                          : bookingStatusToApi(b.status),
                                    ),
                                  ),
                                  backgroundColor: AppTheme.brand.withValues(
                                    alpha: 0.1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  side: BorderSide.none,
                                ),
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: () => _openMaps(b),
                                  icon: const Icon(Icons.map_outlined),
                                  label: Text(l10n.externalMaps),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            if (b.status == BookingStatus.accepted ||
                                b.status == BookingStatus.confirmed) ...[
                              const SizedBox(height: 8),
                              if (b.status == BookingStatus.accepted) ...[
                                Text(
                                  l10n.waitingForTech(
                                    b.clientName ?? l10n.roleClient,
                                  ),
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.waitClientConfirmation,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 16),
                              OutlinedButton(
                                onPressed: state.isLoading
                                    ? null
                                    : () => _confirmCancel(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(l10n.cancel.toUpperCase()),
                              ),
                            ],
                            if (b.status == BookingStatus.started) ...[
                              Text(
                                l10n.workInProgress,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (b.proofImages.isNotEmpty) ...[
                                Text(
                                  l10n.proofImages,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 80,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: b.proofImages.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (context, index) {
                                      return ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: CachedNetworkImage(
                                          imageUrl: b.proofImages[index],
                                          width: 80,
                                          height: 80,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              const LoadingShimmer.rectangular(
                                            width: 80,
                                            height: 80,
                                          ),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.error),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (_proofImages.isNotEmpty) ...[
                                Text(
                                  l10n.newProofImages,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 80,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _proofImages.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (context, index) {
                                      return Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                            child: Image.file(
                                              File(_proofImages[index].path),
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          Positioned(
                                            top: 2,
                                            right: 2,
                                            child: GestureDetector(
                                              onTap: () => setState(
                                                () => _proofImages.removeAt(
                                                  index,
                                                ),
                                              ),
                                              child: Container(
                                                decoration: const BoxDecoration(
                                                  color: Colors.black54,
                                                  shape: BoxShape.circle,
                                                ),
                                                padding: const EdgeInsets.all(
                                                  2,
                                                ),
                                                child: const Icon(
                                                  Icons.close,
                                                  size: 14,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              OutlinedButton.icon(
                                onPressed: _pickProofImage,
                                icon: const Icon(Icons.camera_alt_outlined),
                                label: Text(l10n.addProofImages),
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: state.isLoading
                                    ? null
                                    : () async {
                                        final cubit = context
                                            .read<ActiveTaskCubit>();
                                        final success = await cubit.finishWork(
                                          proofImages: _proofImages
                                              .map((e) => e.path)
                                              .toList(),
                                        );
                                        if (success && context.mounted) {
                                          context.go('/tech/jobs');
                                        }
                                      },
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppTheme.brand,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: state.isLoading
                                    ? const LoadingShimmer.circular(size: 24)
                                    : Text(l10n.finishWork.toUpperCase()),
                              ),
                            ],
                            if (state.ticking) ...[
                              const Divider(height: 32),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const LoadingShimmer.circular(size: 12),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.onTheWayGps,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                          color: AppTheme.brand,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildNavigationMode(
    BuildContext context,
    ActiveTaskState state,
    BookingModel b,
    LatLng? techLatLng,
    LatLng? clientLatLng,
  ) {
    final l10n = context.l10n;

    return Scaffold(
      body: Stack(
        children: [
          RepaintBoundary(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: techLatLng ?? clientLatLng ?? const LatLng(0, 0),
                initialZoom: 16,
                onMapReady: () {
                  if (techLatLng != null && clientLatLng != null) {
                    _mapController.fitCamera(
                      CameraFit.bounds(
                        bounds: LatLngBounds.fromPoints([
                          techLatLng,
                          clientLatLng,
                        ]),
                        padding: const EdgeInsets.only(
                          top: 150,
                          bottom: 250,
                          left: 50,
                          right: 50,
                        ),
                      ),
                    );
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
                if (clientLatLng != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: clientLatLng,
                        width: 120,
                        height: 120,
                        alignment: Alignment.center,
                        child: const _ClientMarker(
                          color: Colors.red,
                          isLarge: true,
                        ),
                      ),
                      if (techLatLng != null)
                        Marker(
                          point: techLatLng,
                          width: 50,
                          height: 50,
                          alignment: Alignment.center,
                          child: const _TechMarker(isLarge: true),
                        ),
                    ],
                  ),
                if (clientLatLng != null && techLatLng != null)
                  PolylineLayer(
                    polylines: [
                      Polyline<Object>(
                        points: state.routePoints.isNotEmpty
                            ? state.routePoints
                            : [techLatLng, clientLatLng],
                        color: AppTheme.brand.withValues(alpha: 0.8),
                        strokeWidth: 8,
                        borderStrokeWidth: 2,
                        borderColor: AppTheme.brandDark,
                      ),
                    ],
                  ),
              ],
            ),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: b.status == BookingStatus.started
                        ? [Colors.orange.shade800, Colors.orange.shade600]
                        : [AppTheme.brandDark, AppTheme.brand],
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      b.status == BookingStatus.started
                          ? Icons.home_repair_service
                          : (b.status == BookingStatus.arrived
                                ? Icons.person_pin_circle_rounded
                                : Icons.turn_right),
                      color: Colors.white,
                      size: 40,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.status == BookingStatus.started
                                ? l10n.workInProgress.toUpperCase()
                                : (b.status == BookingStatus.arrived
                                      ? l10n.atDestination.toUpperCase()
                                      : l10n.onTheWayGps),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            b.address,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (state.distanceToDestination != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                '${context.formatDistance(state.distanceToDestination)} · ${context.formatDuration(state.estimatedDuration)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 240,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'nav_external',
                  onPressed: () => _openMaps(b),
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.brand,
                  child: const Icon(Icons.map_outlined),
                ),
                const SizedBox(height: 12),
                FloatingActionButton.small(
                  heroTag: 'nav_recenter',
                  onPressed: () {
                    if (techLatLng != null && clientLatLng != null) {
                      final points = [techLatLng, clientLatLng];
                      if (state.routePoints.isNotEmpty) {
                        points.addAll(state.routePoints);
                      }
                      _mapController.fitCamera(
                        CameraFit.bounds(
                          bounds: LatLngBounds.fromPoints(points),
                          padding: const EdgeInsets.only(
                            top: 150,
                            bottom: 250,
                            left: 50,
                            right: 50,
                          ),
                        ),
                      );
                    }
                  },
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.brand,
                  child: const Icon(Icons.center_focus_strong),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                        backgroundImage: b.clientImage != null
                            ? NetworkImage(b.clientImage!)
                            : null,
                        child: b.clientImage == null
                            ? const Icon(Icons.person, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.clientName ?? l10n.roleClient,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              b.serviceType,
                              style: const TextStyle(
                                color: AppTheme.brand,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => context.push('/chat/${b.id}'),
                        icon: const Icon(Icons.chat_bubble_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.brand.withValues(
                            alpha: 0.1,
                          ),
                          foregroundColor: AppTheme.brand,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: () async {
                          if (b.clientPhone != null) {
                            final url = Uri.parse('tel:${b.clientPhone}');
                            if (await canLaunchUrl(url)) await launchUrl(url);
                          }
                        },
                        icon: const Icon(Icons.phone_enabled_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.green.withValues(alpha: 0.1),
                          foregroundColor: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  if (b.status == BookingStatus.started) ...[
                    const SizedBox(height: 16),
                    if (b.proofImages.isNotEmpty) ...[
                      SizedBox(
                        height: 90,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: b.proofImages.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: CachedNetworkImage(
                                imageUrl: b.proofImages[index],
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    const LoadingShimmer.rectangular(
                                  width: 90,
                                  height: 90,
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_proofImages.isNotEmpty) ...[
                      SizedBox(
                        height: 90,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _proofImages.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.file(
                                    File(_proofImages[index].path),
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _proofImages.removeAt(index),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.5),
                                        shape: BoxShape.circle,
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: const Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    OutlinedButton.icon(
                      onPressed: _pickProofImage,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: Text(l10n.addProofImages),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child:
                        (b.status == BookingStatus.onWay ||
                            b.status == BookingStatus.arrived)
                        ? (b.status == BookingStatus.arrived ||
                                  (state.distanceToDestination != null &&
                                      state.distanceToDestination! < 100)
                              ? FilledButton.icon(
                                  icon: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 28,
                                  ),
                                  onPressed: state.isLoading
                                      ? null
                                      : () {
                                          context
                                              .read<ActiveTaskCubit>()
                                              .startWork();
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.brand,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 2,
                                    shadowColor: AppTheme.brand.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                  label: state.isLoading
                                      ? const LoadingShimmer.circular(size: 24)
                                      : Text(
                                          l10n.startWork.toUpperCase(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 18,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                )
                              : Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.brand.withValues(
                                      alpha: 0.05,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppTheme.brand.withValues(
                                        alpha: 0.1,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppTheme.brand.withValues(
                                          alpha: 0.1,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.directions_car_rounded,
                                        color: AppTheme.brand,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n.drivingToClient,
                                            style: TextStyle(
                                              color: AppTheme.brand
                                                  .withValues(alpha: 0.7),
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          Text(
                                            state.distanceToDestination !=
                                                    null
                                                ? '${context.formatDistance(state.distanceToDestination)} · ${context.formatDuration(state.estimatedDuration)}'
                                                : l10n.calculatingRoute,
                                            style: const TextStyle(
                                              color: AppTheme.brand,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (state.isLoading)
                                      const LoadingShimmer.circular(size: 24),
                                  ],
                                ),
                                ))
                        : (b.status == BookingStatus.started
                              ? FilledButton.icon(
                                  icon: const Icon(
                                    Icons.check_circle_rounded,
                                    size: 24,
                                  ),
                                  onPressed: state.isLoading
                                      ? null
                                      : () async {
                                          final cubit = context
                                              .read<ActiveTaskCubit>();
                                          final success = await cubit
                                              .finishWork(
                                                proofImages: _proofImages
                                                    .map((e) => e.path)
                                                    .toList(),
                                              );
                                          if (success && context.mounted) {
                                            context.go('/tech/jobs');
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.brand,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 2,
                                    shadowColor: AppTheme.brand.withValues(
                                      alpha: 0.4,
                                    ),
                                  ),
                                  label: state.isLoading
                                      ? const LoadingShimmer.circular(size: 24)
                                      : Text(
                                          l10n.finishWork.toUpperCase(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 18,
                                            letterSpacing: 1.2,
                                          ),
                                        ),
                                )
                              : (b.status == BookingStatus.confirmed
                                    ? FilledButton.icon(
                                        icon: const Icon(
                                          Icons.navigation_rounded,
                                        ),
                                        onPressed: state.isLoading
                                            ? null
                                            : () => context
                                                  .read<ActiveTaskCubit>()
                                                  .onTheWay(),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: AppTheme.brand,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          elevation: 2,
                                        ),
                                        label: state.isLoading
                                            ? const LoadingShimmer.circular(
                                                size: 24,
                                              )
                                            : Text(
                                                l10n.onTheWay.toUpperCase(),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 16,
                                                  letterSpacing: 1.2,
                                                ),
                                              ),
                                      )
                                    : const SizedBox.shrink())),
                  ),
                  if (b.status != BookingStatus.started) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red, width: 1.5),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          backgroundColor: Colors.red.withValues(alpha: 0.05),
                        ),
                        onPressed: state.isLoading
                            ? null
                            : () => _confirmCancel(context),
                        child: state.isLoading
                            ? const LoadingShimmer.circular(size: 20)
                            : Text(
                                l10n.cancel.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<ActiveTaskCubit>();
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.cancel,
      content: l10n.cancelTaskConfirmation,
      confirmLabel: l10n.yesCancel.toUpperCase(),
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      await cubit.cancelTask();
      if (context.mounted) {
        context.go('/tech/jobs');
      }
    }
  }
}

class _ClientMarker extends StatelessWidget {
  const _ClientMarker({required this.color, this.isLarge = false});
  final Color color;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isLarge ? 50 : 40,
            height: isLarge ? 50 : 40,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: isLarge ? 0.3 : 0.15),
                  blurRadius: isLarge ? 10 : 8,
                  offset: isLarge ? Offset.zero : const Offset(0, 4),
                  spreadRadius: isLarge ? 2 : 0,
                ),
              ],
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(
              Icons.location_on,
              color: color,
              size: isLarge ? 32 : 24,
            ),
          ),
          CustomPaint(
            size: const Size(14, 10),
            painter: _TrianglePainter(
              color: color,
              borderColor: Colors.transparent,
              isUpsideDown: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _TechMarker extends StatelessWidget {
  const _TechMarker({this.isLarge = false});
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Icon(
        Icons.navigation,
        color: AppTheme.brand,
        size: isLarge ? 45 : 30,
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter({
    required this.color,
    required this.borderColor,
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
    if (borderColor != Colors.transparent) {
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

