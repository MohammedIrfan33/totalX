import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/views/widgets/app_button.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.onContinue,
    required this.onTerms,
    required this.onPrivacy,
  });

  final VoidCallback onContinue;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  // Created once and disposed, so rebuilds don't leak recognizers.
  late final _terms = TapGestureRecognizer()..onTap = () => widget.onTerms();
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => widget.onPrivacy();

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        // Scrolls only when the content doesn't fit (small phones, large text).
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Login or create an Account',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(height: 72.h),
              Text(
                'Welcome\nTOTAL-X',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28.sp,
                  height: 1.375,
                  fontWeight: FontWeight.w700,
                  color: AppColors.welcomeBlue,
                ),
              ),
              SizedBox(height: 40.h),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 300.w),
                  child: const AspectRatio(
                    aspectRatio: 390 / 306,
                    child: Image(
                      image: AssetImage('assets/images/logo.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 36.h),
              AppButton(
                label: 'Continue With Mobile Number',
                variant: AppButtonVariant.outline,
                borderColor: AppColors.outlineBorder,
                borderWidth: 1,
                foregroundColor: AppColors.black,
                height: 54,
                fontSize: 16,
                onPressed: widget.onContinue,
              ),
              SizedBox(height: 24.h),
              Text.rich(
                TextSpan(
                  text: 'By Continuing, I agree to TotalX’s ',
                  children: [
                    TextSpan(
                      text: 'Terms and condition',
                      style: const TextStyle(color: AppColors.linkBlue),
                      recognizer: _terms,
                    ),
                    const TextSpan(text: ' & '),
                    TextSpan(
                      text: 'privacy policy',
                      style: const TextStyle(color: AppColors.linkBlue),
                      recognizer: _privacy,
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: 12.sp,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
