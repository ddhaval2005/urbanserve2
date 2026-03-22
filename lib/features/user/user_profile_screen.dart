import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/constants/string_constants.dart';
import '../../config/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../providers/app_providers.dart';
import '../../providers/user_providers.dart';

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(StringConstants.profile, style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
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
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white24,
                    backgroundImage: userProfile?.photoUrl.isNotEmpty == true
                        ? CachedNetworkImageProvider(userProfile!.photoUrl)
                        : null,
                    child: userProfile?.photoUrl.isEmpty != false
                        ? const Icon(Icons.person,
                            size: 36, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userProfile?.displayName ?? 'User',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userProfile?.email ?? '',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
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
              title: StringConstants.switchToProvider,
              onTap: () async {
                final uid =
                    ref.read(authRepositoryProvider).currentUser?.uid;
                if (uid == null) return;
                await ref
                    .read(userRepositoryProvider)
                    .updateSelectedRole(uid, 'provider');

                final user = await ref
                    .read(userRepositoryProvider)
                    .getUserProfile(uid);
                if (!context.mounted) return;

                if (user?.isProviderSetupComplete == true) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRouter.providerMain, (r) => false);
                } else {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRouter.providerSetup, (r) => false);
                }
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
                    content: const Text('Are you sure you want to logout?'),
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
            Icon(Icons.chevron_right,
                color: AppColors.textHint, size: 20),
          ],
        ),
      ),
    );
  }
}