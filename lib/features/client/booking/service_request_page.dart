import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/models/booking_model.dart';
import 'package:fixit_app/data/repositories/booking_repository.dart';
import 'package:fixit_app/features/client/booking/service_request_cubit.dart';
import 'package:fixit_app/features/location/bloc/location_cubit.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/locale/category_labels.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:fixit_app/shared/utils/map_utils.dart';
import 'package:image_picker/image_picker.dart';

class ServiceRequestPage extends StatelessWidget {
  const ServiceRequestPage({
    super.key,
    required this.bookingRepository,
    this.initialCategory,
  });

  final BookingRepository bookingRepository;
  final String? initialCategory;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ServiceRequestCubit(bookingRepository),
      child: _ServiceRequestView(initialCategory: initialCategory),
    );
  }
}

class _ServiceRequestView extends StatefulWidget {
  const _ServiceRequestView({this.initialCategory});

  final String? initialCategory;

  @override
  State<_ServiceRequestView> createState() => _ServiceRequestViewState();
}

class _ServiceRequestViewState extends State<_ServiceRequestView> {
  final _desc = TextEditingController();
  final _priceController = TextEditingController();
  final _hoursController = TextEditingController();
  LatLng? _pin;
  final _picker = ImagePicker();
  bool _isLoadingLocation = true;
  bool _isInitialized = false;

