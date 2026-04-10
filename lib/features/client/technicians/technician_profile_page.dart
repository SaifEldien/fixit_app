import 'package:cached_network_image/cached_network_image.dart';
import 'package:fixit_app/data/models/review_model.dart';
import 'package:fixit_app/data/models/technician_card.dart';
import 'package:fixit_app/data/repositories/review_repository.dart';
import 'package:fixit_app/features/client/review/widgets/review_bottom_sheet.dart';
import 'package:fixit_app/l10n/l10n_ext.dart';
import 'package:fixit_app/shared/locale/category_labels.dart';
import 'package:fixit_app/shared/widgets/empty_state.dart';
import 'package:fixit_app/shared/widgets/error_state.dart';
import 'package:fixit_app/shared/widgets/loading_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TechnicianProfilePage extends StatefulWidget {
  const TechnicianProfilePage({super.key, required this.technician});

  final TechnicianCard technician;

  @override
  State<TechnicianProfilePage> createState() => _TechnicianProfilePageState();
}

class _TechnicianProfilePageState extends State<TechnicianProfilePage> {
  late Future<List<ReviewModel>> _reviewsFuture;

  @override
  void initState() {
    super.initState();
    _reviewsFuture = context.read<ReviewRepository>().getTechnicianReviews(widget.technician.id);
  }

  void _showAddReviewDialog() {
    ReviewBottomSheet.show(
      context,
      bookingId: '',
      technicianId: widget.technician.id,
      technicianName: widget.technician.fullName,
      technicianImage: widget.technician.profileImage,
      onReviewSubmitted: () {
        setState(() {
          _reviewsFuture = context.read<ReviewRepository>().getTechnicianReviews(widget.technician.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.reviewSuccess)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final specLabel = localizedSpecialization(l10n, widget.technician.specialization);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.technicianProfile)),
      resizeToAvoidBottomInset: false,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Hero(
                        tag: 'tech_avatar_${widget.technician.id}',
                        child: CircleAvatar(
                          radius: 60,
                          backgroundImage: widget.technician.profileImage != null
                              ? CachedNetworkImageProvider(widget.technician.profileImage!)
                              : null,
                          child: widget.technician.profileImage == null
                              ? Text(widget.technician.fullName[0], style: const TextStyle(fontSize: 40))
                              : null,
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: widget.technician.isOnline 
                              ? (widget.technician.status == 'working' ? Colors.orange : Colors.green) 
                              : Colors.grey,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(widget.technician.fullName, style: Theme.of(context).textTheme.headlineSmall),
                  Text(specLabel, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey)),
                  const SizedBox(height: 8),
                  if (widget.technician.rating > 0)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        Text(' ${context.formatRating(widget.technician.rating)}',
                            style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            if (widget.technician.isOnline) {
                              if (widget.technician.status == 'working') {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.techWorking),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                return;
                              }
                              context.push(
                                Uri(path: '/client/book', queryParameters: {
                                  'category': widget.technician.specialization,
                                  'technicianId': widget.technician.id,
                                  'techName': widget.technician.fullName,
                                  if (widget.technician.profileImage != null)
                                    'techImage': widget.technician.profileImage,
                                  if (widget.technician.hourlyRate != null)
                                    'price': widget.technician.hourlyRate!.toString(),
                                }).toString(),
                              );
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
                            backgroundColor: widget.technician.isOnline && widget.technician.status == 'available' 
                                ? null 
                                : Colors.grey[400],
                          ),
                          child: Text(l10n.book),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: _showAddReviewDialog,
                        child: Text(l10n.writeAReview),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Text(l10n.reviews, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          FutureBuilder<List<ReviewModel>>(
            future: _reviewsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => const _ReviewShimmer(),
                    childCount: 3,
                  ),
                );
              }
              if (snapshot.hasError) {
                return SliverFillRemaining(
                  child: ErrorState(
                    message: snapshot.error.toString(),
                    onRetry: () {
                      setState(() {
                        _reviewsFuture = context.read<ReviewRepository>().getTechnicianReviews(widget.technician.id);
                      });
                    },
                  ),
                );
              }
              final reviews = snapshot.data ?? [];
              if (reviews.isEmpty) {
                return SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.rate_review_outlined,
                    title: l10n.noReviews,
                    subtitle: l10n.howWasService,
                    onRetry: _showAddReviewDialog,
                    retryLabel: l10n.writeAReview,
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final review = reviews[index];
                    return _ReviewItem(review: review);
                  },
                  childCount: reviews.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: review.clientImage != null ? CachedNetworkImageProvider(review.clientImage!) : null,
                child: review.clientImage == null ? Text(review.clientName[0]) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.clientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: Colors.amber,
                          size: 14,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              Text(
                context.formatDate(review.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          if (review.comment.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2,),
              child: Text(review.comment),
            ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
        ],
      ),
    );
  }
}

class _ReviewShimmer extends StatelessWidget {
  const _ReviewShimmer();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LoadingShimmer.circular(size: 36),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LoadingShimmer.rectangular(width: 100, height: 14),
                    SizedBox(height: 4),
                    LoadingShimmer.rectangular(width: 60, height: 10),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Padding(
            padding: EdgeInsets.only(left: 48),
            child: LoadingShimmer.rectangular(width: double.infinity, height: 14),
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.only(left: 48),
            child: LoadingShimmer.rectangular(width: 150, height: 14),
          ),
        ],
      ),
    );
  }
}

