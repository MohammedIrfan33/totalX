import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/routes/app_router.dart';
import 'package:totalx/view_models/auth_view_model.dart';
import 'package:totalx/views/widgets/app_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        title: Text(
          AppStrings.appName,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.darkNavy,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: AppButton(
            label: 'Log out',
            variant: AppButtonVariant.outline,
            onPressed: auth.isLoading
                ? null
                : () async {
                    await context.read<AuthViewModel>().logout();
                    if (context.mounted) {
                      context.go(AppRoutes.welcome);
                    }
                  },
          ),
        ),
      ),
    );
  }
}
