import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(darkModeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Settings', style: AppTextStyles.titleMedium),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SettingItem(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: isDarkMode,
              onChanged: (v) {
                ref.read(darkModeProvider.notifier).state = v;
              },
            ),
          ),
          _SettingItem(
            icon: Icons.notifications_outlined,
            title: 'Push Notifications',
            trailing: Switch(
              value: true,
              onChanged: (v) {},
            ),
          ),
          _SettingItem(
            icon: Icons.language_outlined,
            title: 'Language',
            trailing:
                Text('English', style: AppTextStyles.bodySmall),
          ),
          _SettingItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            trailing: Icon(Icons.chevron_right,
                size: 20, color: AppColors.textHint),
          ),
          _SettingItem(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            trailing: Icon(Icons.chevron_right,
                size: 20, color: AppColors.textHint),
          ),
          _SettingItem(
            icon: Icons.info_outline,
            title: 'About',
            trailing: Text('v1.0.0', style: AppTextStyles.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget trailing;

  const _SettingItem({
    required this.icon,
    required this.title,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title, style: AppTextStyles.bodyMedium),
          ),
          trailing,
        ],
      ),
    );
  }
}