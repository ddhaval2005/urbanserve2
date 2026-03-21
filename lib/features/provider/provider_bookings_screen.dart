import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/enums/booking_status.dart';
import '../../providers/booking_providers.dart';
import '../../providers/app_providers.dart';
import '../../core/utils/helpers.dart';

class ProviderBookingsScreen extends ConsumerWidget {
  const ProviderBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(providerBookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Bookings', style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          if (bookings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 64, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  Text('No bookings yet',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          return DefaultTabController(
            length: 3,
            child: Column(
              children: [
                TabBar(
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  tabs: [
                    Tab(text: 'Pending'),
                    Tab(text: 'Upcoming'),
                    Tab(text: 'Completed'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Pending
                      _BookingListWithActions(
                        bookings: bookings
                            .where((b) => b.status == 'pending')
                            .toList(),
                        ref: ref,
                      ),
                      // Upcoming (accepted)
                      _BookingListWithActions(
                        bookings: bookings
                            .where((b) => b.status == 'accepted')
                            .toList(),
                        ref: ref,
                      ),
                      // Completed
                      _BookingListWithActions(
                        bookings: bookings
                            .where((b) => b.status == 'completed')
                            .toList(),
                        ref: ref,
                      ),
                    ],
                  ),
                ),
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

class _BookingListWithActions extends StatelessWidget {
  final List bookings;
  final WidgetRef ref;

  const _BookingListWithActions(
      {required this.bookings, required this.ref});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const Center(child: Text('No bookings'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final status = BookingStatus.fromString(booking.status);
        return GestureDetector(
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRouter.providerBookingDetail,
              arguments: booking.bookingId,
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: AppColors.shadow, blurRadius: 8),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(booking.userName,
                        style: AppTextStyles.titleSmall),
                    _StatusChip(status: status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(booking.serviceCategory,
                    style: AppTextStyles.bodySmall),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(
                      DateFormatter.formatDate(booking.bookingDate),
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.access_time,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text(booking.timeSlot,
                        style: AppTextStyles.bodySmall),
                  ],
                ),
                if (status == BookingStatus.pending) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await ref
                                .read(bookingRepositoryProvider)
                                .updateBookingStatus(
                                    booking.bookingId, 'declined');
                            if (context.mounted) {
                              Helpers.showSnackBar(
                                  context, 'Booking declined');
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: BorderSide(color: AppColors.error),
                          ),
                          child: const Text('Decline'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await ref
                                .read(bookingRepositoryProvider)
                                .updateBookingStatus(
                                    booking.bookingId, 'accepted');
                            if (context.mounted) {
                              Helpers.showSnackBar(
                                  context, 'Booking accepted!');
                            }
                          },
                          child: const Text('Accept'),
                        ),
                      ),
                    ],
                  ),
                ],
                if (status == BookingStatus.accepted) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await ref
                            .read(bookingRepositoryProvider)
                            .updateBookingStatus(
                                booking.bookingId, 'completed');
                        if (context.mounted) {
                          Helpers.showSnackBar(
                              context, 'Booking marked as completed!');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                      ),
                      child: const Text('Mark as Completed'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusChip extends StatelessWidget {
  final BookingStatus status;

  const _StatusChip({required this.status});

  Color get _color {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.displayName,
        style: AppTextStyles.caption.copyWith(
          color: _color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}