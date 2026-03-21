import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/loading_widget.dart';
import '../../providers/provider_providers.dart';
import '../../providers/booking_providers.dart';
import '../../providers/app_providers.dart';

class ProviderDashboardScreen extends ConsumerWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerAsync = ref.watch(providerProfileProvider);
    final bookingsAsync = ref.watch(providerBookingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: providerAsync.when(
          data: (provider) {
            if (provider == null) return const LoadingWidget();
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hello, ${provider.name.split(' ').first} 👋',
                                style: AppTextStyles.headlineSmall),
                            const SizedBox(height: 4),
                            Text('Provider Dashboard',
                                style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.notifications_outlined),
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRouter.notifications),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Availability toggle
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: provider.isAvailable
                          ? const LinearGradient(
                              colors: [Color(0xFF22C55E), Color(0xFF16A34A)])
                          : const LinearGradient(
                              colors: [Color(0xFFEF4444), Color(0xFFDC2626)]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                provider.isAvailable
                                    ? 'You are Online'
                                    : 'You are Offline',
                                style: AppTextStyles.titleLarge.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                provider.isAvailable
                                    ? 'Customers can find and book you'
                                    : 'Toggle to start receiving bookings',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Transform.scale(
                          scale: 1.3,
                          child: Switch(
                            value: provider.isAvailable,
                            onChanged: (value) async {
                              await ref
                                  .read(providerRepositoryProvider)
                                  .toggleAvailability(provider.uid, value);
                            },
                            activeThumbColor: Colors.white,
                            activeTrackColor: Colors.white30,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Total Bookings',
                          value: '${provider.totalBookings}',
                          icon: Icons.calendar_today_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Rating',
                          value: provider.rating.toStringAsFixed(1),
                          icon: Icons.star_rounded,
                          color: AppColors.starFilled,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Reviews',
                          value: '${provider.totalReviews}',
                          icon: Icons.rate_review_outlined,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Experience',
                          value: 'Profile',
                          icon: Icons.person_outline,
                          color: AppColors.info,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Recent bookings
                  Text("Today's Bookings", style: AppTextStyles.titleLarge),
                  const SizedBox(height: 12),
                  bookingsAsync.when(
                    data: (bookings) {
                      final todayBookings = bookings.where((b) {
                        final today = DateTime.now();
                        return b.bookingDate.year == today.year &&
                            b.bookingDate.month == today.month &&
                            b.bookingDate.day == today.day;
                      }).toList();

                      if (todayBookings.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text('No bookings for today',
                                style: AppTextStyles.bodySmall),
                          ),
                        );
                      }

                      return Column(
                        children: todayBookings.map((booking) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(booking.userName,
                                          style: AppTextStyles.titleSmall),
                                      Text(booking.timeSlot,
                                          style: AppTextStyles.bodySmall),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(booking.status,
                                      style: AppTextStyles.caption),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const LoadingWidget(),
                    error: (e, _) => Text('Error: $e'),
                  ),
                ],
              ),
            );
          },
          loading: () => const LoadingWidget(),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(value, style: AppTextStyles.headlineSmall),
          const SizedBox(height: 2),
          Text(title, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
