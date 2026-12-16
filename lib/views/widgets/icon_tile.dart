import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:totalx/core/constants/app_colors.dart';

/// Rounded tinted square with a centred image.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.image,
    this.size = 76,
    this.iconSize = 32,
    this.radius = 22,
    this.color = AppColors.iconTileBackground,
  });

  final ImageProvider image;

  /// Width and height of the tile.
  final double size;

  /// The image is fitted inside a square of this size.
  final double iconSize;

  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final responsiveIconSize = iconSize.w;
    // Decode the image at the size it's shown, to save memory.
    final pixels =
        (responsiveIconSize * MediaQuery.devicePixelRatioOf(context)).round();

    return SizedBox.square(
      dimension: size.w,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius.r),
        ),
        child: Center(
          child: Image(
            image: ResizeImage(
              image,
              width: pixels,
              height: pixels,
              policy: ResizeImagePolicy.fit,
            ),
            width: responsiveIconSize,
            height: responsiveIconSize,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}
