import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:totalx/core/constants/app_colors.dart';
import 'package:totalx/core/constants/app_strings.dart';
import 'package:totalx/core/errors/app_exception.dart';
import 'package:totalx/core/routes/app_router.dart';
import 'package:totalx/data/models/user_model.dart';
import 'package:totalx/view_models/auth_view_model.dart';
import 'package:totalx/view_models/user_view_model.dart';
import 'package:totalx/views/widgets/add_user_dialog.dart';
import 'package:totalx/views/widgets/loading_indicator.dart';
import 'package:totalx/views/widgets/location_header.dart';
import 'package:totalx/views/widgets/sort_sheet.dart';
import 'package:totalx/views/widgets/state_message_view.dart';
import 'package:totalx/views/widgets/user_card.dart';
import 'package:totalx/views/widgets/user_search_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onAddUser,
  });

  final VoidCallback? onAddUser;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<UserViewModel>();
      if (vm.users.isEmpty && !vm.isLoading) {
        vm.loadInitialUsers();
      }
      vm.loadCurrentLocation();
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      context.read<UserViewModel>().loadMoreUsers();
    }
  }

  Future<ImageProvider?> _showPhotoSourceSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.choosePhotoSource,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.photo_camera, color: AppColors.ink, size: 22.sp),
                  title: Text(
                    AppStrings.cameraLabel,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.photo_library, color: AppColors.ink, size: 22.sp),
                  title: Text(
                    AppStrings.galleryLabel,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return null;
    return context.read<UserViewModel>().pickUserPhoto(source);
  }

  Future<void> _openAddUserDialog() async {
    if (widget.onAddUser != null) {
      widget.onAddUser!();
      return;
    }

    final newUser = await showDialog<AppUser>(
      context: context,
      builder: (_) => AddUserDialog(onPickPhoto: _showPhotoSourceSheet),
    );

    if (newUser != null && mounted) {
      await context.read<UserViewModel>().addUser(newUser);
    }
  }

  Future<void> _showFilterSheet() async {
    final vm = context.read<UserViewModel>();
    final selected = await showSortSheet(context, vm.ageFilter);
    if (selected != null && mounted) {
      await vm.setAgeFilter(selected);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            AppStrings.logoutTitle,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          content: Text(
            AppStrings.logoutConfirmMessage,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.cancelButtonFg,
              ),
              child: const Text(AppStrings.cancelLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.errorRed,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: const Text(AppStrings.logoutTitle),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    await context.read<UserViewModel>().clearAllData();
    if (!mounted) return;
    await context.read<AuthViewModel>().logout();
    if (mounted) {
      context.go(AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();

    if (vm.errorMessage != null) {
      final issue = vm.locationIssue;
      final isSettingsAction = issue == LocationIssue.serviceDisabled ||
          issue == LocationIssue.permissionDeniedForever;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final message = vm.errorMessage;
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              action: SnackBarAction(
                label: isSettingsAction
                    ? AppStrings.openSettings
                    : AppStrings.retry,
                onPressed: issue != null
                    ? vm.handleLocationAction
                    : vm.loadInitialUsers,
              ),
            ),
          );
        vm.clearError();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LocationHeader(
            location: vm.location,
            isLoading: vm.isLoadingLocation,
            onTap: vm.loadCurrentLocation,
            onLogout: _confirmLogout,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(8.w, 12.h, 12.w, 0),
            child: UserSearchBar(
              controller: _search,
              hasActiveFilter: vm.ageFilter != AgeFilter.all,
              onChanged: (query) =>
                  context.read<UserViewModel>().onSearchChanged(query),
              onClear: () => context.read<UserViewModel>().searchUsers(''),
              onFilter: _showFilterSheet,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(8.w, 17.h, 8.w, 11.h),
            child: Text(
              AppStrings.usersListTitle,
              style: TextStyle(
                fontSize: 16.sp,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: AppColors.sectionTitle,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                if (vm.isLoading)
                  const LoadingIndicator()
                else if (vm.users.isEmpty && vm.listErrorMessage != null)
                  StateMessageView(
                    icon: Icons.error_outline_rounded,
                    title: vm.listErrorMessage!,
                    actionLabel: AppStrings.retry,
                    onAction: vm.loadInitialUsers,
                    isError: true,
                  )
                else if (vm.users.isEmpty)
                  StateMessageView(
                    icon: Icons.people_outline_rounded,
                    title: AppStrings.noUsersFound,
                    subtitle: vm.hasActiveFilters
                        ? AppStrings.noFilteredUsersSubtitle
                        : AppStrings.noUsersSubtitle,
                    actionLabel: vm.hasActiveFilters
                        ? AppStrings.clearFilters
                        : null,
                    onAction: vm.hasActiveFilters
                        ? () {
                            _search.clear();
                            vm.clearFilters();
                          }
                        : null,
                  )
                else
                  RefreshIndicator(
                    color: AppColors.ink,
                    onRefresh: vm.loadInitialUsers,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      controller: _scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 120.h),
                      itemCount: vm.users.length + (vm.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, _) => SizedBox(height: 8.h),
                      itemBuilder: (_, index) {
                        if (index >= vm.users.length) {
                          return const LoadingIndicator();
                        }
                        return UserCard(user: vm.users[index]);
                      },
                    ),
                  ),
                Positioned(
                  right: 9.w,
                  bottom: 44.h,
                  child: SizedBox.square(
                    dimension: 66.w,
                    child: FloatingActionButton(
                      onPressed: _openAddUserDialog,
                      tooltip: 'Add user',
                      backgroundColor: AppColors.ink,
                      foregroundColor: AppColors.white,
                      shape: const CircleBorder(),
                      child: Icon(Icons.add, size: 34.sp),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
