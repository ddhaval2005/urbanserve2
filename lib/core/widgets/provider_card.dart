import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../models/provider_model.dart';
import 'rating_stars.dart';

class ProviderCard extends StatelessWidget {
  final ProviderModel provider;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final bool isFavorite;

  const ProviderCard({
    super.key,
    required this.provider,
    required this.onTap,
    this.onFavorite,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Avatar
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: provider.photoUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: provider.photoUrl,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          width: 70,
                          height: 70,
                          color: AppColors.surfaceVariant,
                          child: Icon(Icons.person,
                              color: AppColors.textHint),
                        ),
                        errorWidget: (_, _, _) => Container(
                          width: 70,
                          height: 70,
                          color: AppColors.surfaceVariant,
                          child: Icon(Icons.person,
                              color: AppColors.textHint),
                        ),
                      )
                    : Container(
                        width: 70,
                        height: 70,
                        color: AppColors.surfaceVariant,
                        child: Icon(Icons.person,
                            size: 36, color: AppColors.textHint),
                      ),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            provider.name,
                            style: AppTextStyles.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (provider.isVerified)
                          Icon(Icons.verified,
                              size: 18, color: AppColors.primary),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      provider.serviceCategory,
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        RatingStars(rating: provider.rating, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${provider.rating.toStringAsFixed(1)} (${provider.totalReviews})',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: provider.isAvailable
                                ? AppColors.success
                                : AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          provider.isAvailable ? 'Available' : 'Unavailable',
                          style: AppTextStyles.caption.copyWith(
                            color: provider.isAvailable
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                        const Spacer(),
                        if (provider.experience > 0)
                          Text(
                            '${provider.experience} yrs exp',
                            style: AppTextStyles.caption,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Favorite
              if (onFavorite != null)
                IconButton(
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppColors.accent : AppColors.textHint,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}