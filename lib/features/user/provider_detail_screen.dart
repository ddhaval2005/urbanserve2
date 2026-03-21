import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/rating_stars.dart';
import '../../core/utils/helpers.dart';
import '../../providers/provider_providers.dart';
import '../../providers/review_providers.dart';
import '../../providers/user_providers.dart';
import '../../providers/app_providers.dart';
import '../../core/utils/date_formatter.dart';

class ProviderDetailScreen extends ConsumerWidget {
  final String providerId;

  const ProviderDetailScreen({super.key, required this.providerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerAsync = ref.watch(providerByIdProvider(providerId));
    final reviewsAsync = ref.watch(providerReviewsProvider(providerId));
    final isFav = ref.watch(isFavoriteProvider(providerId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: providerAsync.when(
        data: (provider) {
          if (provider == null) {
            return const Center(child: Text('Provider not found'));
          }
          return CustomScrollView(
            slivers: [
              // App bar with photo
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                actions: [
                  IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? AppColors.accent : Colors.white,
                    ),
                    onPressed: () async {
                      final uid =
                          ref.read(authRepositoryProvider).currentUser?.uid;
                      if (uid == null) return;
                      if (isFav) {
                        await ref
                            .read(userRepositoryProvider)
                            .removeFromFavorites(uid, providerId);
                      } else {
                        await ref
                            .read(userRepositoryProvider)
                            .addToFavorites(uid, providerId);
                      }
                      ref.invalidate(userProfileProvider);
                      ref.invalidate(favoriteProvidersProvider);
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: provider.photoUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: provider.photoUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => Container(
                            color: AppColors.surfaceVariant,
                          ),
                          errorWidget: (_, _, _) => Container(
                            color: AppColors.surfaceVariant,
                            child: Icon(Icons.person,
                                size: 80, color: AppColors.textHint),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                          ),
                          child: const Icon(Icons.person,
                              size: 80, color: Colors.white54),
                        ),
                ),
              ),

              // Provider info
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(provider.name,
                                style: AppTextStyles.headlineMedium),
                          ),
                          if (provider.isVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified,
                                      size: 16, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  Text('Verified',
                                      style: AppTextStyles.caption
                                          .copyWith(color: AppColors.primary)),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(provider.serviceCategory,
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 12),
                      // Rating
                      Row(
                        children: [
                          RatingStars(rating: provider.rating, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '${provider.rating.toStringAsFixed(1)} (${provider.totalReviews} reviews)',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Availability
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: provider.isAvailable
                              ? AppColors.success.withValues(alpha: 0.1)
                              : AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: provider.isAvailable
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              provider.isAvailable
                                  ? 'Available Now'
                                  : 'Currently Unavailable',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: provider.isAvailable
                                    ? AppColors.success
                                    : AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Divider(color: AppColors.divider),
                      const SizedBox(height: 16),

                      // Details
                      _DetailRow(
                          icon: Icons.work_outline,
                          label: 'Experience',
                          value: '${provider.experience} years'),
                      if (provider.address.isNotEmpty)
                        _DetailRow(
                            icon: Icons.location_on_outlined,
                            label: 'Address',
                            value:
                                '${provider.address}, ${provider.city}'),
                      if (provider.priceMin > 0 || provider.priceMax > 0)
                        _DetailRow(
                            icon: Icons.currency_rupee,
                            label: 'Price Range',
                            value:
                                '₹${provider.priceMin.toInt()} - ₹${provider.priceMax.toInt()}'),
                      if (provider.subServices.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text('Specializations',
                            style: AppTextStyles.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: provider.subServices
                              .map((s) => Chip(
                                    label: Text(s,
                                        style: AppTextStyles.caption),
                                    backgroundColor: AppColors.surfaceVariant,
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Divider(color: AppColors.divider),
                      const SizedBox(height: 16),

                      // Reviews
                      Text('Reviews', style: AppTextStyles.titleLarge),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),

              // Reviews list
              reviewsAsync.when(
                data: (reviews) {
                  if (reviews.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text('No reviews yet'),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final review = reviews[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: AppColors.surfaceVariant,
                                      backgroundImage:
                                          review.userPhotoUrl.isNotEmpty
                                              ? NetworkImage(
                                                  review.userPhotoUrl)
                                              : null,
                                      child: review.userPhotoUrl.isEmpty
                                          ? const Icon(Icons.person, size: 18)
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(review.userName,
                                          style: AppTextStyles.titleSmall),
                                    ),
                                    Text(
                                      DateFormatter.formatRelativeTime(
                                          review.createdAt),
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                RatingStars(
                                    rating: review.rating, size: 16),
                                if (review.comment.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(review.comment,
                                      style: AppTextStyles.bodySmall),
                                ],
                              ],
                            ),
                          );
                        },
                        childCount: reviews.length,
                      ),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                    child: LoadingWidget()),
                error: (e, _) => SliverToBoxAdapter(
                    child: Text('Error: $e')),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      // Bottom action bar
      bottomNavigationBar: providerAsync.when(
        data: (provider) {
          if (provider == null) return const SizedBox.shrink();
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Call button
                _ActionButton(
                  icon: Icons.phone_rounded,
                  color: AppColors.success,
                  onTap: () => Helpers.makePhoneCall(context, provider.phone),
                ),
                const SizedBox(width: 12),
                // WhatsApp button
                _ActionButton(
                  icon: Icons.chat_rounded,
                  color: const Color(0xFF25D366),
                  onTap: () => Helpers.openWhatsApp(
                    context,
                    provider.whatsappNumber.isNotEmpty
                        ? provider.whatsappNumber
                        : provider.phone,
                    message:
                        'Hi, I found you on UrbanServe. I need help with ${provider.serviceCategory}.',
                  ),
                ),
                const SizedBox(width: 12),
                // Book button
                Expanded(
                  child: CustomButton(
                    text: 'Book Now',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRouter.booking,
                        arguments: provider.uid,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const SizedBox.shrink(),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text('$label: ', style: AppTextStyles.bodySmall),
          Expanded(
            child: Text(value,
                style: AppTextStyles.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}