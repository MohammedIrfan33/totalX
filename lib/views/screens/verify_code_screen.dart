import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/core/utils/validators.dart';
import 'package:totalx/views/widgets/app_button.dart';
import 'package:totalx/views/widgets/auth_layout.dart';
import 'package:totalx/views/widgets/otp_field.dart';

class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({
    super.key,
    required this.countryCode,
    required this.phoneNumber,
    required this.onVerify,
    required this.onResend,
  });

  final String countryCode;
  final String phoneNumber;
  final ValueChanged<String> onVerify;
  final VoidCallback onResend;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  static const _length = 6;

  final _code = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _maskedPhone {
    final number = widget.phoneNumber;
    final last = number.substring((number.length - 4).clamp(0, number.length));
    return '${widget.countryCode} (•••) •••-$last';
  }

  void _verify() {
    if (Validators.isValidOtp(_code.text, length: _length)) {
      widget.onVerify(_code.text);
    }
  }

  void _resend() {
    _code.clear();
    _focus.requestFocus();
    widget.onResend();
  }

  void _goBack() {
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      leading: _BackButton(onPressed: _goBack),
      step: 2,
      icon: const AssetImage('assets/images/SMS message.png'),
      children: [
        Text('Enter verification code', style: AuthText.title),
        SizedBox(height: 8.h),
        Text('We sent a 6-digit code to', style: AuthText.body),
        Text('$_maskedPhone.', style: AuthText.label),
        SizedBox(height: 7.h),
        _LinkButton(
          label: 'Edit number',
          onPressed: _goBack,
        ),
        SizedBox(height: 32.h),
        Text('6-digit code', style: AuthText.label),
        SizedBox(height: 8.h),
        OtpField(
          controller: _code,
          focusNode: _focus,
          length: _length,
          onSubmitted: (_) => _verify(),
        ),
        SizedBox(height: 18.h),
        // Only the button rebuilds while typing.
        ValueListenableBuilder(
          valueListenable: _code,
          builder: (context, value, _) => AppButton(
            label: 'Verify code',
            onPressed: Validators.isValidOtp(value.text, length: _length)
                ? _verify
                : null,
          ),
        ),
        SizedBox(height: 22.h),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 7.w,
            children: [
              Text('Didn’t get a code?', style: AuthText.body),
              _LinkButton(label: 'Resend code', onPressed: _resend),
            ],
          ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Back',
      icon: Icon(Icons.arrow_back, size: 22.sp),
      style: IconButton.styleFrom(
        fixedSize: Size.square(48.w),
        backgroundColor: AppColors.white,
        foregroundColor: AuthText.ink,
        side: BorderSide(color: AppColors.backButtonBorder, width: 1.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryLink,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        textStyle: TextStyle(
          fontSize: 16.sp,
          height: 1.5,
          letterSpacing: 0,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(label),
    );
  }
}
