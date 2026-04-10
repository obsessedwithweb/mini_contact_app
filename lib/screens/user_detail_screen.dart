import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import '../data/database_helper.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/app_button.dart';
import '../widgets/delete_confirmation_dialog.dart';
import 'edit_user_screen.dart';

/// Full profile view of a single user record.
///
/// Displays a centered rounded avatar, name/title, info tiles,
/// and Edit / Delete actions.
class UserDetailScreen extends StatefulWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late User _user;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Future<void> _deleteUser() async {
    final confirmed = await DeleteConfirmationDialog.show(
      context,
      userName: _user.name,
    );
    if (confirmed && mounted) {
      await DatabaseHelper.instance.deleteUser(_user.id!);
      if (mounted) Navigator.pop(context, true);
    }
  }

  Future<void> _editUser() async {
    final updated = await Navigator.push<User>(
      context,
      MaterialPageRoute(builder: (_) => EditUserScreen(user: _user)),
    );
    if (updated != null && mounted) {
      setState(() => _user = updated);
    }
  }

  void _previewImage() {
    if (_user.image.isEmpty) return;
    
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false, // For dark translucent routing
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) {
          return Scaffold(
            backgroundColor: Colors.black, // Darkly around it
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            extendBodyBehindAppBar: true,
            body: Center(
              child: PhotoView(
                imageProvider: MemoryImage(base64Decode(_user.image)),
                minScale: PhotoViewComputedScale.contained,
                heroAttributes: PhotoViewHeroAttributes(tag: 'avatar_${_user.id}'),
                backgroundDecoration: const BoxDecoration(color: Colors.transparent),
              ),
            ),
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasImage = _user.image.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
          onPressed: () => Navigator.pop(context, true),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
            tooltip: 'Edit',
            onPressed: _editUser,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppColors.tertiary),
            tooltip: 'Delete',
            onPressed: _deleteUser,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          children: [
            // ── Rounded Avatar ──
            GestureDetector(
              onTap: hasImage ? _previewImage : null,
              child: Hero(
                tag: 'avatar_${_user.id}',
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: hasImage ? null : AppColors.primaryGradientSubtle,
                    image: hasImage
                        ? DecorationImage(
                            image: MemoryImage(base64Decode(_user.image)),
                            fit: BoxFit.cover,
                          )
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha((0.12 * 255).round()),
                        blurRadius: 32,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: hasImage
                      ? null
                      : Center(
                          child: Text(
                            _initials,
                            style: AppTypography.headlineLarge.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Name & Title ──
            Text(
              _user.name,
              style: AppTypography.headlineLarge.copyWith(
                color: scheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              _user.title,
              style: AppTypography.bodyLarge.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            // ── Info Cards ──
            _InfoTile(
              icon: Icons.email_outlined,
              label: 'Email',
              value: _user.email,
            ),
            const SizedBox(height: 12),
            _InfoTile(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: _user.phone,
            ),
            const SizedBox(height: 12),
            _InfoTile(
              icon: Icons.cake_outlined,
              label: 'Date of Birth',
              value: _user.dob,
            ),

            const SizedBox(height: 40),

            // ── Action Buttons ──
            AppButton(
              label: 'Edit Contact',
              onPressed: _editUser,
              icon: Icons.edit_outlined,
              isExpanded: true,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Delete Contact',
              onPressed: _deleteUser,
              variant: AppButtonVariant.secondary,
              icon: Icons.delete_outline_rounded,
              isExpanded: true,
            ),
          ],
        ),
      ),
    );
  }

  String get _initials {
    final parts = _user.name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first
        .substring(0, parts.first.length.clamp(0, 2))
        .toUpperCase();
  }
}

/// A tonal-layered information row for the detail view.
class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha((0.1 * 255).round()),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelSmall.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTypography.bodyLarge.copyWith(
                    color: scheme.onSurface,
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
