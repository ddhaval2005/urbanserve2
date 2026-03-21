import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/routes/app_router.dart';
import 'config/theme/app_colors.dart';
import 'config/theme/app_theme.dart';
import 'providers/theme_provider.dart';

class UrbanServeApp extends ConsumerWidget {
  const UrbanServeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(darkModeProvider);
    // Dynamically update colors BEFORE building the theme
    AppColors.isDarkMode = isDark;

    return MaterialApp(
      title: 'UrbanServe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, // Our customized Theme uses AppColors dynamically!
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
