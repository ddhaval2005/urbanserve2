import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';

class ReviewRepository {
  final FirebaseFirestore _firestore;

  ReviewRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reviewsRef =>
      _firestore.collection('reviews');

  Future<void> createReview(ReviewModel review) async {
    final docRef = _reviewsRef.doc();
    final newReview = review.copyWith(reviewId: docRef.id);
    await docRef.set(newReview.toMap());

    // Recalculate provider rating
    await updateProviderRating(review.providerId);
  }

  Future<List<ReviewModel>> getProviderReviews(String providerId) async {
    final querySnapshot = await _reviewsRef
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => ReviewModel.fromMap(doc.data()))
        .toList();
  }

  Stream<List<ReviewModel>> getProviderReviewsStream(String providerId) {
    return _reviewsRef
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromMap(doc.data()))
            .toList());
  }

  Future<void> updateProviderRating(String providerId) async {
    final reviews = await getProviderReviews(providerId);
    if (reviews.isEmpty) return;

    final totalRating =
        reviews.fold<double>(0, (total, review) => total + review.rating);
    final averageRating = totalRating / reviews.length;

    await _firestore.collection('providers').doc(providerId).update({
      'rating': double.parse(averageRating.toStringAsFixed(1)),
      'totalReviews': reviews.length,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<ReviewModel?> getUserReviewForBooking(String bookingId) async {
    final querySnapshot = await _reviewsRef
        .where('bookingId', isEqualTo: bookingId)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      return ReviewModel.fromMap(querySnapshot.docs.first.data());
    }
    return null;
  }
}
