import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/enums/booking_status.dart';
import '../../providers/booking_providers.dart';
import '../../providers/app_providers.dart';

class BookingDetailScreen extends ConsumerWidget {
  final String bookingId;

  const BookingDetailScreen({super.key, required this.bookingId});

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
                // Status banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(_statusIcon(status),
                          color: _statusColor(status), size: 28),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Status',
                              style: AppTextStyles.bodySmall),
                          Text(status.displayName,
                              style: AppTextStyles.titleSmall.copyWith(
                                  color: _statusColor(status))),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Service details
                _Section(title: 'Service', children: [
                  _InfoRow('Category', booking.serviceCategory),
                  _InfoRow('Provider', booking.providerName),
                  if (booking.priceMin > 0 || booking.priceMax > 0)
                    _InfoRow('Estimated Price', '\$${booking.priceMin.toInt()} - \$${booking.priceMax.toInt()}'),
                ]),
                const SizedBox(height: 16),
                _Section(title: 'Schedule', children: [
                  _InfoRow(
                      'Date', DateFormatter.formatDate(booking.bookingDate)),
                  _InfoRow('Time Slot', booking.timeSlot),
                ]),
                if (booking.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _Section(title: 'Description', children: [
                    Text(booking.description,
                        style: AppTextStyles.bodyMedium),
                  ]),
                ],
                const SizedBox(height: 16),
                _Section(title: 'Booking Info', children: [
                  _InfoRow('Booking ID', booking.bookingId),
                  _InfoRow('Booked on',
                      DateFormatter.formatDateTime(booking.createdAt)),
                ]),
                const SizedBox(height: 32),
                // Actions
                if (status == BookingStatus.completed &&
                    booking.userRating == 0)
                  CustomButton(
                    text: 'Rate & Review',
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRouter.review,
                        arguments: {
                          'bookingId': booking.bookingId,
                          'providerId': booking.providerId,
                        },
                      );
                    },
                  ),
                if (status == BookingStatus.pending) ...[
                  CustomButton(
                    text: 'Cancel Booking',
                    isOutlined: true,
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Cancel Booking?'),
                          content: const Text(
                              'Are you sure you want to cancel this booking?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('No'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Yes, Cancel'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await ref
                            .read(bookingRepositoryProvider)
                            .cancelBooking(bookingId);
                        ref.invalidate(bookingByIdProvider(bookingId));
                        if (context.mounted) {
                          Helpers.showSnackBar(context, 'Booking cancelled');
                        }
                      }
                    },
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

  Color _statusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return AppColors.warning;
      case BookingStatus.accepted:
        return AppColors.info;
      case BookingStatus.completed:
        return AppColors.success;
      case BookingStatus.declined:
      case BookingStatus.cancelled:
        return AppColors.error;
    }
  }

  IconData _statusIcon(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Icons.hourglass_empty;
      case BookingStatus.accepted:
        return Icons.thumb_up_outlined;
      case BookingStatus.completed:
        return Icons.check_circle_outline;
      case BookingStatus.declined:
        return Icons.cancel_outlined;
      case BookingStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleSmall),
          const SizedBox(height: 10),
          ...children,
        ],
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
          Flexible(
            child: Text(value,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
