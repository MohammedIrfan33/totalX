import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/core/constants/app_strings.dart';

/// Pill search field with a square filter button.
class UserSearchBar extends StatelessWidget {
  const UserSearchBar({
    super.key,
    required this.controller,
    required this.onFilter,
    this.onChanged,
    this.onClear,
    this.hasActiveFilter = false,
  });

  final TextEditingController controller;
  final VoidCallback onFilter;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool hasActiveFilter;

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(24.r)),
      borderSide: const BorderSide(color: AppColors.searchBorder),
    );

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48.h,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                return TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: textStyle,
                  textAlignVertical: TextAlignVertical.center,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.searchFill,
                    hintText: AppStrings.searchByNameHint,
                    hintStyle: textStyle.copyWith(color: AppColors.searchHint),
                    contentPadding: EdgeInsets.only(right: 16.w),
                    enabledBorder: border,
                    focusedBorder: border.copyWith(
                      borderSide: const BorderSide(color: AppColors.ink),
                    ),
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(left: 18.w, right: 13.w),
                      child: Icon(
                        Icons.search,
                        size: 26.sp,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(),
                    suffixIcon: value.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: Icon(
                              Icons.close,
                              size: 18.sp,
                              color: AppColors.subtitleSlate,
                            ),
                            onPressed: () {
                              controller.clear();
                              if (onClear != null) {
                                onClear!();
                              } else {
                                onChanged?.call('');
                              }
                            },
                          ),
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(width: 9.w),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: onFilter,
              tooltip: 'Filter',
              icon: Icon(Icons.filter_list, size: 26.sp),
              style: IconButton.styleFrom(
                backgroundColor:
                    hasActiveFilter ? AppColors.sortSelectedBlue : AppColors.ink,
                foregroundColor: AppColors.white,
                fixedSize: Size.square(36.w),
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.standard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            if (hasActiveFilter)
              Positioned(
                top: -2.h,
                right: -2.w,
                child: Container(
                  width: 9.w,
                  height: 9.w,
                  decoration: BoxDecoration(
                    color: AppColors.errorRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1.5.w),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
