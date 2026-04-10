import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../data/database_helper.dart';
import '../main.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/delete_confirmation_dialog.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/user_card.dart';
import '../widgets/about_us_dialog.dart';
import 'add_user_screen.dart';
import 'user_detail_screen.dart';

/// Main screen showing the user list with search, swipe-to-delete, FAB,
/// and contextual multi-select deletion.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  List<User> _users = [];
  bool _isLoading = true;
  String _searchQuery = '';

  // Multi-select state
  final Set<int> _selectedIds = {};
  bool get _isMultiSelectMode => _selectedIds.isNotEmpty;

  // Easter Egg state
  int _easterEggClickCount = 0;
  DateTime? _lastEasterEggClickTime;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final users = _searchQuery.isEmpty
        ? await DatabaseHelper.instance.getUsers()
        : await DatabaseHelper.instance.searchUsers(_searchQuery);
    if (mounted) {
      setState(() {
        _users = users;
        // Clean up multi-select state if any selected users no longer exist/match
        _selectedIds.retainWhere((id) => users.any((u) => u.id == id));
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteUser(User user) async {
    final confirmed = await DeleteConfirmationDialog.show(
      context,
      userName: user.name,
    );
    if (confirmed && mounted) {
      await DatabaseHelper.instance.deleteUser(user.id!);
      _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${user.name} deleted')),
        );
      }
    }
  }

  Future<void> _deleteSelectedUsers() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        title: const Text('Delete Selected?'),
        content: Text(
          'Are you sure you want to delete ${_selectedIds.length} contact(s)? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await DatabaseHelper.instance.deleteUsers(_selectedIds.toList());
      setState(() {
        _selectedIds.clear();
      });
      _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected contacts deleted')),
        );
      }
    }
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _navigateToAddUser() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddUserScreen()),
    );
    if (result == true) _loadUsers();
  }

  void _navigateToDetail(User user) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => UserDetailScreen(user: user)),
    );
    if (result == true) _loadUsers();
  }

  void _onSearchChanged(String query) {
    _searchQuery = query;
    _loadUsers();
  }

  void _onTitleTapped() {
    final now = DateTime.now();
    // If more than 800ms since last tap, reset the counter.
    if (_lastEasterEggClickTime != null && 
        now.difference(_lastEasterEggClickTime!) > const Duration(milliseconds: 800)) {
      _easterEggClickCount = 0;
    }
    _easterEggClickCount++;
    _lastEasterEggClickTime = now;

    if (_easterEggClickCount >= 5) {
      _easterEggClickCount = 0;
      AboutUsDialog.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(scheme),

          // ── Body ──
          if (_isLoading)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              sliver: SliverList.builder(
                itemCount: 6,
                itemBuilder: (context, index) => _SkeletonCard(
                  isAlternate: index.isOdd,
                ),
              ),
            )
          else if (_users.isEmpty)
            SliverFillRemaining(
              child: EmptyStateWidget(
                icon: _searchQuery.isNotEmpty
                    ? Icons.search_off_rounded
                    : Icons.people_outline_rounded,
                title: _searchQuery.isNotEmpty
                    ? 'No Results'
                    : 'No Contacts Yet',
                subtitle: _searchQuery.isNotEmpty
                    ? 'Try a different search term'
                    : 'Tap the + button to add your first contact',
                actionLabel: _searchQuery.isEmpty ? 'Add Contact' : null,
                onAction: _searchQuery.isEmpty ? _navigateToAddUser : null,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList.separated(
                itemCount: _users.length,
                separatorBuilder: (context, index) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final user = _users[index];
                  final isSelected = _selectedIds.contains(user.id);

                  return UserCard(
                    user: user,
                    isAlternate: index.isOdd,
                    selectionMode: _isMultiSelectMode,
                    selected: isSelected,
                    onTap: () {
                      if (_isMultiSelectMode) {
                        _toggleSelection(user.id!);
                      } else {
                        _navigateToDetail(user);
                      }
                    },
                    onLongPress: () {
                      if (!_isMultiSelectMode) {
                        _toggleSelection(user.id!);
                      }
                    },
                    onToggleSelect: () => _toggleSelection(user.id!),
                    onDelete: () => _deleteUser(user),
                  );
                },
              ),
            ),
        ],
      ),

      // ── FAB with glow ──
      // Hide FAB when in multi-select mode to prevent UX conflicts
      floatingActionButton: _isMultiSelectMode
          ? null
          : Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha((0.25 * 255).round()),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: FloatingActionButton(
                onPressed: _navigateToAddUser,
                child: const Icon(Icons.add_rounded, size: 28),
              ),
            ),
    );
  }

  Widget _buildAppBar(ColorScheme scheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // contextual app bar for multi-select
    if (_isMultiSelectMode) {
      return SliverAppBar(
        floating: true,
        snap: true,
        backgroundColor: scheme.surfaceContainerHigh.withAlpha((0.95 * 255).round()),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: scheme.onSurface),
          onPressed: () {
            setState(() => _selectedIds.clear());
          },
        ),
        title: Text(
          '${_selectedIds.length} Selected',
          style: AppTypography.headlineMedium.copyWith(
            color: scheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              // select all trigger if needed, or just delete
              _deleteSelectedUsers();
            },
            icon: Icon(
              Icons.delete_outline_rounded,
              color: AppColors.tertiary,
            ),
          ),
          const SizedBox(width: 8),
        ],
      );
    }

    // Default app bar
    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: scheme.surface.withAlpha((0.8 * 255).round()),
      surfaceTintColor: Colors.transparent,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(color: Colors.transparent),
        ),
      ),
      title: GestureDetector(
        onTap: _onTitleTapped,
        child: Text(
          'Contacts',
          style: AppTypography.headlineMedium.copyWith(
            color: scheme.onSurface,
          ),
        ),
      ),
      actions: [
        // Theme toggle
        IconButton(
          onPressed: () => ContactsApp.of(context).toggleTheme(),
          tooltip: isDark ? 'Light mode' : 'Dark mode',
          icon: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: scheme.onSurfaceVariant,
            size: 22,
          ),
        ),
        // Add contact shortcut
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            onPressed: _navigateToAddUser,
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha((0.12 * 255).round()),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: const Icon(
                Icons.person_add_alt_1_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            cursorColor: AppColors.primary,
            style: AppTypography.bodyLarge.copyWith(
              color: scheme.onSurface,
            ),
            decoration: InputDecoration(
              hintText: 'Search contacts…',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: scheme.onSurfaceVariant,
                size: 20,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: scheme.onSurfaceVariant,
                        size: 18,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shimmer skeleton card shown during loading.
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({this.isAlternate = false});
  final bool isAlternate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isAlternate ? scheme.surfaceContainerLow : scheme.surface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Shimmer.fromColors(
        baseColor: isDark
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerHighest,
        highlightColor: isDark
            ? scheme.surfaceBright
            : scheme.surfaceContainerLow,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          ),
          child: Row(
            children: [
              // Avatar placeholder
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 140,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 100,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
