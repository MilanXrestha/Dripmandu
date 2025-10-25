import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart'; // NEW
import '../../../../../core/di/injection_container.dart' as di;
import '../../../../../core/services/geocoding_service.dart'; // NEW
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_state.dart';
import '../../../main/presentation/bloc/customer_data_event.dart';
import '../bloc/checkout_bloc.dart';
import '../bloc/checkout_event.dart';
import '../bloc/checkout_state.dart';
import '../widgets/address_selector.dart';
import '../widgets/payment_method_selector.dart';
import '../widgets/order_summary_card.dart';
import 'map_address_picker_screen.dart'; // NEW

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return BlocProvider(
      create: (context) => di.sl<CheckoutBloc>()
        ..add(CheckoutLoadEvent(context.read<CartBloc>().state.cart)),
      child: BlocConsumer<CheckoutBloc, CheckoutState>(
        listener: (context, state) {
          if (state.status == CheckoutStatus.orderConfirmed) {
            
            context.pushReplacement('/order-success/${state.order?.id}');
          } else if (state.status == CheckoutStatus.stockError) {
            

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          color: Colors.white,
                          size: 20.r,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Stock Unavailable',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      state.errorMessage,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Your cart will be updated with available stock.',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                backgroundColor: Colors.orange.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                margin: EdgeInsets.all(16.w),
                padding: EdgeInsets.all(16.w),
                action: SnackBarAction(
                  label: 'View Cart',
                  textColor: Colors.white,
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    context.read<CartBloc>().add(const CartRefreshEvent());
                    context.pop();
                  },
                ),
                duration: const Duration(seconds: 6),
              ),
            );

            context.read<CartBloc>().add(const CartRefreshEvent());
          } else if (state.status == CheckoutStatus.error) {
            

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.white,
                      size: 20.r,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        state.errorMessage,
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),
                  ],
                ),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                margin: EdgeInsets.all(16.w),
                action: SnackBarAction(
                  label: 'OK',
                  textColor: Colors.white,
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  },
                ),
                duration: const Duration(seconds: 4),
              ),
            );
          }
        },
        builder: (context, state) {
          // ========================================
          // LOADING STATE - Order Creation Messages
          // ========================================
          if (state.status == CheckoutStatus.loading) {
            return _AutoPlayLoadingScreen(
              title: 'Creating Your Order',
              subtitle: 'Setting up everything for you',
              messages: const [
                LoadingMessage(
                  icon: Icons.inventory_2_outlined,
                  title: 'Checking Stock',
                  subtitle: 'Verifying product availability',
                  color: Colors.blue,
                ),
                LoadingMessage(
                  icon: Icons.location_on_outlined,
                  title: 'Validating Address',
                  subtitle: 'Confirming delivery location',
                  color: Colors.orange,
                ),
                LoadingMessage(
                  icon: Icons.receipt_long_outlined,
                  title: 'Preparing Order',
                  subtitle: 'Creating your order details',
                  color: Colors.green,
                ),
              ],
            );
          }

          // ========================================
          // PAYMENT PROCESSING STATE - Payment Messages
          // ========================================
          if (state.status == CheckoutStatus.paymentPending ||
              state.status == CheckoutStatus.paymentProcessing) {
            return _AutoPlayLoadingScreen(
              title: state.status == CheckoutStatus.paymentPending
                  ? 'Processing Payment'
                  : 'Verifying Payment',
              subtitle: 'Securing your transaction',
              messages: const [
                LoadingMessage(
                  icon: Icons.payment_outlined,
                  title: 'Connecting to Gateway',
                  subtitle: 'Establishing secure connection',
                  color: Colors.purple,
                ),
                LoadingMessage(
                  icon: Icons.verified_user_outlined,
                  title: 'Verifying Payment',
                  subtitle: 'Confirming transaction details',
                  color: Colors.teal,
                ),
                LoadingMessage(
                  icon: Icons.check_circle_outline,
                  title: 'Finalizing',
                  subtitle: 'Completing your order',
                  color: Colors.green,
                ),
              ],
            );
          }

          // MAIN CHECKOUT SCREEN
          return Scaffold(
            backgroundColor: context.colors.background,
            appBar: AppBar(
              title: Text(l10n.checkout),
              centerTitle: true,
              backgroundColor: context.colors.surface,
              foregroundColor: context.colors.textPrimary,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Address Selector from CustomerDataBloc
                        BlocBuilder<CustomerDataBloc, CustomerDataState>(
                          builder: (context, customerState) {
                            return AddressSelector(
                              addresses: customerState.addresses,
                              selectedAddress: state.selectedAddress,
                              onAddressSelected: (address) {
                                context.read<CheckoutBloc>().add(
                                  CheckoutSelectAddressEvent(address),
                                );
                              },
                              onAddNewAddress: () {
                                _showAddAddressBottomSheet(context, l10n);
                              },
                            );
                          },
                        ),
                        SizedBox(height: 16.h),
                        PaymentMethodSelector(
                          selectedMethod: state.selectedPaymentMethod,
                          onMethodSelected: (method) {
                            context.read<CheckoutBloc>().add(
                              CheckoutSelectPaymentMethodEvent(method),
                            );
                          },
                        ),
                        SizedBox(height: 16.h),
                        OrderSummaryCard(
                          subtotal: state.subtotal,
                          vat: state.vat,
                          total: state.total,
                          isNepali: isNepali,
                        ),
                        SizedBox(height: 120.h),
                      ],
                    ),
                  ),
                ),
                _buildPlaceOrderButton(context, state, l10n, isNepali),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaceOrderButton(
      BuildContext context,
      CheckoutState state,
      AppLocalizations l10n,
      bool isNepali,
      ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final locale = isNepali ? 'ne' : 'en';

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.totalAmount,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: context.colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      NumberFormatUtils.formatCurrency(state.total, locale),
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '${state.cart?.items.length ?? 0} ${l10n.items}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.canPlaceOrder
                    ? () {
                  context.read<CheckoutBloc>().add(
                    const CheckoutPlaceOrderEvent(),
                  );
                }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDarkMode ? Colors.white : Colors.black,
                  foregroundColor: isDarkMode ? Colors.black : Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade500,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 20.r,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      l10n.placeOrder,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (state.canPlaceOrder) ...[
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 12.r,
                    color: context.colors.textSecondary,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Secure checkout',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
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
}

// ========================================
// LOADING MESSAGE DATA CLASS
// ========================================
class LoadingMessage {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const LoadingMessage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}

// ========================================
// AUTOPLAY LOADING SCREEN WITH CAROUSEL
// ========================================
class _AutoPlayLoadingScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<LoadingMessage> messages;

  const _AutoPlayLoadingScreen({
    required this.title,
    required this.subtitle,
    required this.messages,
  });

  @override
  State<_AutoPlayLoadingScreen> createState() => _AutoPlayLoadingScreenState();
}

