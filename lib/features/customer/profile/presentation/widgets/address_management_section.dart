import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_event.dart';
import '../../../main/presentation/bloc/customer_data_state.dart';
import '../../../checkout/presentation/screens/checkout_screen.dart';
import '../../../checkout/presentation/widgets/edit_address_bottom_sheet.dart';

class AddressManagementSection extends StatelessWidget {
  const AddressManagementSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<CustomerDataBloc, CustomerDataState>(
      builder: (context, state) {
        final isLoading = state.status == CustomerDataStatus.loading &&
            state.addresses.isEmpty;

        if (isLoading) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.h),
              child: CircularProgressIndicator(color: colors.primary),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add Button
            TextButton.icon(
              onPressed: () => _showAddAddressBottomSheet(context, l10n),
              icon: Icon(Icons.add_circle_outline, size: 18.r),
              label: Text(l10n.addNewAddress),
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
              ),
            ),
            SizedBox(height: 12.h),

            // Address List
            if (state.addresses.isEmpty)
              _buildEmptyState(context, colors, l10n)
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.addresses.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final address = state.addresses[index];
                  return _buildAddressCard(
                    context,
                    address,
                    colors,
                    l10n,
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(
      BuildContext context,
      colors,
      AppLocalizations l10n,
      ) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colors.textSecondary.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 48.r,
            color: colors.textSecondary,
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.noAddressFound,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          TextButton(
            onPressed: () => _showAddAddressBottomSheet(context, l10n),
            child: Text(l10n.addFirstAddress),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(
      BuildContext context,
      AddressModel address,
      colors,
      AppLocalizations l10n,
      ) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: address.isDefault
              ? colors.primary.withOpacity(0.5)
              : colors.textSecondary.withOpacity(0.2),
          width: address.isDefault ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        address.fullName,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (address.isDefault) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          l10n.defaultAddress,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                            color: colors.surface,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: colors.textSecondary),
                onSelected: (value) {
                  switch (value) {
                    case 'default':
                      _setAsDefault(context, address, l10n, colors);
                      break;
                    case 'edit':
                      _editAddress(context, address, l10n);
                      break;
                    case 'delete':
                      _deleteAddress(context, address, l10n, colors);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  if (!address.isDefault)
                    PopupMenuItem(
                      value: 'default',
                      child: Row(
                        children: [
                          Icon(Icons.star_outline, size: 18.sp),
                          SizedBox(width: 8.w),
                          Text(l10n.setAsDefault),
                        ],
                      ),
                    ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18.sp),
                        SizedBox(width: 8.w),
                        Text(l10n.edit),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline,
                            size: 18.sp, color: colors.error),
                        SizedBox(width: 8.w),
                        Text(l10n.delete,
                            style: TextStyle(color: colors.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            address.phoneNumber,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            address.displayAddress,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddAddressBottomSheet(
      BuildContext context,
      AppLocalizations l10n,
      ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => BlocProvider.value(
        value: context.read<CustomerDataBloc>(),
        child: AddAddressBottomSheet(l10n: l10n),
      ),
    );
  }

  void _setAsDefault(
      BuildContext context,
      AddressModel address,
      AppLocalizations l10n,
      colors,
      ) {
    context.read<CustomerDataBloc>().add(
      SetDefaultAddressEvent(address.id),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.defaultAddressSet),
        backgroundColor: colors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _editAddress(
      BuildContext context,
      AddressModel address,
      AppLocalizations l10n,
      ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => BlocProvider.value(
        value: context.read<CustomerDataBloc>(),
        child: EditAddressBottomSheet(
          l10n: l10n,
          address: address,
        ),
      ),
    );
  }

  void _deleteAddress(
      BuildContext context,
      AddressModel address,
      AppLocalizations l10n,
      colors,
      ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          l10n.deleteAddress,
          style: AppTextStyles.h5.copyWith(
            color: colors.textPrimary,
          ),
        ),
        content: Text(
          l10n.deleteAddressConfirmation,
          style: AppTextStyles.bodyMedium.copyWith(
            color: colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              l10n.cancel,
              style: AppTextStyles.buttonMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);

              context.read<CustomerDataBloc>().add(
                DeleteAddressEvent(address.id),
              );

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.addressDeleted),
                  backgroundColor: colors.success,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              l10n.delete,
              style: AppTextStyles.buttonMedium.copyWith(
                color: colors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}