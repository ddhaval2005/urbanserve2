import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/booking_model.dart';
import 'app_providers.dart';
import 'auth_providers.dart';

// User bookings stream
final userBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(bookingRepositoryProvider).getUserBookings(user.uid);
});

// Provider bookings stream
final providerBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(bookingRepositoryProvider).getProviderBookings(user.uid);
});

// Single booking by ID
final bookingByIdProvider =
    FutureProvider.family<BookingModel?, String>((ref, bookingId) {
  return ref.watch(bookingRepositoryProvider).getBookingById(bookingId);
});
