import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/provider_model.dart';
import 'app_providers.dart';
import 'auth_providers.dart';

// Provider profile stream (for the logged-in provider)
final providerProfileProvider = StreamProvider<ProviderModel?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref
      .watch(providerRepositoryProvider)
      .getProviderProfileStream(user.uid);
});

// Providers by category
final providersByCategoryProvider =
    FutureProvider.family<List<ProviderModel>, String>((ref, category) {
  return ref
      .watch(providerRepositoryProvider)
      .getProvidersByCategory(category);
});

// Search providers
final searchProvidersProvider =
    FutureProvider.family<List<ProviderModel>, String>((ref, query) {
  if (query.isEmpty) return [];
  return ref.watch(providerRepositoryProvider).searchProviders(query);
});

// Top rated providers
final topRatedProvidersProvider =
    FutureProvider<List<ProviderModel>>((ref) {
  return ref.watch(providerRepositoryProvider).getTopRatedProviders();
});

// Single provider by ID
final providerByIdProvider =
    FutureProvider.family<ProviderModel?, String>((ref, uid) {
  return ref.watch(providerRepositoryProvider).getProviderProfile(uid);
});
