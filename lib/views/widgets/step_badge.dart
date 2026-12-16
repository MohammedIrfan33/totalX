import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';

/// Pill label such as "STEP 1 OF 2".
class StepBadge extends StatelessWidget {
  const StepBadge({
    super.key,
    required this.current,
    required this.total,
  }) : assert(current > 0 && current <= total);

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: AppColors.iconTileBackground,
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        child: Text(
          'STEP $current OF $total',
          maxLines: 1,
          style: TextStyle(
            fontSize: 12.sp,
            height: 1.3,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }
}
