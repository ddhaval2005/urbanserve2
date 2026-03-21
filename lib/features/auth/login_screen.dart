import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/constants/string_constants.dart';
import '../../config/routes/app_router.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../providers/app_providers.dart';
import '../../models/user_model.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> _signInWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithEmail(
            _emailController.text.trim(),
            _passwordController.text,
          );
      if (!mounted) return;

      // Check if user has a role selected
      final uid = ref.read(authRepositoryProvider).currentUser!.uid;
      final userProfile =
          await ref.read(userRepositoryProvider).getUserProfile(uid);

      if (!mounted) return;

      if (userProfile == null || userProfile.selectedRole.isEmpty) {
        Navigator.of(context).pushReplacementNamed(AppRouter.roleSelection);
      } else if (userProfile.selectedRole == 'provider') {
        if (userProfile.isProviderSetupComplete) {
          Navigator.of(context).pushReplacementNamed(AppRouter.providerMain);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRouter.providerSetup);
        }
      } else {
        Navigator.of(context).pushReplacementNamed(AppRouter.userMain);
      }
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, e.toString(), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final credential =
          await ref.read(authRepositoryProvider).signInWithGoogle();
      if (credential == null) {
        setState(() => _isLoading = false);
        return;
      }
      if (!mounted) return;

      final uid = credential.user!.uid;
      var userProfile =
          await ref.read(userRepositoryProvider).getUserProfile(uid);

      if (userProfile == null) {
        // Create user profile
        final newUser = UserModel(
          uid: uid,
          email: credential.user!.email ?? '',
          displayName: credential.user!.displayName ?? '',
          photoUrl: credential.user!.photoURL ?? '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await ref.read(userRepositoryProvider).createUserProfile(newUser);
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(AppRouter.roleSelection);
      } else if (userProfile.selectedRole.isEmpty) {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(AppRouter.roleSelection);
      } else if (userProfile.selectedRole == 'provider') {
        if (!mounted) return;
        if (userProfile.isProviderSetupComplete) {
          Navigator.of(context).pushReplacementNamed(AppRouter.providerMain);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRouter.providerSetup);
        }
      } else {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(AppRouter.userMain);
      }
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, e.toString(), isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                // Logo
                Center(
                  child: Image.asset(
                    'assets/images/logo.png',
                    height: 80,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 24),
                // Header
                Text('Welcome Back! 👋', style: AppTextStyles.headlineLarge),
                const SizedBox(height: 8),
                Text(
                  'Sign in to continue',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 40),
                // Email
                CustomTextField(
                  controller: _emailController,
                  hintText: StringConstants.email,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 16),
                // Password
                CustomTextField(
                  controller: _passwordController,
                  hintText: StringConstants.password,
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  validator: Validators.validatePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                // Forgot password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context)
                          .pushNamed(AppRouter.forgotPassword);
                    },
                    child: Text(
                      StringConstants.forgotPassword,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Sign in button
                CustomButton(
                  text: StringConstants.signIn,
                  onPressed: _signInWithEmail,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 24),
                // Divider
                Row(
                  children: [
                    Expanded(child: Divider(color: AppColors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        StringConstants.orContinueWith,
                        style: AppTextStyles.caption,
                      ),
                    ),
                    Expanded(child: Divider(color: AppColors.border)),
                  ],
                ),
                const SizedBox(height: 24),
                // Google sign in
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                    label: Text(
                      StringConstants.signInWithGoogle,
                      style: AppTextStyles.labelLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Register link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      StringConstants.dontHaveAccount,
                      style: AppTextStyles.bodySmall,
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context)
                            .pushReplacementNamed(AppRouter.register);
                      },
                      child: Text(
                        StringConstants.signUp,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}