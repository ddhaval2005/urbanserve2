import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/constants/string_constants.dart';
import '../../config/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/widgets/rating_stars.dart';
import '../../providers/app_providers.dart';
import '../../providers/provider_providers.dart';

class ProviderProfileScreen extends ConsumerWidget {
  const ProviderProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerAsync = ref.watch(providerProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(StringConstants.profile, style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
      ),
      body: providerAsync.when(
        data: (provider) {
          if (provider == null) return const LoadingWidget();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Profile card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white24,
                        backgroundImage: provider.photoUrl.isNotEmpty
                            ? CachedNetworkImageProvider(provider.photoUrl)
                            : null,
                        child: provider.photoUrl.isEmpty
                            ? const Icon(Icons.person,
                                size: 40, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        provider.name,
                        style: AppTextStyles.titleLarge.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        provider.serviceCategory,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          RatingStars(
                              rating: provider.rating,
                              size: 18,
                              filledColor: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            '${provider.rating} (${provider.totalReviews})',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Menu items
                _MenuItem(
                  icon: Icons.edit_outlined,
                  title: StringConstants.editProfile,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRouter.editProfile),
                ),
                _MenuItem(
                  icon: Icons.swap_horiz_rounded,
                  title: StringConstants.switchToUser,
                  onTap: () async {
                    final uid =
                        ref.read(authRepositoryProvider).currentUser?.uid;
                    if (uid == null) return;
                    await ref
                        .read(userRepositoryProvider)
                        .updateSelectedRole(uid, 'user');
                    if (!context.mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRouter.userMain, (r) => false);
                  },
                ),
                _MenuItem(
                  icon: Icons.notifications_outlined,
                  title: StringConstants.notifications,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRouter.notifications),
                ),
                _MenuItem(
                  icon: Icons.help_outline,
                  title: StringConstants.helpSupport,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRouter.helpSupport),
                ),
                _MenuItem(
                  icon: Icons.settings_outlined,
                  title: StringConstants.settings,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRouter.settings),
                ),
                const SizedBox(height: 16),
                _MenuItem(
                  icon: Icons.logout_rounded,
                  title: StringConstants.logout,
                  isDestructive: false,
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Logout'),
                        content:
                            const Text('Are you sure you want to logout?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text('Logout',
                                style: TextStyle(color: AppColors.primary)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref.read(authRepositoryProvider).signOut();
                      if (context.mounted) {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                            AppRouter.login, (r) => false);
                      }
                    }
                  },
                ),
                _MenuItem(
                  icon: Icons.delete_forever_rounded,
                  title: 'Delete Account',
                  isDestructive: true,
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Account'),
                        content: const Text(
                            'This action is permanent and cannot be undone. All your data will be securely erased. Are you sure you want to delete your account?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text('Delete',
                                style: TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      try {
                        await ref.read(authRepositoryProvider).deleteAccount();
                        if (context.mounted) {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                              AppRouter.login, (r) => false);
                        }
                      } catch (e) {
                        if (context.mounted) {
                          Helpers.showSnackBar(context, 'Error deleting account. You may need to login again first.', isError: true);
                        }
                      }
                    }
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon,
                color:
                    isDestructive ? AppColors.error : AppColors.textSecondary,
                size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDestructive ? AppColors.error : null,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textHint, size: 20),
          ],
        ),
      ),
    );
  }
}