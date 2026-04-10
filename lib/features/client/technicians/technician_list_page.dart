import 'package:fixit_app/features/location/bloc/location_cubit.dart';
import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/repositories/technician_repository.dart';
import 'package:fixit_app/features/client/technicians/technician_list_bloc.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/locale/category_labels.dart';
import 'package:fixit_app/shared/widgets/empty_state.dart';
import 'package:fixit_app/shared/widgets/error_state.dart';
import 'package:fixit_app/shared/widgets/technician_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TechnicianListPage extends StatelessWidget {
  const TechnicianListPage({super.key, required this.repository, this.initialCategory});

  final TechnicianRepository repository;
  final String? initialCategory;

  @override
  Widget build(BuildContext context) {
    final locState = context.read<LocationCubit>().state;
    final lat = locState.lat ?? 0;
    final lng = locState.lng ?? 0;

    return BlocProvider(
      create: (_) => TechnicianListBloc(repository)
        ..add(TechnicianListLoad(
          lat: lat,
          lng: lng,
          initialFilter: TechnicianListFilter(
            category: initialCategory,
            maxDistanceKm: 25,
          ),
        )),
      child: const _TechnicianListView(),
    );
  }
}

class _TechnicianListView extends StatelessWidget {
  const _TechnicianListView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.techniciansTitle),
      ),
      body: const Column(
        children: [
          _FilterSection(),
          Expanded(
            child: RepaintBoundary(
              child: _TechnicianListResults(),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection();

  static const _categories = [
    ('Plumbing', Icons.plumbing_rounded),
    ('Electrical', Icons.electrical_services_rounded),
    ('Carpentry', Icons.carpenter_rounded),
    ('HVAC', Icons.ac_unit_rounded),
    ('Painting', Icons.format_paint_rounded),
    ('Cleaning', Icons.cleaning_services_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<TechnicianListBloc, TechnicianListState>(
      buildWhen: (p, c) => (p is TechnicianListReady && c is TechnicianListReady && p.filter != c.filter) || (p is! TechnicianListReady && c is TechnicianListReady),
      builder: (context, state) {
        final filter = state is TechnicianListReady ? state.filter : const TechnicianListFilter();

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All',
                      icon: Icons.grid_view_rounded,
                      isSelected: filter.category == null,
                      onTap: () => _updateFilter(context, filter.copyWith(category: null)),
                    ),
                    ..._categories.map((cat) {
                      final isSelected = filter.category == cat.$1;
                      return Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: _FilterChip(
                          label: localizedSpecialization(l10n, cat.$1),
                          icon: cat.$2,
                          isSelected: isSelected,
                          onTap: () => _updateFilter(context, filter.copyWith(category: isSelected ? null : cat.$1)),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _RadiusSelector(currentDist: filter.maxDistanceKm, filter: filter),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: _SortSelector(currentSort: filter.sort, filter: filter),
                  ),
                  const SizedBox(width: 8),
                  _OnlineToggle(isOnlineOnly: filter.isOnlineOnly, filter: filter),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _updateFilter(BuildContext context, TechnicianListFilter filter) {
    context.read<TechnicianListBloc>().add(TechnicianListFilterChanged(filter));
  }
}

class _RadiusSelector extends StatelessWidget {
  const _RadiusSelector({required this.currentDist, required this.filter});
  final double currentDist;
  final TechnicianListFilter filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => _showRadiusPicker(context, currentDist, filter),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.near_me_rounded, size: 20, color: AppTheme.brand),
            const SizedBox(width: 8),
            Text(
              '${currentDist.round()} km',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.brand,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRadiusPicker(BuildContext context, double initialDist, TechnicianListFilter filter) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bContext) {
        return _RadiusPickerSheet(
          initialValue: initialDist,
          onChanged: (val) {
            context.read<TechnicianListBloc>().add(
                  TechnicianListFilterChanged(filter.copyWith(maxDistanceKm: val)),
                );
          },
        );
      },
    );
  }
}

class _RadiusPickerSheet extends StatefulWidget {
  const _RadiusPickerSheet({required this.initialValue, required this.onChanged});
  final double initialValue;
  final ValueChanged<double> onChanged;

  @override
  State<_RadiusPickerSheet> createState() => _RadiusPickerSheetState();
}

class _RadiusPickerSheetState extends State<_RadiusPickerSheet> {
  late double _val;

  @override
  void initState() {
    super.initState();
    _val = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search Radius',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(Icons.near_me, color: AppTheme.brand),
              Expanded(
                child: Slider(
                  value: _val,
                  min: 5,
                  max: 100,
                  divisions: 19,
                  label: '${_val.round()} km',
                  onChanged: (v) => setState(() => _val = v),
                  onChangeEnd: (v) => widget.onChanged(v),
                ),
              ),
              Text(
                '${_val.round()} km',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.done),
            ),
          ),
        ],
      ),
    );
  }
}

