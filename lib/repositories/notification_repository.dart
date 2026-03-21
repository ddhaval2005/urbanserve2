import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final FirebaseFirestore _firestore;

  NotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notificationsRef =>
      _firestore.collection('notifications');

  Future<void> createNotification(NotificationModel notification) async {
    final docRef = _notificationsRef.doc();
    final newNotification =
        notification.copyWith(notificationId: docRef.id);
    await docRef.set(newNotification.toMap());
  }

  Stream<List<NotificationModel>> getUserNotifications(String userId) {
    return _notificationsRef
        .where('targetUserId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromMap(doc.data()))
            .toList());
  }

  Future<void> markAsRead(String notificationId) async {
    await _notificationsRef.doc(notificationId).update({
      'isRead': true,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> markAllAsRead(String userId) async {
    final batch = _firestore.batch();
    final unread = await _notificationsRef
        .where('targetUserId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    for (final doc in unread.docs) {
      batch.update(doc.reference, {
        'isRead': true,
        'updatedAt': Timestamp.now(),
      });
    }

    await batch.commit();
  }

  Future<int> getUnreadCount(String userId) async {
    final snapshot = await _notificationsRef
        .where('targetUserId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .count()
        .get();

    return snapshot.count ?? 0;
  }
}
