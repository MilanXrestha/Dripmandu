import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import 'glassmorphic_button.dart';

class PhoneAuthDialog extends StatefulWidget {
  final bool isDarkMode;

  const PhoneAuthDialog({
    super.key,
    required this.isDarkMode,
  });

  @override
  State<PhoneAuthDialog> createState() => _PhoneAuthDialogState();
}

class _PhoneAuthDialogState extends State<PhoneAuthDialog>
    with SingleTickerProviderStateMixin {
  final _countryCodeController = TextEditingController(text: '+977');
  final _phoneNumberController = TextEditingController();
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());
  final List<TextEditingController> _otpDigitControllers =
  List.generate(6, (_) => TextEditingController());

  String? _verificationId;
  bool _isOtpSent = false;
  String? _phoneError;
  String? _otpError;
  bool _isLoading = false;

  Timer? _timer;
  int _countdown = 60;
  bool _canResend = false;

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    for (int i = 0; i < 6; i++) {
      _otpDigitControllers[i].addListener(() {
        _onOtpDigitChanged(i);
      });
    }
  }

  @override
  void dispose() {
    _countryCodeController.dispose();
    _phoneNumberController.dispose();
    _timer?.cancel();
    _animationController.dispose();

    for (int i = 0; i < 6; i++) {
      _otpDigitControllers[i].dispose();
      _otpFocusNodes[i].dispose();
    }

    super.dispose();
  }

  void _onOtpDigitChanged(int index) {
    if (_otpDigitControllers[index].text.length == 1) {
      if (index < 5) {
        _otpFocusNodes[index + 1].requestFocus();
      } else {
        _otpFocusNodes[index].unfocus();
        String otp =
        _otpDigitControllers.map((controller) => controller.text).join();
        if (otp.length == 6) {
          _verifyOtp(otp);
        }
      }
    }
  }

  void _startResendTimer() {
    setState(() {
      _countdown = 60;
      _canResend = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          _canResend = true;
          _timer?.cancel();
        }
      });
    });
  }

  bool _validatePhoneNumber() {
    final countryCode = _countryCodeController.text.trim();
    final phoneNumber = _phoneNumberController.text.trim();

    if (phoneNumber.isEmpty) {
      setState(() {
        _phoneError = 'Phone number cannot be empty';
      });
      return false;
    }

    if (countryCode == '+977') {
      if (phoneNumber.length != 10 ||
          !RegExp(r'^[0-9]{10}$').hasMatch(phoneNumber)) {
        setState(() {
          _phoneError = 'Nepal numbers should be exactly 10 digits';
        });
        return false;
      }
    }

    setState(() {
      _phoneError = null;
    });
    return true;
  }

  void _verifyPhoneNumber() {
    if (_isLoading) return;

    if (!_validatePhoneNumber()) {
      return;
    }

    final fullPhoneNumber =
        '${_countryCodeController.text}${_phoneNumberController.text}';

    context.read<AuthBloc>().add(
      VerifyPhoneNumberEvent(
        phoneNumber: fullPhoneNumber,
      ),
    );
  }

  void _verifyOtp([String? otp]) {
    if (_isLoading) return;

    final verificationCode =
        otp ?? _otpDigitControllers.map((c) => c.text).join();

    if (verificationCode.isEmpty || verificationCode.length < 6) {
      setState(() {
        _otpError = 'Please enter a valid 6-digit code';
      });
      return;
    }

    if (_verificationId == null) {
      setState(() {
        _otpError = 'Verification ID not found. Please try again.';
      });
      return;
    }

    setState(() {
      _otpError = null;
    });

    context.read<AuthBloc>().add(
      VerifyOTPEvent(
        verificationId: _verificationId!,
        otp: verificationCode,
      ),
    );
  }

  void _resendOtp() {
    if (!_canResend || _isLoading) return;

    _verifyPhoneNumber();
    _startResendTimer();
  }

  void _showPhoneInput() {
    _animationController.reverse().then((_) {
      setState(() {
        _isOtpSent = false;
      });
    });
  }

  String _formatErrorMessage(String message) {
    if (message.contains('Instance of')) {
      return "Verification failed. Please try again.";
    }

    if (message.contains('network')) {
      return "Network error. Please check your connection.";
    }

    if (message.contains('expired')) {
      return "Verification code expired. Please request a new one.";
    }

    if (message.contains('invalid')) {
      return "Invalid verification code. Please try again.";
    }

    if (message.contains('too-many-requests')) {
      return "Too many attempts. Please try again later.";
    }

    final RegExp errorRegex = RegExp(r'message: ([^,)]+)');
    final match = errorRegex.firstMatch(message);
    if (match != null && match.groupCount >= 1) {
      return match.group(1)!;
    }

    return message;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        setState(() {
          _isLoading = state is AuthLoading;
        });

        if (state is AuthPhoneCodeSent) {
          setState(() {
            _verificationId = state.verificationId;
            _isOtpSent = true;
            _isLoading = false;
          });

          _animationController.forward();
          _startResendTimer();

          for (var controller in _otpDigitControllers) {
            controller.clear();
          }

          _otpFocusNodes.first.requestFocus();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.otpSent ?? "Verification code sent")),
          );
        } else if (state is AuthAuthenticated) {
          Navigator.of(context).pop();
        } else if (state is AuthError) {
          setState(() {
            _isLoading = false;
            final formattedMessage = _formatErrorMessage(state.message);

            if (_isOtpSent) {
              _otpError = formattedMessage;
            } else {
              _phoneError = formattedMessage;
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_formatErrorMessage(state.message))),
          );
        }
      },
      child: Dialog(
        backgroundColor: widget.isDarkMode ? const Color(0xFF1E1E2E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        elevation: 10,
        child: Container(
          decoration: BoxDecoration(
            color: widget.isDarkMode ? null : colors.surface,
            gradient: widget.isDarkMode
                ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1E1E2E),
                const Color(0xFF2A2A3E),
              ],
            )
                : null,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: EdgeInsets.all(24.w),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _isOtpSent
                      ? _buildOtpVerificationView(colors, l10n)
                      : _buildPhoneInputView(colors, l10n),
                ),
              ),

              // Loading overlay
              if (_isLoading)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24.r),
                    child: Container(
                      color: Colors.black.withOpacity(0.7),
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 20.h,
                            horizontal: 30.w,
                          ),
                          decoration: BoxDecoration(
                            color: widget.isDarkMode
                                ? Colors.grey[850]!.withOpacity(0.95)
                                : Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(16.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 15,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 50.w,
                                height: 50.w,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colors.primary,
                                  ),
                                  strokeWidth: 3.w,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                l10n.loading ?? "Please wait...",
                                style: TextStyle(
                                  color: colors.textPrimary,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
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

  Widget _buildPhoneInputView(colors, AppLocalizations l10n) {
    return Column(
      key: const ValueKey('phone_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            l10n.phoneSignIn ?? "Sign in with Phone",
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Center(
          child: Text(
            "We'll send you a verification code",
            style: TextStyle(
              fontSize: 14.sp,
              color: colors.textSecondary,
            ),
          ),
        ),
        SizedBox(height: 24.h),

        Text(
          l10n.phoneNumber ?? "Phone Number",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 8.h),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80.w,
              height: 56.h,
              child: TextField(
                controller: _countryCodeController,
                readOnly: true,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontSize: 16.sp,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: widget.isDarkMode
                      ? Colors.white.withOpacity(0.04)
                      : colors.surface.withOpacity(0.5),
                  contentPadding: EdgeInsets.symmetric(vertical: 16.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.r),
                    borderSide: BorderSide(
                      color: widget.isDarkMode
                          ? Colors.white.withOpacity(0.2)
                          : colors.textSecondary.withOpacity(0.25),
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.r),
                    borderSide: BorderSide(
                      color: widget.isDarkMode
                          ? Colors.white.withOpacity(0.2)
                          : colors.textSecondary.withOpacity(0.25),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.r),
                    borderSide: BorderSide(
                      color: colors.primary,
                      width: 2.0,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: 12.w),

            Expanded(
              child: Material(
                color: Colors.transparent,
                child: TextField(
                  controller: _phoneNumberController,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 16.sp,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                    hintText: "9812345678",
                    hintStyle: TextStyle(
                      color: colors.textSecondary.withOpacity(0.4),
                      fontSize: 16.sp,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.r),
                      borderSide: BorderSide(
                        color: widget.isDarkMode
                            ? Colors.white.withOpacity(0.2)
                            : colors.textSecondary.withOpacity(0.25),
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.r),
                      borderSide: BorderSide(
                        color: colors.primary,
                        width: 2.0,
                      ),
                    ),
                    filled: true,
                    fillColor: widget.isDarkMode
                        ? Colors.white.withOpacity(0.04)
                        : colors.surface.withOpacity(0.5),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _phoneError = null;
                    });
                  },
                ),
              ),
            ),
          ],
        ),

        if (_phoneError != null)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Text(
              _phoneError!,
              style: TextStyle(
                color: colors.error,
                fontSize: 12.sp,
              ),
            ),
          ),

        SizedBox(height: 8.h),

        Text(
          'Example: 9812345678 (10 digits)',
          style: TextStyle(
            fontSize: 12.sp,
            color: colors.textSecondary,
          ),
        ),

        SizedBox(height: 24.h),

        GlassmorphicButton(
          onPressed: _verifyPhoneNumber,
          text: l10n.sendOTP ?? "SEND VERIFICATION CODE",
          isDarkMode: widget.isDarkMode,
        ),

        SizedBox(height: 16.h),

        Center(
          child: TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(
              l10n.cancel ?? "Cancel",
              style: TextStyle(
                color: colors.primary,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpVerificationView(colors, AppLocalizations l10n) {
    final fullPhoneNumber =
        '${_countryCodeController.text}${_phoneNumberController.text}';

    return FadeTransition(
      opacity: _animation,
      child: Column(
        key: const ValueKey('otp_view'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                onPressed: _showPhoneInput,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.enterOTP ?? "Verification Code",
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      "Sent to $fullPhoneNumber",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 24.h),

          Center(
            child: Text(
              "Enter the 6-digit verification code",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
          ),

          SizedBox(height: 16.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              6,
                  (index) => Container(
                width: 40.w,
                height: 52.h,
                decoration: BoxDecoration(
                  color: widget.isDarkMode
                      ? Colors.white.withOpacity(0.04)
                      : colors.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: _otpFocusNodes[index].hasFocus
                        ? colors.primary
                        : widget.isDarkMode
                        ? Colors.white.withOpacity(0.2)
                        : colors.textSecondary.withOpacity(0.3),
                    width: _otpFocusNodes[index].hasFocus ? 2 : 1.5,
                  ),
                  boxShadow: [
                    if (!widget.isDarkMode)
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: TextField(
                  controller: _otpDigitControllers[index],
                  focusNode: _otpFocusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  decoration: const InputDecoration(
                    counterText: "",
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    if (value.isEmpty && index > 0) {
                      _otpFocusNodes[index - 1].requestFocus();
                    }
                    setState(() {
                      _otpError = null;
                    });
                  },
                ),
              ),
            ),
          ),

          if (_otpError != null)
            Padding(
              padding: EdgeInsets.only(top: 16.h),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
                decoration: BoxDecoration(
                  color: colors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: colors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline,
                        color: colors.error, size: 16.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        _otpError!,
                        style: TextStyle(
                          color: colors.error,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          SizedBox(height: 24.h),

          GlassmorphicButton(
            onPressed: () => _verifyOtp(),
            text: l10n.verify ?? "VERIFY",
            isDarkMode: widget.isDarkMode,
          ),

          SizedBox(height: 16.h),

          Center(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: widget.isDarkMode
                    ? Colors.white.withOpacity(0.04)
                    : colors.textSecondary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _canResend ? Icons.refresh : Icons.timer,
                    size: 16.sp,
                    color: _canResend ? colors.primary : colors.textSecondary,
                  ),
                  SizedBox(width: 8.w),
                  TextButton(
                    onPressed: _canResend ? _resendOtp : null,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(10, 10),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _canResend ? "Resend Code" : "Resend in $_countdown s",
                      style: TextStyle(
                        color:
                        _canResend ? colors.primary : colors.textSecondary,
                        fontSize: 14.sp,
                        fontWeight:
                        _canResend ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}