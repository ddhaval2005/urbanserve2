import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/provider_card.dart';
import '../../core/widgets/loading_widget.dart';
import '../../providers/user_providers.dart';
import '../../providers/app_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteProvidersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Favorites', style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
      ),
      body: favoritesAsync.when(
        data: (providers) {
          if (providers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_outline,
                      size: 64, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  Text('No favorite providers yet',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text('Save providers you like for quick access.',
                      style: AppTextStyles.bodySmall),
                ],
              ),
            );
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              return await ref.refresh(favoriteProvidersProvider.future);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: providers.length,
              itemBuilder: (context, index) {
                final provider = providers[index];
              return ProviderCard(
                provider: provider,
                isFavorite: true,
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRouter.providerDetail,
                    arguments: provider.uid,
                  );
                },
                onFavorite: () async {
                  final uid =
                      ref.read(authRepositoryProvider).currentUser?.uid;
                  if (uid == null) return;
                  await ref
                      .read(userRepositoryProvider)
                      .removeFromFavorites(uid, provider.uid);
                  ref.invalidate(userProfileProvider);
                  ref.invalidate(favoriteProvidersProvider);
                },
              );
            },
          ),
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}