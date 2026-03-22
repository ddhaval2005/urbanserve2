import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/routes/app_router.dart';
import 'config/theme/app_colors.dart';
import 'config/theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_providers.dart';
import 'providers/app_providers.dart';

class UrbanServeApp extends ConsumerWidget {
  const UrbanServeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(darkModeProvider);
    AppColors.isDarkMode = isDark;

    // ✅ Sync FCM Token when user is logged in
    ref.listen(currentUserProvider, (previous, next) async {
      if (next != null) {
        final token = await ref.read(notificationServiceProvider).getToken();
        if (token != null) {
          debugPrint('FCM TOKEN: $token'); // ✅ Log the token to console
          await ref.read(userRepositoryProvider).updateFcmToken(next.uid, token);
        }
      }
    });

    return MaterialApp(
      title: 'UrbanServe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
