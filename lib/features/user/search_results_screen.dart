import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/provider_card.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/error_widget.dart';
import '../../providers/provider_providers.dart';
import '../../providers/user_providers.dart';
import '../../providers/app_providers.dart';

class SearchResultsScreen extends ConsumerWidget {
  final String query;

  const SearchResultsScreen({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = query.isEmpty
        ? ref.watch(topRatedProvidersProvider)
        : ref.watch(searchProvidersProvider(query));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          query.isEmpty ? 'All Providers' : 'Results for "$query"',
          style: AppTextStyles.titleMedium,
        ),
      ),
      body: results.when(
        data: (providers) {
          if (providers.isEmpty) {
            return const CustomErrorWidget(
              message: 'No providers found matching your search.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: providers.length,
            itemBuilder: (context, index) {
              final provider = providers[index];
              final isFav = ref.watch(isFavoriteProvider(provider.uid));
              return ProviderCard(
                provider: provider,
                isFavorite: isFav,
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
                  if (isFav) {
                    await ref
                        .read(userRepositoryProvider)
                        .removeFromFavorites(uid, provider.uid);
                  } else {
                    await ref
                        .read(userRepositoryProvider)
                        .addToFavorites(uid, provider.uid);
                  }
                  ref.invalidate(userProfileProvider);
                },
              );
            },
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => CustomErrorWidget(
          message: e.toString(),
          onRetry: () => ref.refresh(searchProvidersProvider(query)),
        ),
      ),
    );
  }
}
