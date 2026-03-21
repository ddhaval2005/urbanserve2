import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/provider_model.dart';
import 'app_providers.dart';
import 'auth_providers.dart';

// User profile stream
final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).getUserProfileStream(user.uid);
});

// Favorite providers
final favoriteProvidersProvider = FutureProvider<List<ProviderModel>>((ref) async {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null || userProfile.favorites.isEmpty) return [];
  
  return ref.watch(userRepositoryProvider).getFavoriteProviders(userProfile.favorites);
});

// Is provider in favorites
final isFavoriteProvider = Provider.family<bool, String>((ref, providerId) {
  final userProfile = ref.watch(userProfileProvider).value;
  if (userProfile == null) return false;
  return userProfile.favorites.contains(providerId);
});
