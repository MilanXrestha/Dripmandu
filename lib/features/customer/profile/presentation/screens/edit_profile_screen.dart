import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/utils/validation_service.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../bloc/profile/profile_edit_bloc.dart';
import '../bloc/profile/profile_edit_event.dart';
import '../bloc/profile/profile_edit_state.dart';
import '../cubit/user_profile_cubit.dart';
import '../utils/image_picker_helper.dart';
import '../widgets/address_management_section.dart';
import '../widgets/password_dialog.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  File? _selectedImage;
  String? _currentPhotoUrl;
  bool _hasPassword = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();

    // Load current user data
    final state = context.read<UserProfileCubit>().state;
    if (state.status == UserProfileStatus.loaded && state.user != null) {
      _nameController.text = state.user!.fullName ?? '';
      _emailController.text = state.user!.email ?? '';
      _phoneController.text = state.user!.phone ?? '';
      _currentPhotoUrl = state.user!.photoUrl;
    }

    // Check password provider
    context.read<ProfileEditBloc>().add(CheckPasswordProviderEvent());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.editProfile,
          style: AppTextStyles.h4.copyWith(
            color: colors.textPrimary,
          ),
        ),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<ProfileEditBloc, ProfileEditState>(
            listener: (context, state) {
              if (state is ProfileEditError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: colors.error,
                  ),
                );
              } else if (state is ProfileEditImageUploadSuccess) {
                // Image upload success - DON'T POP, just refresh and show message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.profilePictureUpdated),
                    backgroundColor: colors.success,
                  ),
                );
                // Refresh user profile to show new image
                context.read<UserProfileCubit>().refreshUserProfile();
                // Update current photo URL
                setState(() {
                  _currentPhotoUrl = state.imageUrl;
                  _selectedImage = null;
                });
              } else if (state is ProfileEditSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: colors.success,
                  ),
                );

                // Refresh user profile
                context.read<UserProfileCubit>().refreshUserProfile();

                // Only pop if shouldPop is true
                if (state.shouldPop) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (mounted) context.pop();
                  });
                }
              } else if (state is PasswordProviderChecked) {
                setState(() {
                  _hasPassword = state.hasPassword;
                });
              }
            },
          ),
        ],
        child: BlocBuilder<UserProfileCubit, UserProfileState>(
          builder: (context, state) {
            if (state.status != UserProfileStatus.loaded || state.user == null) {
              return Center(
                child: CircularProgressIndicator(color: colors.primary),
              );
            }

            final user = state.user!;

            return SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Picture
                    _buildProfilePicture(user, colors, l10n),
                    SizedBox(height: 32.h),

                    // Personal Information Section
                    _buildSectionTitle(l10n.personalInformation, colors),
                    SizedBox(height: 16.h),

                    // Full Name Field
                    _buildTextField(
                      controller: _nameController,
                      label: l10n.fullName,
                      icon: Icons.person_outline,
                      validator: (value) => ValidationService.validateUsername(context, value),
                      colors: colors,
                    ),
                    SizedBox(height: 16.h),

                    // Email Field
                    _buildTextField(
                      controller: _emailController,
                      label: l10n.email,
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => ValidationService.validateEmail(context, value),
                      colors: colors,
                    ),
                    SizedBox(height: 16.h),

                    // Phone Field
                    _buildTextField(
                      controller: _phoneController,
                      label: l10n.phone,
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (value) => ValidationService.validatePhone(context, value),
                      colors: colors,
                    ),
                    SizedBox(height: 24.h),

                    // Security Section
                    _buildSectionTitle(l10n.security, colors),
                    SizedBox(height: 16.h),

                    // Password Button
                    _buildPasswordButton(colors, l10n),
                    SizedBox(height: 24.h),

                    // Address Section
                    _buildSectionTitle(l10n.deliveryAddresses, colors),
                    SizedBox(height: 16.h),

                    // Address Management Section
                    const AddressManagementSection(),
                    SizedBox(height: 32.h),

                    // Save Button
                    BlocBuilder<ProfileEditBloc, ProfileEditState>(
                      builder: (context, editState) {
                        final isLoading = editState is ProfileEditLoading;

                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primary,
                              foregroundColor: colors.surface,
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              disabledBackgroundColor:
                              colors.primary.withOpacity(0.5),
                            ),
                            child: isLoading
                                ? SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  colors.surface,
                                ),
                              ),
                            )
                                : Text(
                              l10n.save,
                              style: AppTextStyles.buttonLarge.copyWith(
                                color: colors.surface,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, AppColors colors) {
    return Text(
      title,
      style: AppTextStyles.h6.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildProfilePicture(UserModel user, AppColors colors, AppLocalizations l10n) {
    return Center(
      child: Stack(
        children: [
          BlocBuilder<ProfileEditBloc, ProfileEditState>(
            builder: (context, state) {
              final isUploading = state is ProfileEditImageUploading;

              return Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 60.r,
                    backgroundColor: colors.surface,
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : (_currentPhotoUrl != null && _currentPhotoUrl!.isNotEmpty
                        ? NetworkImage(_currentPhotoUrl!)
                        : null) as ImageProvider?,
                    child: _selectedImage == null &&
                        (_currentPhotoUrl == null || _currentPhotoUrl!.isEmpty)
                        ? Icon(
                      Icons.person,
                      size: 60.sp,
                      color: colors.primary,
                    )
                        : null,
                  ),
                  if (isUploading)
                    Container(
                      width: 120.r,
                      height: 120.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.5),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          value: state.progress,
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors.surface,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () => _showImageSourceDialog(context, user.id, l10n),
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.background,
                    width: 3,
                  ),
                ),
                child: Icon(
                  Icons.camera_alt,
                  size: 20.sp,
                  color: colors.surface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordButton(AppColors colors, AppLocalizations l10n) {
    return InkWell(
      onTap: () => _showPasswordDialog(context),
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: colors.textSecondary.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.lock_outline,
                size: 24.sp,
                color: colors.primary,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.password,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    l10n.managePassword,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: colors.textSecondary,
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required AppColors colors,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTextStyles.bodyLarge.copyWith(
        color: colors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: colors.textSecondary,
        ),
        prefixIcon: Icon(icon, color: colors.primary),
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: colors.textSecondary.withOpacity(0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: colors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: colors.error,
          ),
        ),
      ),
    );
  }

  void _showImageSourceDialog(BuildContext context, String userId, AppLocalizations l10n) {
    final colors = context.colors;

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 20.h),
                decoration: BoxDecoration(
                  color: colors.textSecondary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),

              // Gallery Option
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.photo_library,
                    color: colors.primary,
                    size: 24.sp,
                  ),
                ),
                title: Text(
                  l10n.chooseFromGallery,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImage(ImageSource.gallery, userId);
                },
              ),

              SizedBox(height: 8.h),

              // Camera Option
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.camera_alt,
                    color: colors.primary,
                    size: 24.sp,
                  ),
                ),
                title: Text(
                  l10n.takePhoto,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImage(ImageSource.camera, userId);
                },
              ),

              // Remove Photo Option
              if (_currentPhotoUrl != null && _currentPhotoUrl!.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Divider(color: colors.textSecondary.withOpacity(0.2)),
                SizedBox(height: 8.h),
                ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: colors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.delete,
                      color: colors.error,
                      size: 24.sp,
                    ),
                  ),
                  title: Text(
                    l10n.removePhoto,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDeletePhoto(l10n);
                  },
                ),
              ],

              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source, String userId) async {
    try {
      final pickedImage = await ImagePickerHelper.pickAndCropImage(
        context: context,
        source: source,
      );

      if (pickedImage != null) {
        setState(() {
          _selectedImage = pickedImage;
        });

        // Upload image immediately
        if (mounted) {
          context.read<ProfileEditBloc>().add(
            UploadProfilePictureEvent(
              imageFile: pickedImage,
              userId: userId,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to select image: $e'),
            backgroundColor: context.colors.error,
          ),
        );
      }
    }
  }

  void _confirmDeletePhoto(AppLocalizations l10n) {
    final colors = context.colors;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          l10n.removePhoto,
          style: AppTextStyles.h5.copyWith(
            color: colors.textPrimary,
          ),
        ),
        content: Text(
          l10n.removePhotoConfirmation,
          style: AppTextStyles.bodyMedium.copyWith(
            color: colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.cancel,
              style: AppTextStyles.buttonMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _selectedImage = null;
                _currentPhotoUrl = null;
              });

              // Update on backend to remove photo
              final state = context.read<UserProfileCubit>().state;
              if (state.user != null) {
                context.read<ProfileEditBloc>().add(
                  UpdateProfileEvent(
                    userId: state.user!.id,
                    fullName: _nameController.text,
                    email: _emailController.text,
                    phone: _phoneController.text,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              l10n.remove,
              style: AppTextStyles.buttonMedium.copyWith(
                color: colors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ProfileEditBloc>(),
        child: PasswordDialog(hasPassword: _hasPassword),
      ),
    );
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final state = context.read<UserProfileCubit>().state;
      if (state.user != null) {
        context.read<ProfileEditBloc>().add(
          UpdateProfileEvent(
            userId: state.user!.id,
            fullName: _nameController.text,
            email: _emailController.text,
            phone: _phoneController.text,
          ),
        );
      }
    }
  }
}