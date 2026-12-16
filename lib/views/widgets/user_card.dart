import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/data/models/user_model.dart';

class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final nameStyle = TextStyle(
      fontSize: 15.sp,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );

    return Container(
      constraints: BoxConstraints(minHeight: 84.h),
      padding: EdgeInsets.fromLTRB(9.w, 9.h, 12.w, 9.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(12.r)),
        boxShadow: [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 4.r),
        ],
      ),
      child: Row(
        children: [
          _Avatar(user: user),
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: nameStyle,
                ),
                SizedBox(height: 6.h),
                Text(
                  'Age: ${user.age}',
                  style: nameStyle.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (user.phone.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    user.phone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: nameStyle.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                SizedBox(height: 6.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.user});

  static const _size = 66.0;

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final dimension = _size.w;
    final fallback = ColoredBox(
      color: AppColors.avatarFallback,
      child: Center(
        child: Text(
          user.name.isEmpty ? '?' : user.name.characters.first,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
    final photo = user.photo;

    return ClipOval(
      child: SizedBox.square(
        dimension: dimension,
        child: photo == null
            ? fallback
            : Image(
                // Decode near display size to keep scrolling light.
                image: ResizeImage(
                  photo,
                  width: (dimension * 2 * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  height:
                      (dimension * 2 * MediaQuery.devicePixelRatioOf(context))
                          .round(),
                  policy: ResizeImagePolicy.fit,
                ),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
