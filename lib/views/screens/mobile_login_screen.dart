import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/routes/app_router.dart';
import 'package:totalx/core/utils/validators.dart';
import 'package:totalx/view_models/auth_view_model.dart';
import 'package:totalx/views/widgets/app_button.dart';
import 'package:totalx/views/widgets/icon_tile.dart';
import 'package:totalx/views/widgets/phone_field.dart';
import 'package:totalx/views/widgets/step_badge.dart';

class MobileLoginScreen extends StatefulWidget {
  const MobileLoginScreen({
    super.key,
    this.onSendCode,
    this.onCountryTap,
    this.onCountryChanged,
    this.countryCode = '+91',
  });

  /// Optional override for isolated widget testing.
  final ValueChanged<String>? onSendCode;
  final VoidCallback? onCountryTap;
  final ValueChanged<String>? onCountryChanged;
  final String countryCode;

  @override
  State<MobileLoginScreen> createState() => _MobileLoginScreenState();
}

class _MobileLoginScreenState extends State<MobileLoginScreen> {
  final _phone = TextEditingController();
  late String _countryCode;

  @override
  void initState() {
    super.initState();
    _countryCode = widget.countryCode;
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _pickCountry() {
    if (widget.onCountryTap != null) {
      widget.onCountryTap!();
      return;
    }

    showCountryPicker(
      context: context,
      showPhoneCode: true,
      countryListTheme: CountryListThemeData(
        backgroundColor: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        textStyle: TextStyle(
          fontSize: 14.sp,
          color: AppColors.darkNavy,
        ),
        inputDecoration: InputDecoration(
          hintText: 'Search country',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: AppColors.outlineBorder),
          ),
        ),
      ),
      onSelect: (Country country) {
        final code = '+${country.phoneCode}';
        setState(() => _countryCode = code);
        widget.onCountryChanged?.call(code);
      },
    );
  }

  Future<void> _submit() async {
    final error = Validators.validatePhone(_phone.text);
    if (error != null) {
      _showErrorSnackBar(error);
      return;
    }
    FocusScope.of(context).unfocus();

    if (widget.onSendCode != null) {
      widget.onSendCode!('$_countryCode${_phone.text.trim()}');
      return;
    }

    final auth = context.read<AuthViewModel>();
    final success = await auth.sendOtp(
      countryCode: _countryCode,
      phoneNumber: _phone.text.trim(),
    );

    if (!mounted) return;
    if (success) {
      context.push(AppRoutes.verifyCode);
    } else if (auth.errorMessage != null) {
      _showErrorSnackBar(auth.errorMessage!, onRetry: _submit);
      auth.clearError();
    }
  }

  void _showErrorSnackBar(String message, {VoidCallback? onRetry}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: onRetry == null
              ? null
              : SnackBarAction(
                  label: AppStrings.retry,
                  onPressed: onRetry,
                ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = widget.onSendCode == null
        ? context.watch<AuthViewModel>().isLoading
        : false;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(26.w, 16.h, 26.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Log in',
                    style: TextStyle(
                      fontSize: 16.sp,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  const StepBadge(current: 1, total: 2),
                ],
              ),
              SizedBox(height: 32.h),
              const IconTile(
                image: AssetImage('assets/images/Mobile phone.png'),
              ),
              SizedBox(height: 16.h),
              Text(
                'Enter your mobile number',
                style: TextStyle(
                  fontSize: 24.sp,
                  height: 1.25,
                  letterSpacing: -0.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'We’ll text you a 6-digit code to log in.',
                style: TextStyle(
                  fontSize: 14.sp,
                  height: 1.5,
                  color: AppColors.subtitleSlate,
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'Mobile number',
                style: TextStyle(
                  fontSize: 14.sp,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkNavy,
                ),
              ),
              SizedBox(height: 8.h),
              PhoneField(
                controller: _phone,
                countryCode: _countryCode,
                onCountryTap: _pickCountry,
                onSubmitted: (_) => isLoading ? null : _submit(),
              ),
              SizedBox(height: 18.h),
              AppButton(
                label: isLoading ? 'Sending...' : 'Send code',
                onPressed: isLoading ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
