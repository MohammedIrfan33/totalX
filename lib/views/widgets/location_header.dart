import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/core/constants/app_strings.dart';

class LocationHeader extends StatelessWidget {
  const LocationHeader({
    super.key,
    required this.location,
    this.onTap,
    this.onLogout,
    this.isLoading = false,
  });

  final String location;
  final VoidCallback? onTap;
  final VoidCallback? onLogout;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AppColors.ink,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(6.w, 14.h, 12.w, 26.h),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: isLoading ? null : onTap,
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 20.sp,
                          color: AppColors.white,
                        ),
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
                if (onLogout != null)
                  IconButton(
                    onPressed: onLogout,
                    tooltip: AppStrings.logoutTitle,
                    icon: Icon(
                      Icons.logout_rounded,
                      size: 20.sp,
                      color: AppColors.white,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: 32.w,
                      height: 32.w,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
