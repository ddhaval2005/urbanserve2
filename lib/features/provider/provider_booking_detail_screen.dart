import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/enums/booking_status.dart';
import '../../providers/booking_providers.dart';
import '../../providers/app_providers.dart';

class ProviderBookingDetailScreen extends ConsumerWidget {
  final String bookingId;

  const ProviderBookingDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingByIdProvider(bookingId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Booking Details', style: AppTextStyles.titleMedium),
      ),
      body: bookingAsync.when(
        data: (booking) {
          if (booking == null) {
            return const Center(child: Text('Booking not found'));
          }
          final status = BookingStatus.fromString(booking.status);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Customer', style: AppTextStyles.titleSmall),
                      const SizedBox(height: 8),
                      _InfoRow('Name', booking.userName),
                      if (booking.userPhone.isNotEmpty)
                        _InfoRow('Phone', booking.userPhone),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Service info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Service', style: AppTextStyles.titleSmall),
                      const SizedBox(height: 8),
                      _InfoRow('Category', booking.serviceCategory),
                      if (booking.priceMin > 0 || booking.priceMax > 0)
                        _InfoRow('Est. Price', '\$${booking.priceMin.toInt()} - \$${booking.priceMax.toInt()}'),
                      _InfoRow('Date',
                          DateFormatter.formatDate(booking.bookingDate)),
                      _InfoRow('Time', booking.timeSlot),
                      _InfoRow('Status', status.displayName),
                    ],
                  ),
                ),
                if (booking.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Description',
                            style: AppTextStyles.titleSmall),
                        const SizedBox(height: 8),
                        Text(booking.description,
                            style: AppTextStyles.bodyMedium),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                // Actions
                if (status == BookingStatus.pending) ...[
                  CustomButton(
                    text: 'Accept Booking',
                    onPressed: () async {
                      await ref
                          .read(bookingRepositoryProvider)
                          .updateBookingStatus(bookingId, 'accepted');
                      ref.invalidate(bookingByIdProvider(bookingId));
                      if (context.mounted) {
                        Helpers.showSnackBar(context, 'Booking accepted!');
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'Decline Booking',
                    isOutlined: true,
                    onPressed: () async {
                      await ref
                          .read(bookingRepositoryProvider)
                          .updateBookingStatus(bookingId, 'declined');
                      ref.invalidate(bookingByIdProvider(bookingId));
                      if (context.mounted) {
                        Helpers.showSnackBar(context, 'Booking declined');
                      }
                    },
                  ),
                ],
                if (status == BookingStatus.accepted)
                  CustomButton(
                    text: 'Mark as Completed',
                    onPressed: () async {
                      await ref
                          .read(bookingRepositoryProvider)
                          .updateBookingStatus(bookingId, 'completed');
                      ref.invalidate(bookingByIdProvider(bookingId));
                      if (context.mounted) {
                        Helpers.showSnackBar(
                            context, 'Booking marked as completed!');
                      }
                    },
                  ),
                if (booking.userRating > 0) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Customer Review',
                            style: AppTextStyles.titleSmall),
                        const SizedBox(height: 8),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              i < booking.userRating
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.starFilled,
                              size: 20,
                            ),
                          ),
                        ),
                        if (booking.userReview.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(booking.userReview,
                              style: AppTextStyles.bodySmall),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          Text(value, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