class _SortSelector extends StatelessWidget {
  const _SortSelector({required this.currentSort, required this.filter});
  final TechnicianSort currentSort;
  final TechnicianListFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TechnicianSort>(
          value: currentSort,
          isExpanded: true,
          icon: const Icon(Icons.sort_rounded, color: AppTheme.brand),
          items: [
            DropdownMenuItem(value: TechnicianSort.distance, child: Text(l10n.sortDistance)),
            DropdownMenuItem(value: TechnicianSort.rating, child: Text(l10n.sortRating)),
            DropdownMenuItem(value: TechnicianSort.price, child: Text(l10n.sortPrice)),
          ],
          onChanged: (s) {
            if (s != null) {
              context.read<TechnicianListBloc>().add(
                    TechnicianListFilterChanged(filter.copyWith(sort: s)),
                  );
            }
          },
        ),
      ),
    );
  }
}

class _OnlineToggle extends StatelessWidget {
  const _OnlineToggle({required this.isOnlineOnly, required this.filter});
  final bool isOnlineOnly;
  final TechnicianListFilter filter;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<TechnicianListBloc>().add(
              TechnicianListFilterChanged(filter.copyWith(isOnlineOnly: !isOnlineOnly)),
            );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isOnlineOnly ? Colors.green.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isOnlineOnly ? Colors.green : Colors.grey[200]!,
            width: 1.5,
          ),
        ),
        child: Icon(
          Icons.sensors_rounded,
          color: isOnlineOnly ? Colors.green : Colors.grey[600],
          size: 24,
        ),
      ),
    );
  }
}

class _TechnicianListResults extends StatelessWidget {
  const _TechnicianListResults();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TechnicianListBloc, TechnicianListState>(
      buildWhen: (p, c) => p.runtimeType != c.runtimeType || (p is TechnicianListReady && c is TechnicianListReady && p.technicians != c.technicians),
      builder: (context, state) {
        if (state is TechnicianListLoading) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 5,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, i) => TechnicianTile.shimmer(),
          );
        }
        if (state is TechnicianListFailure) {
          return ErrorState(
            message: state.message,
            onRetry: () => context.read<TechnicianListBloc>().add(const TechnicianListRefresh()),
          );
        }
        if (state is TechnicianListReady) {
          if (state.technicians.isEmpty) {
            return EmptyState(
              icon: Icons.person_search_rounded,
              title: context.l10n.noTechniciansFilters,
              subtitle: 'Try adjusting your filters or search radius.',
              onRetry: () {
                context.read<TechnicianListBloc>().add(
                      const TechnicianListFilterChanged(TechnicianListFilter()),
                    );
              },
              retryLabel: 'Reset Filters',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.technicians.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final t = state.technicians[i];
              return TechnicianTile(
                card: t,
                onBook: () => context.push(
                  Uri(path: '/client/book', queryParameters: {
                    'category': t.specialization,
                    'technicianId': t.id,
                    'techName': t.fullName,
                    if (t.profileImage != null) 'techImage': t.profileImage,
                    if (t.hourlyRate != null) 'price': t.hourlyRate!.toStringAsFixed(0),
                  }).toString(),
                ),
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.brand : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
          border: Border.all(
            color: isSelected ? AppTheme.brand : Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppTheme.brand,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on TechnicianListFilter {
  TechnicianListFilter copyWith({
    double? maxDistanceKm,
    double? minRating,
    double? maxHourlyRate,
    TechnicianSort? sort,
    String? category,
    bool? isOnlineOnly,
  }) {
    return TechnicianListFilter(
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minRating: minRating ?? this.minRating,
      maxHourlyRate: maxHourlyRate ?? this.maxHourlyRate,
      sort: sort ?? this.sort,
      category: category ?? this.category,
      isOnlineOnly: isOnlineOnly ?? this.isOnlineOnly,
    );
  }
}

