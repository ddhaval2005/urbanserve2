import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  final bool interactive;
  final Color? filledColor;
  final ValueChanged<int>? onRatingChanged;

  const RatingStars({
    super.key,
    required this.rating,
    this.size = 20,
    this.interactive = false,
    this.filledColor,
    this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        IconData icon;
        Color color;

        if (rating >= starValue) {
          icon = Icons.star_rounded;
          color = filledColor ?? AppColors.starFilled;
        } else if (rating >= starValue - 0.5) {
          icon = Icons.star_half_rounded;
          color = filledColor ?? AppColors.starFilled;
        } else {
          icon = Icons.star_outline_rounded;
          color = AppColors.starEmpty;
        }

        return GestureDetector(
          onTap: interactive ? () => onRatingChanged?.call(starValue) : null,
          child: Icon(icon, size: size, color: color),
        );
      }),
    );
  }
}
