import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/user_model.dart';
import '../../view_models/auth_view_model.dart';
import '../../view_models/user_view_model.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/user_card.dart';
import 'add_user_screen.dart';

/// Home screen displaying users with lazy loading, search, and age sorting.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserViewModel>().loadUsers();
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 150) {
      context.read<UserViewModel>().loadMoreUsers();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showSortSheet(BuildContext context, UserViewModel userVm) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                AppStrings.sortTitle,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            RadioListTile<AgeCategoryFilter>(
              title: const Text(AppStrings.sortAll),
              value: AgeCategoryFilter.all,
              groupValue: userVm.ageFilter,
              onChanged: (val) {
                if (val != null) userVm.setAgeFilter(val);
                Navigator.pop(ctx);
              },
            ),
            RadioListTile<AgeCategoryFilter>(
              title: const Text(AppStrings.sortOlder),
              value: AgeCategoryFilter.older,
              groupValue: userVm.ageFilter,
              onChanged: (val) {
                if (val != null) userVm.setAgeFilter(val);
                Navigator.pop(ctx);
              },
            ),
            RadioListTile<AgeCategoryFilter>(
              title: const Text(AppStrings.sortYounger),
              value: AgeCategoryFilter.younger,
              groupValue: userVm.ageFilter,
              onChanged: (val) {
                if (val != null) userVm.setAgeFilter(val);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userVm = context.watch<UserViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        title: const Text(AppStrings.usersListTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthViewModel>().logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => userVm.setSearchQuery(value),
                    decoration: InputDecoration(
                      hintText: AppStrings.searchHint,
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.surface,
                  ),
                  icon: const Icon(Icons.filter_list_rounded),
                  onPressed: () => _showSortSheet(context, userVm),
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildBody(userVm),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AddUserScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(UserViewModel userVm) {
    if (userVm.isLoading) {
      return const LoadingIndicator();
    }

    if (userVm.errorMessage != null && userVm.users.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              userVm.errorMessage!,
              style: const TextStyle(color: AppColors.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: userVm.loadUsers,
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      );
    }

    if (userVm.users.isEmpty) {
      return const Center(
        child: Text(
          AppStrings.noUsersFound,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: userVm.loadUsers,
      child: ListView.builder(
        controller: _scrollController,
        itemCount: userVm.users.length + (userVm.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == userVm.users.length) {
            return const LoadingIndicator();
          }
          return UserCard(user: userVm.users[index]);
        },
      ),
    );
  }
}
