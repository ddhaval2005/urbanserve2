import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/rating_stars.dart';
import '../../core/utils/helpers.dart';
import '../../models/review_model.dart';
import '../../providers/app_providers.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  final String bookingId;
  final String providerId;

  const ReviewScreen({
    super.key,
    required this.bookingId,
    required this.providerId,
  });

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  int _rating = 0;
  final _commentController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitReview() async {
    if (_rating == 0) {
      Helpers.showSnackBar(context, 'Please select a rating', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = ref.read(authRepositoryProvider).currentUser!;
      final userProfile =
          await ref.read(userRepositoryProvider).getUserProfile(user.uid);

      final review = ReviewModel(
        reviewId: '',
        bookingId: widget.bookingId,
        userId: user.uid,
        userName: userProfile?.displayName ?? 'User',
        userPhotoUrl: userProfile?.photoUrl ?? '',
        providerId: widget.providerId,
        rating: _rating.toDouble(),
        comment: _commentController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(reviewRepositoryProvider).createReview(review);

      // Also update the booking with rating
      await ref.read(bookingRepositoryProvider).addRatingToBooking(
            widget.bookingId,
            _rating.toDouble(),
            _commentController.text.trim(),
          );

      if (!mounted) return;
      Helpers.showSnackBar(context, 'Review submitted successfully!');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, e.toString(), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Rate & Review', style: AppTextStyles.titleMedium),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text('How was the service?', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Your feedback helps other users make better decisions.',
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            RatingStars(
              rating: _rating.toDouble(),
              size: 44,
              interactive: true,
              onRatingChanged: (value) => setState(() => _rating = value),
            ),
            const SizedBox(height: 8),
            Text(
              _ratingLabel,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 32),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Write a Review (Optional)',
                  style: AppTextStyles.titleSmall),
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _commentController,
              hintText: 'Share your experience...',
              maxLines: 5,
            ),
            const SizedBox(height: 40),
            CustomButton(
              text: 'Submit Review',
              onPressed: _submitReview,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }

  String get _ratingLabel {
    switch (_rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return 'Tap to rate';
    }
  }
}
