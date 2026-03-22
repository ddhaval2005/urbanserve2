import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong2.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../config/routes/app_router.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../providers/app_providers.dart';
import '../../providers/user_providers.dart';
import '../../providers/provider_providers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  File? _imageFile;
  LatLng? _selectedLocation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(userProfileProvider).value;
      if (user != null) {
        _nameController.text = user.displayName;
        _phoneController.text = user.phone;
        _addressController.text = user.address;
        if (user.latitude != null && user.longitude != null) {
          _selectedLocation = LatLng(user.latitude!, user.longitude!);
        }
      }
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final uid = ref.read(authRepositoryProvider).currentUser!.uid;
      final updates = <String, dynamic>{
        'displayName': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'latitude': _selectedLocation?.latitude,
        'longitude': _selectedLocation?.longitude,
      };

      // Upload image if changed
      if (_imageFile != null) {
        final url = await ref
            .read(storageRepositoryProvider)
            .uploadProfileImage(uid, _imageFile!);
        updates['photoUrl'] = url;
      }

      // Update user profile
      await ref.read(userRepositoryProvider).updateUserProfile(uid, updates);

      // Also update provider profile if it exists (Bug #5 fix)
      try {
        final providerRepo = ref.read(providerRepositoryProvider);
        final providerProfile = await providerRepo.getProviderProfile(uid);
        if (providerProfile != null) {
          final providerUpdates = <String, dynamic>{
            'name': _nameController.text.trim(),
            'phone': _phoneController.text.trim(),
            'address': _addressController.text.trim(),
            'latitude': _selectedLocation?.latitude,
            'longitude': _selectedLocation?.longitude,
          };
          if (updates.containsKey('photoUrl')) {
            providerUpdates['photoUrl'] = updates['photoUrl'];
          }
          await providerRepo.updateProviderProfile(uid, providerUpdates);
        }
      } catch (_) {
        // Provider profile may not exist, that's fine
      }

      if (!mounted) return;
      Helpers.showSnackBar(context, 'Profile updated successfully!');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) Helpers.showSnackBar(context, 'Failed to update profile. Please try again.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProfileProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Edit Profile', style: AppTextStyles.titleMedium),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.surfaceVariant,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (user?.photoUrl.isNotEmpty == true
                                  ? CachedNetworkImageProvider(user!.photoUrl)
                                  : null)
                              as ImageProvider?,
                      child: _imageFile == null &&
                              (user?.photoUrl.isEmpty ?? true)
                          ? Icon(Icons.person,
                              size: 50, color: AppColors.textHint)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt,
                            size: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _nameController,
                hintText: 'Full Name',
                prefixIcon: Icons.person_outline,
                validator: Validators.validateName,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                hintText: 'Phone Number',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                hintText: 'Address',
                prefixIcon: Icons.location_on_outlined,
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    final result = await Navigator.of(context).pushNamed(
                      AppRouter.addressPicker,
                      arguments: _selectedLocation,
                    );
                    if (result is LatLng) {
                      setState(() => _selectedLocation = result);
                      Helpers.showSnackBar(context, 'Location updated from map!');
                    }
                  },
                  icon: Icon(
                    _selectedLocation != null
                        ? Icons.location_on
                        : Icons.map_outlined,
                    size: 18,
                  ),
                  label: Text(
                    _selectedLocation != null
                        ? 'Location Selected'
                        : 'Pick on Map',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'Save Changes',
                onPressed: _save,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}