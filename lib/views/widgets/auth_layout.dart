import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/views/widgets/icon_tile.dart';
import 'package:totalx/views/widgets/step_badge.dart';

abstract final class AuthText {
  static const ink = AppColors.darkNavy;

  static TextStyle get title => TextStyle(
        fontSize: 24.sp,
        height: 1.25,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w700,
        color: ink,
      );

  static TextStyle get body => TextStyle(
        fontSize: 14.sp,
        height: 1.5,
        color: AppColors.subtitleSlate,
      );

  static TextStyle get label => TextStyle(
        fontSize: 14.sp,
        height: 1.5,
        fontWeight: FontWeight.w600,
        color: ink,
      );
}

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.leading,
    required this.step,
    required this.icon,
    required this.children,
    this.totalSteps = 2,
  });

  final Widget leading;
  final int step;
  final int totalSteps;
  final ImageProvider icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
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
                  leading,
                  StepBadge(current: step, total: totalSteps),
                ],
              ),
              SizedBox(height: 32.h),
              IconTile(image: icon),
              SizedBox(height: 16.h),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
