import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';

enum AppButtonVariant {
  /// Dark background, white text ("Send code").
  filled,

  /// Light grey-blue background, slate text ("Verify code").
  soft,

  /// Transparent background with a border.
  outline,
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth = 1.5,
    this.width = double.infinity,
    this.height = 56,
    this.radius = 12,
    this.fontSize = 16,
  });

  final String label;

  /// Pass null to disable. A disabled button uses the soft grey look.
  final VoidCallback? onPressed;

  final AppButtonVariant variant;
  final Color? backgroundColor;
  final Color? foregroundColor;

  /// Outline defaults to dark. Set it on any variant to add or recolour a border.
  final Color? borderColor;
  final double borderWidth;

  final double width;
  final double height;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground, Color? border) =
        switch (variant) {
      AppButtonVariant.filled => (
          AppColors.ink,
          AppColors.white,
          null,
        ),
      AppButtonVariant.soft => (
          AppColors.soft,
          AppColors.slate,
          null,
        ),
      AppButtonVariant.outline => (
          Colors.transparent,
          AppColors.ink,
          AppColors.ink,
        ),
    };

    final isOutline = variant == AppButtonVariant.outline;
    final enabled = onPressed != null;
    final sideColor =
        enabled ? (borderColor ?? border) : (isOutline ? AppColors.soft : null);

    return SizedBox(
      width: width == double.infinity ? double.infinity : width.w,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: backgroundColor ?? background,
          foregroundColor: foregroundColor ?? foreground,
          disabledBackgroundColor:
              isOutline ? Colors.transparent : AppColors.soft,
          disabledForegroundColor: AppColors.slate,
          minimumSize: Size(0, height.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          side: sideColor == null
              ? BorderSide.none
              : BorderSide(color: sideColor, width: borderWidth.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius.r),
          ),
          textStyle: TextStyle(
            fontSize: fontSize.sp,
            fontWeight: FontWeight.w600,
            height: 1.5,
            letterSpacing: 0,
          ),
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
