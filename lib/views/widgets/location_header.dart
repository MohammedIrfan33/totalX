import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';

class LocationHeader extends StatelessWidget {
  const LocationHeader({
    super.key,
    required this.location,
    this.onTap,
    this.isLoading = false,
  });

  final String location;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AppColors.ink,
        child: SafeArea(
          bottom: false,
          child: InkWell(
            onTap: isLoading ? null : onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(6.w, 14.h, 12.w, 26.h),
              child: Row(
                children: [
                  Icon(Icons.location_on, size: 20.sp, color: AppColors.white),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      isLoading ? 'Fetching location...' : location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
