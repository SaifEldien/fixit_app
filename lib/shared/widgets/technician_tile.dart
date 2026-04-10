import 'package:cached_network_image/cached_network_image.dart';
import 'package:fixit_app/core/theme/app_theme.dart';
import 'package:fixit_app/data/models/technician_card.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/locale/category_labels.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TechnicianTile extends StatelessWidget {
  const TechnicianTile({super.key, required this.card, this.onBook});

  final TechnicianCard card;
  final VoidCallback? onBook;

  static Widget shimmer() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                LoadingShimmer.circular(size: 60),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LoadingShimmer.rectangular(width: 120, height: 16),
                      SizedBox(height: 8),
                      LoadingShimmer.rectangular(width: 80, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            LoadingShimmer.rectangular(width: double.infinity, height: 40),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final specLabel = localizedSpecialization(l10n, card.specialization);
    return Card(
      color: theme.colorScheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.1), width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/client/technician-profile', extra: card),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: card.isOnline ? Colors.green.withValues(alpha: 0.5) : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Hero(
                          tag: 'tech_avatar_${card.id}',
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: theme.colorScheme.primaryContainer,
                            backgroundImage: card.profileImage != null && card.profileImage!.isNotEmpty
                                ? CachedNetworkImageProvider(card.profileImage!)
                                : null,
                            child: card.profileImage == null || card.profileImage!.isEmpty
                                ? Text(
                                    card.fullName.isNotEmpty ? card.fullName[0] : '?',
                                    style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      if (card.isOnline && card.status == 'available')
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        )
                      else if (card.isOnline && card.status == 'working')
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        )
                      else
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                card.fullName,
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (card.hourlyRate != null)
                              Text(
                                context.formatPrice(card.hourlyRate),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: AppTheme.brand,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        Text(
                          specLabel,
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        if (card.rating > 0)
                          Row(
                            children: [
                              Icon(Icons.star_rounded, size: 18, color: Colors.orange[600]),
                              const SizedBox(width: 4),
                              Text(
                                card.rating.toStringAsFixed(1),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 12),
                              if (card.distanceKm != null) ...[
                                Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    context.formatDistance((card.distanceKm ?? 0) * 1000),
                                    style: TextStyle(color: Colors.grey[600]),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ],
                          )
                        else if (card.distanceKm != null)
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  l10n.kmShort(card.distanceKm!.toStringAsFixed(1)),
                                  style: TextStyle(color: Colors.grey[600]),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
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
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (card.isOnline) {
                          if (card.status == 'working') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.techWorking),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          onBook?.call();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.techOffline),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: card.isOnline && card.status == 'available'
                            ? AppTheme.brand
                            : Colors.grey[400],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(l10n.book),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