class _AutoPlayLoadingScreenState extends State<_AutoPlayLoadingScreen> {
  late PageController _pageController;
  late Timer _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);

    // Auto-play carousel every 2 seconds
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_currentPage < widget.messages.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),

            // Main Icon
            Container(
              width: 100.r,
              height: 100.r,
              decoration: BoxDecoration(
                color: context.colors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 50.r,
                color: context.colors.primary,
              ),
            ),

            SizedBox(height: 24.h),

            // Title
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 8.h),

            // Subtitle
            Text(
              widget.subtitle,
              style: TextStyle(
                fontSize: 14.sp,
                color: context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 40.h),

            // Carousel
            SizedBox(
              height: 190.h,
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.messages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final message = widget.messages[index];
                  final isActive = index == _currentPage;

                  return AnimatedScale(
                    scale: isActive ? 1.0 : 0.9,
                    duration: const Duration(milliseconds: 300),
                    child: AnimatedOpacity(
                      opacity: isActive ? 1.0 : 0.5,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 8.w),
                        padding: EdgeInsets.all(24.w),
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: isActive
                                ? message.color.withOpacity(0.3)
                                : context.colors.textSecondary.withOpacity(0.1),
                            width: isActive ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isActive
                                  ? message.color.withOpacity(0.1)
                                  : Colors.transparent,
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Icon with colored background
                            Container(
                              width: 70.r,
                              height: 70.r,
                              decoration: BoxDecoration(
                                color: message.color.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                message.icon,
                                size: 35.r,
                                color: message.color,
                              ),
                            ),

                            SizedBox(height: 20.h),

                            // Title
                            Text(
                              message.title,
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: context.colors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            SizedBox(height: 8.h),

                            // Subtitle
                            Text(
                              message.subtitle,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: context.colors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 24.h),

            // Page Indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.messages.length,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  width: _currentPage == index ? 24.w : 8.w,
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? widget.messages[index].color
                        : context.colors.textSecondary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
            ),

            SizedBox(height: 32.h),

            // Loading Indicator
            SizedBox(
              width: 40.w,
              height: 40.w,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  context.colors.primary,
                ),
              ),
            ),

            SizedBox(height: 16.h),

            // Please wait text
            Text(
              'Please wait, this may take a moment...',
              style: TextStyle(
                fontSize: 13.sp,
                color: context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ========================================
// ADD ADDRESS BOTTOM SHEET WITH MAP
// ========================================
class AddAddressBottomSheet extends StatefulWidget {
  final AppLocalizations l10n;

  const AddAddressBottomSheet({super.key, required this.l10n});

  @override
  State<AddAddressBottomSheet> createState() => _AddAddressBottomSheetState();
}

class _AddAddressBottomSheetState extends State<AddAddressBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressLine1Controller = TextEditingController();
  final _addressLine2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  bool _isDefault = false;

  // NEW - Store selected coordinates
  double? _selectedLatitude;
  double? _selectedLongitude;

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.l10n.addNewAddress,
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

              // NEW - Map Picker Button
              _buildMapPickerButton(context),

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
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveAddress,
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
                    widget.l10n.saveAddress,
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

  // NEW - Map Picker Button Widget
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
            // Navigate to map picker
            final result = await Navigator.push<GeocodingResult>(
              context,
              MaterialPageRoute(
                builder: (context) => MapAddressPickerScreen(
                  initialLocation: _selectedLatitude != null &&
                      _selectedLongitude != null
                      ? LatLng(_selectedLatitude!, _selectedLongitude!)
                      : null,
                ),
              ),
            );

            if (result != null && mounted) {
              // Auto-fill form fields
              setState(() {
                _addressLine1Controller.text = result.addressLine1;
                _cityController.text = result.cityName;
                _stateController.text = result.stateName;
                _postalCodeController.text = result.postalCode;

                // Store coordinates for saving later
                _selectedLatitude = result.coordinates.latitude;
                _selectedLongitude = result.coordinates.longitude;
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Location selected: ${result.cityName}'),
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
                        '📍 ${widget.l10n.pickLocationOnMap}',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: context.colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.l10n.orEnterManually,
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

  void _saveAddress() {
    if (_formKey.currentState!.validate()) {
      // Save to CustomerDataBloc with coordinates
      context.read<CustomerDataBloc>().add(
        AddAddressEvent(
          AddressModel(
            id: '', // Backend will generate
            userId: '',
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
            latitude: _selectedLatitude,
            longitude: _selectedLongitude,
            createdAt: DateTime.now().toIso8601String(),
            updatedAt: DateTime.now().toIso8601String(),
          ),
        ),
      );

      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Address added successfully'),
          backgroundColor: context.colors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}