import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: SizedBox.square(
          dimension: size.w,
          child: const CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }
}
