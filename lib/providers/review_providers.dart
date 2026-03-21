import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/review_model.dart';
import 'app_providers.dart';

// Provider reviews stream
final providerReviewsProvider =
    StreamProvider.family<List<ReviewModel>, String>((ref, providerId) {
  return ref
      .watch(reviewRepositoryProvider)
      .getProviderReviewsStream(providerId);
});

// Review for a specific booking
final bookingReviewProvider =
    FutureProvider.family<ReviewModel?, String>((ref, bookingId) {
  return ref
      .watch(reviewRepositoryProvider)
      .getUserReviewForBooking(bookingId);
});
