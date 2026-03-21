import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/constants/string_constants.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/custom_button.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final String bookingId;

  const BookingConfirmationScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 80,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                StringConstants.bookingConfirmed,
                style: AppTextStyles.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Your booking has been submitted successfully! The service provider will respond shortly.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Booking ID: $bookingId',
                  style: AppTextStyles.caption,
                ),
              ),
              const SizedBox(height: 48),
              CustomButton(
                text: 'View Booking',
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed(
                    AppRouter.bookingDetail,
                    arguments: bookingId,
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Back to Home',
                isOutlined: true,
                onPressed: () {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(AppRouter.userMain, (r) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}