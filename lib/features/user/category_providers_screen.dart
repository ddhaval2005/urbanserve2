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

class CategoryProvidersScreen extends ConsumerWidget {
  final String category;

  const CategoryProvidersScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(providersByCategoryProvider(category));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(category, style: AppTextStyles.titleMedium),
      ),
      body: providers.when(
        data: (providerList) {
          if (providerList.isEmpty) {
            return const CustomErrorWidget(
              message: 'No providers available in this category yet.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: providerList.length,
            itemBuilder: (context, index) {
              final provider = providerList[index];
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
        error: (e, _) =>
            CustomErrorWidget(message: e.toString()),
      ),
    );
  }
}
