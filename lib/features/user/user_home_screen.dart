import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/constants/app_constants.dart';
import '../../config/constants/string_constants.dart';
import '../../config/routes/app_router.dart';
import '../../core/widgets/category_card.dart';
import '../../core/widgets/provider_card.dart';
import '../../core/widgets/loading_widget.dart';
import '../../providers/provider_providers.dart';
import '../../providers/user_providers.dart';
import '../../providers/app_providers.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key});

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider).value;
    final topProviders = ref.watch(topRatedProvidersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            // Refresh the top rated providers
            return await ref.refresh(topRatedProvidersProvider.future);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, ${userProfile?.displayName.split(' ').first ?? 'there'} 👋',
                                style: AppTextStyles.headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'What service do you need today?',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRouter.notifications),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.shadow,
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Icon(Icons.notifications_outlined,
                                color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Search bar
                    GestureDetector(
                      onTap: () {
                        showSearch(
                          context: context,
                          delegate: _ServiceSearchDelegate(ref),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded,
                                color: AppColors.textHint),
                            const SizedBox(width: 12),
                            Text(
                              StringConstants.searchServices,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textHint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Categories header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                child: Text(StringConstants.categories,
                    style: AppTextStyles.titleLarge),
              ),
            ),

            // Categories grid
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final category = AppConstants.serviceCategories[index];
                    return CategoryCard(
                      name: category['name'] as String,
                      icon: category['icon'] as IconData,
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRouter.categoryProviders,
                          arguments: category['name'],
                        );
                      },
                    );
                  },
                  childCount: AppConstants.serviceCategories.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
              ),
            ),

            // Top rated header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(StringConstants.topRated,
                        style: AppTextStyles.titleLarge),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRouter.searchResults,
                        arguments: '',
                      ),
                      child: Text(
                        StringConstants.seeAll,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Top rated providers list
            topProviders.when(
              data: (providers) {
                if (providers.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Text('No providers available yet'),
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final provider = providers[index];
                        final isFav = ref.watch(
                            isFavoriteProvider(provider.uid));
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
                            final uid = ref
                                .read(authRepositoryProvider)
                                .currentUser
                                ?.uid;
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
                            ref.invalidate(favoriteProvidersProvider);
                          },
                        );
                      },
                      childCount: providers.length,
                    ),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: LoadingWidget(),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(child: Text('Error: $e')),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
        ),
      ),
    );
  }
}

class _ServiceSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;

  _ServiceSearchDelegate(this.ref);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Use the context from the Navigator specifically
        Navigator.of(context).pushReplacementNamed(
          AppRouter.searchResults,
          arguments: query,
        );
      });
      return const Center(child: CircularProgressIndicator());
    }
    return const SizedBox.shrink();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final categories = AppConstants.serviceCategories
        .where((c) =>
            (c['name'] as String).toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return ListTile(
          leading: Icon(cat['icon'] as IconData, color: AppColors.primary),
          title: Text(cat['name'] as String),
          onTap: () {
            Navigator.of(context).pushNamed(
              AppRouter.categoryProviders,
              arguments: cat['name'],
            );
          },
        );
      },
    );
  }
}