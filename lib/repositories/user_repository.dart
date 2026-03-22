import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/provider_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  Future<void> createUserProfile(UserModel user) async {
    await _usersRef.doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<UserModel?> getUserProfileStream(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    await _usersRef.doc(uid).update(data);
  }

  Future<void> updateSelectedRole(String uid, String role) async {
    await _usersRef.doc(uid).update({
      'selectedRole': role,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> addToFavorites(String uid, String providerId) async {
    await _usersRef.doc(uid).update({
      'favorites': FieldValue.arrayUnion([providerId]),
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> removeFromFavorites(String uid, String providerId) async {
    await _usersRef.doc(uid).update({
      'favorites': FieldValue.arrayRemove([providerId]),
      'updatedAt': Timestamp.now(),
    });
  }

  Future<List<ProviderModel>> getFavoriteProviders(List<String> favoriteIds) async {
    if (favoriteIds.isEmpty) return [];

    try {
      final providerDocs = await _firestore
          .collection('providers')
          .where(FieldPath.documentId, whereIn: favoriteIds)
          .get();

      return providerDocs.docs
          .map((doc) => ProviderModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error fetching favorite providers: $e');
      return [];
    }
  }

  Future<void> updateFcmToken(String uid, String token) async {
    await _usersRef.doc(uid).update({
      'fcmToken': token,
      'updatedAt': Timestamp.now(),
    });
  }
}
