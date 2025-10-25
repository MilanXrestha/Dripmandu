import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../core/services/geocoding_service.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_event.dart';
import '../screens/map_address_picker_screen.dart';

class EditAddressBottomSheet extends StatefulWidget {
  final AppLocalizations l10n;
  final AddressModel address;

  const EditAddressBottomSheet({
    super.key,
    required this.l10n,
    required this.address,
  });

  @override
  State<EditAddressBottomSheet> createState() => _EditAddressBottomSheetState();
}

class _EditAddressBottomSheetState extends State<EditAddressBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressLine1Controller;
  late TextEditingController _addressLine2Controller;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _postalCodeController;
  late bool _isDefault;

  // Store coordinates
  double? _selectedLatitude;
  double? _selectedLongitude;

  @override
  void initState() {
    super.initState();

    // Initialize with existing data
    _fullNameController = TextEditingController(text: widget.address.fullName);
    _phoneController = TextEditingController(text: widget.address.phoneNumber);
    _addressLine1Controller = TextEditingController(text: widget.address.addressLine1);
    _addressLine2Controller = TextEditingController(text: widget.address.addressLine2 ?? '');
    _cityController = TextEditingController(text: widget.address.city);
    _stateController = TextEditingController(text: widget.address.state);
    _postalCodeController = TextEditingController(text: widget.address.postalCode);
    _isDefault = widget.address.isDefault;

    // Initialize with existing coordinates
    _selectedLatitude = widget.address.latitude;
    _selectedLongitude = widget.address.longitude;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.l10n.editAddress,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: context.colors.textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),

              // Map Picker Button
              _buildMapPickerButton(context),

              // Form Fields
              _buildTextField(
                controller: _fullNameController,
                label: widget.l10n.fullName,
                icon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return widget.l10n.pleaseEnterFullName;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              _buildTextField(
                controller: _phoneController,
                label: widget.l10n.phoneNumber,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return widget.l10n.pleaseEnterPhoneNumber;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              _buildTextField(
                controller: _addressLine1Controller,
                label: widget.l10n.addressLine1,
                icon: Icons.home_outlined,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return widget.l10n.pleaseEnterAddress;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              _buildTextField(
                controller: _addressLine2Controller,
                label: '${widget.l10n.addressLine2} (${widget.l10n.optional})',
                icon: Icons.location_on_outlined,
              ),
              SizedBox(height: 16.h),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _cityController,
                      label: widget.l10n.city,
                      icon: Icons.location_city_outlined,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return widget.l10n.required;
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _buildTextField(
                      controller: _stateController,
                      label: widget.l10n.state,
                      icon: Icons.map_outlined,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return widget.l10n.required;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              _buildTextField(
                controller: _postalCodeController,
                label: widget.l10n.postalCode,
                icon: Icons.markunread_mailbox_outlined,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return widget.l10n.pleaseEnterPostalCode;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              CheckboxListTile(
                value: _isDefault,
                onChanged: (value) {
                  setState(() {
                    _isDefault = value ?? false;
                  });
                },
                title: Text(
                  widget.l10n.setAsDefaultAddress,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: context.colors.textPrimary,
                  ),
                ),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: context.colors.primary,
              ),
              SizedBox(height: 24.h),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _updateAddress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    widget.l10n.updateAddress,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Map Picker Button
  Widget _buildMapPickerButton(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Material(
        color: isDarkMode
            ? Colors.white.withOpacity(0.05)
            : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: () async {
            // Pass existing coordinates to map
            final initialLocation = _selectedLatitude != null && _selectedLongitude != null
                ? LatLng(_selectedLatitude!, _selectedLongitude!)
                : null;

            final result = await Navigator.push<GeocodingResult>(
              context,
              MaterialPageRoute(
                builder: (context) => MapAddressPickerScreen(
                  initialLocation: initialLocation,
                ),
              ),
            );

            if (result != null && mounted) {
              setState(() {
                _addressLine1Controller.text = result.addressLine1;
                _cityController.text = result.cityName;
                _stateController.text = result.stateName;
                _postalCodeController.text = result.postalCode;

                _selectedLatitude = result.coordinates.latitude;
                _selectedLongitude = result.coordinates.longitude;
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Location updated: ${result.cityName}'),
                  backgroundColor: context.colors.success,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: context.colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.map_outlined,
                    color: context.colors.primary,
                    size: 24.r,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedLatitude != null
                            ? '📍 ${widget.l10n.updateLocationOnMap}'
                            : '📍 ${widget.l10n.pickLocationOnMap}',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: context.colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        _selectedLatitude != null
                            ? 'Current: ${_selectedLatitude!.toStringAsFixed(4)}, ${_selectedLongitude!.toStringAsFixed(4)}'
                            : widget.l10n.orEnterManually,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16.r,
                  color: context.colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontSize: 14.sp),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20.r),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: context.colors.textSecondary.withOpacity(0.3),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: context.colors.textSecondary.withOpacity(0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: context.colors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(
            color: Colors.red,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 14.h,
        ),
      ),
    );
  }

  void _updateAddress() {
    if (_formKey.currentState!.validate()) {
      // Update with coordinates
      context.read<CustomerDataBloc>().add(
        UpdateAddressEvent(
          widget.address.copyWith(
            fullName: _fullNameController.text.trim(),
            phoneNumber: _phoneController.text.trim(),
            addressLine1: _addressLine1Controller.text.trim(),
            addressLine2: _addressLine2Controller.text.trim().isNotEmpty
                ? _addressLine2Controller.text.trim()
                : null,
            city: _cityController.text.trim(),
            state: _stateController.text.trim(),
            postalCode: _postalCodeController.text.trim(),
            country: 'Nepal',
            isDefault: _isDefault,
            latitude: _selectedLatitude,   // NEW
            longitude: _selectedLongitude, // NEW
            updatedAt: DateTime.now().toIso8601String(),
          ),
        ),
      );

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Address updated successfully'),
          backgroundColor: context.colors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}