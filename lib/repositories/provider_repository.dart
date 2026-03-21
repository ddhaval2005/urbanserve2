import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/provider_model.dart';

class ProviderRepository {
  final FirebaseFirestore _firestore;

  ProviderRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _providersRef =>
      _firestore.collection('providers');

  Future<void> createProviderProfile(ProviderModel provider) async {
    await _providersRef.doc(provider.uid).set(provider.toMap());
  }

  Future<ProviderModel?> getProviderProfile(String uid) async {
    final doc = await _providersRef.doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return ProviderModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<ProviderModel?> getProviderProfileStream(String uid) {
    return _providersRef.doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return ProviderModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  Future<void> updateProviderProfile(
      String uid, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.now();
    await _providersRef.doc(uid).update(data);
  }

  Future<void> toggleAvailability(String uid, bool isAvailable) async {
    await _providersRef.doc(uid).update({
      'isAvailable': isAvailable,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<List<ProviderModel>> getProvidersByCategory(String category) async {
    final querySnapshot = await _providersRef
        .where('serviceCategory', isEqualTo: category)
        .get();

    return querySnapshot.docs
        .map((doc) => ProviderModel.fromMap(doc.data()))
        .toList();
  }

  Future<List<ProviderModel>> searchProviders(String query) async {
    final lowerQuery = query.toLowerCase();

    // Search by name (starts with)
    final querySnapshot = await _providersRef.get();

    return querySnapshot.docs
        .map((doc) => ProviderModel.fromMap(doc.data()))
        .where((provider) =>
            provider.name.toLowerCase().contains(lowerQuery) ||
            provider.serviceCategory.toLowerCase().contains(lowerQuery) ||
            provider.subServices
                .any((s) => s.toLowerCase().contains(lowerQuery)))
        .toList();
  }

  Future<List<ProviderModel>> getTopRatedProviders({int limit = 10}) async {
    final querySnapshot = await _providersRef
        .orderBy('rating', descending: true)
        .limit(limit)
        .get();

    return querySnapshot.docs
        .map((doc) => ProviderModel.fromMap(doc.data()))
        .toList();
  }

  Future<List<ProviderModel>> getAllProviders() async {
    final querySnapshot = await _providersRef.get();
    return querySnapshot.docs
        .map((doc) => ProviderModel.fromMap(doc.data()))
        .toList();
  }
}
