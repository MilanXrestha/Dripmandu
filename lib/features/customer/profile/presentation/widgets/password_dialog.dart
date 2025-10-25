import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/utils/validation_service.dart';
import '../../../../../generated/app_localizations.dart';
import '../bloc/profile/profile_edit_bloc.dart';
import '../bloc/profile/profile_edit_event.dart';
import '../bloc/profile/profile_edit_state.dart';

class PasswordDialog extends StatefulWidget {
  final bool hasPassword;

  const PasswordDialog({
    super.key,
    required this.hasPassword,
  });

  @override
  State<PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<PasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: BlocListener<ProfileEditBloc, ProfileEditState>(
        listener: (context, state) {
          if (state is ProfileEditSuccess) {
            Navigator.pop(context);
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.hasPassword
                      ? l10n.updatePassword
                      : l10n.addPassword,
                  style: AppTextStyles.h5.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  widget.hasPassword
                      ? l10n.updatePasswordDescription
                      : l10n.addPasswordDescription,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                SizedBox(height: 24.h),

                // Old Password (only if user has password)
                if (widget.hasPassword) ...[
                  _buildPasswordField(
                    controller: _oldPasswordController,
                    label: l10n.oldPassword,
                    obscureText: _obscureOldPassword,
                    onToggle: () => setState(() =>
                    _obscureOldPassword = !_obscureOldPassword),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return l10n.oldPasswordRequired;
                      }
                      return null;
                    },
                    colors: colors,
                  ),
                  SizedBox(height: 16.h),
                ],

                // New Password
                _buildPasswordField(
                  controller: _newPasswordController,
                  label: l10n.newPassword,
                  obscureText: _obscureNewPassword,
                  onToggle: () => setState(() =>
                  _obscureNewPassword = !_obscureNewPassword),
                  validator: (value) => ValidationService.validatePassword(
                    context,
                    value,
                  ),
                  colors: colors,
                ),
                SizedBox(height: 16.h),

                // Confirm Password
                _buildPasswordField(
                  controller: _confirmPasswordController,
                  label: l10n.confirmPassword,
                  obscureText: _obscureConfirmPassword,
                  onToggle: () => setState(() =>
                  _obscureConfirmPassword = !_obscureConfirmPassword),
                  validator: (value) => ValidationService.validateConfirmPassword(
                    context,
                    value,
                    _newPasswordController.text,
                  ),
                  colors: colors,
                ),
                SizedBox(height: 24.h),

                // Buttons
                BlocBuilder<ProfileEditBloc, ProfileEditState>(
                  builder: (context, state) {
                    final isLoading = state is ProfileEditLoading;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.pop(context),
                          child: Text(
                            l10n.cancel,
                            style: AppTextStyles.buttonMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        ElevatedButton(
                          onPressed: isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.surface,
                            padding: EdgeInsets.symmetric(
                              horizontal: 24.w,
                              vertical: 12.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: isLoading
                              ? SizedBox(
                            height: 16.h,
                            width: 16.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colors.surface,
                              ),
                            ),
                          )
                              : Text(
                            widget.hasPassword ? l10n.update : l10n.add,
                            style: AppTextStyles.buttonMedium.copyWith(
                              color: colors.surface,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    required colors,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      style: AppTextStyles.bodyLarge.copyWith(
        color: colors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: colors.textSecondary,
        ),
        prefixIcon: Icon(Icons.lock_outline, color: colors.primary),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: colors.textSecondary,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: colors.background,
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

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (widget.hasPassword) {
        context.read<ProfileEditBloc>().add(
          UpdatePasswordEvent(
            oldPassword: _oldPasswordController.text,
            newPassword: _newPasswordController.text,
          ),
        );
      } else {
        context.read<ProfileEditBloc>().add(
          AddPasswordEvent(
            newPassword: _newPasswordController.text,
          ),
        );
      }
    }
  }
}