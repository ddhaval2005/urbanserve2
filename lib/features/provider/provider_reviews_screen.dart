import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/rating_stars.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/provider_providers.dart';
import '../../providers/review_providers.dart';
import '../../providers/auth_providers.dart';

class ProviderReviewsScreen extends ConsumerWidget {
  const ProviderReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const LoadingWidget();

    final reviewsAsync = ref.watch(providerReviewsProvider(user.uid));
    final providerAsync = ref.watch(providerProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Reviews', style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Summary card
          providerAsync.when(
            data: (provider) {
              if (provider == null) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Text(
                          provider.rating.toStringAsFixed(1),
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        RatingStars(
                          rating: provider.rating,
                          size: 18,
                          filledColor: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${provider.totalReviews} Reviews',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Overall Rating',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          // Reviews list
          Expanded(
            child: reviewsAsync.when(
              data: (reviews) {
                if (reviews.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.star_outline,
                            size: 64, color: AppColors.textHint),
                        const SizedBox(height: 16),
                        Text('No reviews yet',
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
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
                                radius: 18,
                                backgroundColor: AppColors.surfaceVariant,
                                backgroundImage:
                                    review.userPhotoUrl.isNotEmpty
                                        ? NetworkImage(review.userPhotoUrl)
                                        : null,
                                child: review.userPhotoUrl.isEmpty
                                    ? const Icon(Icons.person, size: 20)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(review.userName,
                                        style: AppTextStyles.titleSmall),
                                    Text(
                                      DateFormatter.formatRelativeTime(
                                          review.createdAt),
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          RatingStars(rating: review.rating, size: 16),
                          if (review.comment.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(review.comment,
                                style: AppTextStyles.bodySmall),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const LoadingWidget(),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}