  static const _categoryKeys = [
    'Plumbing',
    'Electrical',
    'Carpentry',
    'HVAC',
    'Painting',
    'Cleaning',
    'Other',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _initLocationAndState();
      _isInitialized = true;
    }
  }

  Future<void> _initLocationAndState() async {
    final locCubit = context.read<LocationCubit>();
    final locState = locCubit.state;
    LatLng initialPin;
    if (locState.lat != null && locState.lng != null) {
      initialPin = LatLng(locState.lat!, locState.lng!);
    } else {
      initialPin = const LatLng(37.7749, -122.4194);
      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 5),
          ),
        );
        initialPin = LatLng(pos.latitude, pos.longitude);
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _pin = initialPin;
      _isLoadingLocation = false;
    });

    final c = context.read<ServiceRequestCubit>();
    final routerState = GoRouterState.of(context);
    final query = routerState.uri.queryParameters;
    final techId = query['technicianId'];
    final techName = query['techName'];
    final techImage = query['techImage'];
    final priceStr = query['price'];
    final categoryFromQuery = query['category'];

    if (categoryFromQuery != null && categoryFromQuery.isNotEmpty) {
      c.setCategory(categoryFromQuery);
    } else if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      c.setCategory(widget.initialCategory!);
    }

    if (techId != null) {
      c.setTechnician(id: techId, name: techName, image: techImage);
    }

    final p = double.tryParse(priceStr ?? '') ?? 30.0;
    c.setPrice(p);
    _priceController.text = p.toStringAsFixed(0);

    const h = 2.0;
    c.setEstimatedHours(h);
    _hoursController.text = h.toStringAsFixed(0);

    c.setLocation(
      lat: initialPin.latitude,
      lng: initialPin.longitude,
      address: 'Current Location',
    );
  }

  @override
  void dispose() {
    _desc.dispose();
    _priceController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.serviceRequestTitle)),
      body: BlocConsumer<ServiceRequestCubit, ServiceRequestState>(
        buildWhen: (prev, curr) =>
            prev.status != curr.status ||
            prev.message != curr.message ||
            prev.serviceType != curr.serviceType ||
            prev.description != curr.description ||
            prev.price != curr.price ||
            prev.estimatedHours != curr.estimatedHours ||
            prev.technicianId != curr.technicianId ||
            prev.imagePaths != curr.imagePaths,
        listener: (context, state) {
          if (state.status == ServiceRequestStatus.success && state.booking != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.requestSubmitted)),
            );
            context.go('/client/home');
          }
          if (state.message != null && state.status == ServiceRequestStatus.failure) {
            final msg = state.message == kServiceRequestPickLocationMessage
                ? l10n.pickLocationFirst
                : state.message!;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
          }
        },
        builder: (context, state) {
          if (_isLoadingLocation || _pin == null) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const LoadingShimmer.rectangular(width: 150, height: 20),
                const SizedBox(height: 12),
                const LoadingShimmer.rectangular(width: double.infinity, height: 180, borderRadius: BorderRadius.all(Radius.circular(16))),
                const SizedBox(height: 24),
                const LoadingShimmer.rectangular(width: 150, height: 20),
                const SizedBox(height: 12),
                Row(
                  children: List.generate(
                    3,
                    (index) => const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: LoadingShimmer.rectangular(width: 100, height: 40, borderRadius: BorderRadius.all(Radius.circular(20))),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const LoadingShimmer.rectangular(width: 150, height: 20),
                const SizedBox(height: 12),
                const LoadingShimmer.rectangular(width: double.infinity, height: 100, borderRadius: BorderRadius.all(Radius.circular(16))),
              ],
            );
          }
          final pin = _pin!;
          final locState = context.watch<LocationCubit>().state;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.jobLocation, style: Theme.of(context).textTheme.titleMedium),
                  TextButton.icon(
                    onPressed: _initLocationAndState,
                    icon: const Icon(Icons.my_location, size: 16),
                    label: Text(l10n.useCurrent),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 250,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.brand.withValues(alpha: 0.2), width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: pin,
                        initialZoom: 15,
                        onTap: (tapPos, ll) {
                          setState(() => _pin = ll);
                          context.read<ServiceRequestCubit>().setLocation(
                                lat: ll.latitude,
                                lng: ll.longitude,
                                address: 'Custom Point',
                              );
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: MapConfig.getUrl(context),
                          subdomains: MapConfig.subdomains,
                          userAgentPackageName: MapConfig.userAgent,
                          retinaMode: RetinaMode.isHighDensity(context),
                          tileProvider: CachedTileProvider(userAgent: MapConfig.userAgent),
                        ),
                        MarkerLayer(
                          markers: [
                            if (locState.lat != null && locState.lng != null)
                              Marker(
                                point: LatLng(locState.lat!, locState.lng!),
                                width: 60,
                                height: 60,
                                alignment: Alignment.center,
                                child: const RepaintBoundary(child: _UserLocationMarker()),
                              ),
                            Marker(
                              point: pin,
                              width: 120,
                              height: 120,
                              alignment: Alignment.center,
                              child: RepaintBoundary(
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
                                            color: Colors.black.withValues(alpha: 0.15),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          )
                                        ],
                                        border: Border.all(color: AppTheme.brand, width: 2),
                                      ),
                                      child: const Icon(Icons.location_on, color: AppTheme.brand, size: 28),
                                    ),
                                    CustomPaint(
                                      size: const Size(14, 10),
                                      painter: _TrianglePainter(
                                        color: AppTheme.brand,
                                        isUpsideDown: false,
                                      ),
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
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.tapMapHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Text(l10n.category, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              if (state.technicianId != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.brand.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.brand.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: state.technicianImage != null
                            ? CachedNetworkImageProvider(state.technicianImage!)
                            : null,
                        child: state.technicianImage == null
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.technicianName ?? l10n.roleTechnician,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              localizedCategory(l10n, state.serviceType),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.lock_outline, size: 16, color: Colors.grey),
                    ],
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: (_categoryKeys.contains(state.serviceType))
                      ? state.serviceType
                      : (state.serviceType.isEmpty ? null : 'Other'),
                  hint: Text(l10n.selectCategory),
                  decoration: InputDecoration(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16)),
                    errorText: state.status == ServiceRequestStatus.failure &&
                            state.serviceType.isEmpty
                        ? l10n.categoryRequired
                        : null,
                  ),
                  items: _categoryKeys.map((c) {
                    return DropdownMenuItem<String>(
                      value: c,
                      child: Text(localizedCategory(l10n, c)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      context.read<ServiceRequestCubit>().setCategory(val);
                    }
                  },
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _desc,
                minLines: 3,
                maxLines: 6,
                onChanged: context.read<ServiceRequestCubit>().setDescription,
                decoration: InputDecoration(
                  labelText: l10n.describeProblem,
                  hintText: l10n.reviewCommentHint,
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      readOnly: state.technicianId != null,
                      onChanged: (v) {
                        final p = double.tryParse(v) ?? 0;
                        context.read<ServiceRequestCubit>().setPrice(p);
                      },
                      decoration: InputDecoration(
                        labelText: l10n.pricePerHourLabel,
                        prefixIcon: const Icon(Icons.attach_money),
                        suffixText: '/ hr',
                        filled: state.technicianId != null,
                        fillColor: state.technicianId != null ? Colors.grey.withValues(alpha: 0.1) : null,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _hoursController,
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        final p = double.tryParse(v) ?? 1;
                        context.read<ServiceRequestCubit>().setEstimatedHours(p);
                      },
                      decoration: InputDecoration(
                        labelText: l10n.estDuration,
                        prefixIcon: const Icon(Icons.timer_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ),
              if (state.price > 0) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    l10n.totalEstimate((state.price * state.estimatedHours).toStringAsFixed(0)),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppTheme.brand,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  final x = await _picker.pickImage(source: ImageSource.gallery);
                  if (!context.mounted) return;
                  if (x != null) {
                    final paths = [...state.imagePaths, x.path];
                    context.read<ServiceRequestCubit>().setImages(paths);
                  }
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.addPhotoOptional),
              ),
              if (state.imagePaths.isNotEmpty) ...[
                Text(l10n.imagesAttached(state.imagePaths.length)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 80,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.imagePaths.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final path = state.imagePaths[index];
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(path),
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () {
                                final newList = List<String>.from(state.imagePaths)..removeAt(index);
                                context.read<ServiceRequestCubit>().setImages(newList);
                              },
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 16, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(l10n.paymentMethod, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Text(l10n.cash),
                      selected: state.paymentMethod == PaymentMethod.cash,
                      onSelected: (selected) {
                        if (selected) {
                          context.read<ServiceRequestCubit>().setPaymentMethod(PaymentMethod.cash);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: Text(l10n.card),
                      selected: state.paymentMethod == PaymentMethod.card,
                      onSelected: (selected) {
                        if (selected) {
                          context.read<ServiceRequestCubit>().setPaymentMethod(PaymentMethod.card);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: state.status == ServiceRequestStatus.submitting
                    ? null
                    : () {
                        context.read<ServiceRequestCubit>().setLocation(
                              lat: pin.latitude,
                              lng: pin.longitude,
                              address: state.address.isEmpty
                                  ? 'Lat ${pin.latitude.toStringAsFixed(5)}, Lng ${pin.longitude.toStringAsFixed(5)}'
                                  : state.address,
                            );
                        context.read<ServiceRequestCubit>().submit();
                      },
                child: state.status == ServiceRequestStatus.submitting
                    ? const LoadingShimmer.circular(size: 22)
                    : Text(l10n.submitRequest),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UserLocationMarker extends StatefulWidget {
  const _UserLocationMarker();

  @override
  State<_UserLocationMarker> createState() => _UserLocationMarkerState();
}

class _UserLocationMarkerState extends State<_UserLocationMarker> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
    _animation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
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
                color: AppTheme.brand.withValues(alpha: 0.2 * (1.5 - _animation.value)),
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
                  )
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

