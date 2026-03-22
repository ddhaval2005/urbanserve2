import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/booking_model.dart';
import '../../providers/provider_providers.dart';
import '../../providers/app_providers.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final String providerId;

  const BookingScreen({super.key, required this.providerId});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime? _selectedDate;
  String _selectedTimeSlot = '';
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _confirmBooking() async {
    if (_selectedDate == null) {
      Helpers.showSnackBar(context, 'Please select a date', isError: true);
      return;
    }
    if (_selectedTimeSlot.isEmpty) {
      Helpers.showSnackBar(context, 'Please select a time slot',
          isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = ref.read(authRepositoryProvider).currentUser!;
      final userProfile =
          await ref.read(userRepositoryProvider).getUserProfile(user.uid);
      final provider = await ref
          .read(providerRepositoryProvider)
          .getProviderProfile(widget.providerId);

      if (provider == null || userProfile == null) {
        throw Exception('Provider or user not found');
      }

      final booking = BookingModel(
        bookingId: '',
        userId: user.uid,
        userName: userProfile.displayName,
        userPhone: userProfile.phone,
        providerId: widget.providerId,
        providerName: provider.name,
        serviceCategory: provider.serviceCategory,
        description: _descriptionController.text.trim(),
        priceMin: provider.priceMin,
        priceMax: provider.priceMax,
        bookingDate: _selectedDate!,
        timeSlot: _selectedTimeSlot,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final bookingId =
          await ref.read(bookingRepositoryProvider).createBooking(booking);

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        AppRouter.bookingConfirmation,
        arguments: bookingId,
      );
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
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final providerAsync = ref.watch(providerByIdProvider(widget.providerId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Book Service', style: AppTextStyles.titleMedium),
      ),
      body: providerAsync.when(
        data: (provider) {
          if (provider == null) {
            return const Center(child: Text('Provider not found'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Provider summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.handyman_rounded,
                          color: AppColors.primary),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(provider.name,
                              style: AppTextStyles.titleSmall),
                          Text(provider.serviceCategory,
                              style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Select date
                Text('Select Date', style: AppTextStyles.titleMedium),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          _selectedDate != null
                              ? DateFormatter.formatDate(_selectedDate!)
                              : 'Select a date',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: _selectedDate != null
                                ? AppColors.textPrimary
                                : AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Select time slot
                Text('Select Time Slot', style: AppTextStyles.titleMedium),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    if (_selectedDate == null) {
                      return Text('Please select a date first',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textHint));
                    }

                    final days = [
                      'monday',
                      'tuesday',
                      'wednesday',
                      'thursday',
                      'friday',
                      'saturday',
                      'sunday'
                    ];
                    final dayName = days[_selectedDate!.weekday - 1];
                    final slotConfig = provider.availableSlots[dayName];

                    if (slotConfig == null || !slotConfig.isAvailable) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.event_busy, color: AppColors.error),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                  'Provider is not available on this day.',
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(color: AppColors.error)),
                            ),
                          ],
                        ),
                      );
                    }

                    // Parse start and end times (e.g. "09:00")
                    int startHour = 9;
                    int endHour = 18;
                    try {
                      startHour = int.parse(slotConfig.start.split(':')[0]);
                      endHour = int.parse(slotConfig.end.split(':')[0]);
                    } catch (_) {}

                    final List<String> dynamicSlots = [];
                    for (int i = startHour; i < endHour; i++) {
                      final start = i > 12
                          ? '${i - 12}:00 PM'
                          : '${i == 0 ? 12 : i}:00 ${i == 12 ? 'PM' : 'AM'}';
                      final next = i + 1;
                      final end = next > 12
                          ? '${next - 12}:00 PM'
                          : '${next == 0 ? 12 : next}:00 ${next == 12 ? 'PM' : 'AM'}';
                      
                      // Format to always be 2 digits for hour
                      final formattedStart = start.length == 7 ? '0$start' : start;
                      final formattedEnd = end.length == 7 ? '0$end' : end;

                      dynamicSlots.add('$formattedStart - $formattedEnd');
                    }

                    if (dynamicSlots.isEmpty) {
                      return Text('No slots available for this date.',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textHint));
                    }

                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: dynamicSlots.map((slot) {
                        final isSelected = _selectedTimeSlot == slot;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedTimeSlot = slot),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              slot,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                // Description
                Text('Describe Your Issue',
                    style: AppTextStyles.titleMedium),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _descriptionController,
                  hintText: 'Describe what you need help with...',
                  maxLines: 4,
                ),
                const SizedBox(height: 32),
                // Confirm
                CustomButton(
                  text: 'Confirm Booking',
                  onPressed: _confirmBooking,
                  isLoading: _isLoading,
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