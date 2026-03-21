import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingRepository {
  final FirebaseFirestore _firestore;

  BookingRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _bookingsRef =>
      _firestore.collection('bookings');

  Future<String> createBooking(BookingModel booking) async {
    final docRef = _bookingsRef.doc();
    final newBooking = booking.copyWith(bookingId: docRef.id);
    await docRef.set(newBooking.toMap());
    return docRef.id;
  }

  Future<BookingModel?> getBookingById(String bookingId) async {
    final doc = await _bookingsRef.doc(bookingId).get();
    if (doc.exists && doc.data() != null) {
      return BookingModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<List<BookingModel>> getUserBookings(String userId) {
    return _bookingsRef
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data()))
            .toList());
  }

  Stream<List<BookingModel>> getProviderBookings(String providerId) {
    return _bookingsRef
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data()))
            .toList());
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _bookingsRef.doc(bookingId).update({
      'status': status,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> cancelBooking(String bookingId) async {
    await updateBookingStatus(bookingId, 'cancelled');
  }

  Future<List<BookingModel>> getBookingsByStatus(
      String id, String status,
      {bool isProvider = false}) async {
    final field = isProvider ? 'providerId' : 'userId';
    final querySnapshot = await _bookingsRef
        .where(field, isEqualTo: id)
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => BookingModel.fromMap(doc.data()))
        .toList();
  }

  Future<void> addRatingToBooking(
      String bookingId, double rating, String review) async {
    await _bookingsRef.doc(bookingId).update({
      'userRating': rating,
      'userReview': review,
      'updatedAt': Timestamp.now(),
    });
  }
}
