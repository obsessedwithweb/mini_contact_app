import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_theme.dart';

/// A card displaying a user's summary in the list.
///
/// Follows the "No-Divider" design rule: uses 4dp gaps and alternating
/// background tones instead of lines.
class UserCard extends StatelessWidget {
  const UserCard({
    super.key,
    required this.user,
    required this.onTap,
    required this.onDelete,
    this.isAlternate = false,
    this.selectionMode = false,
    this.selected = false,
    this.onLongPress,
    this.onToggleSelect,
  });

  final User user;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool isAlternate;
  
  // Selection properties
  final bool selectionMode;
  final bool selected;
  final VoidCallback? onLongPress;
  final VoidCallback? onToggleSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bgColor = isAlternate
        ? scheme.surfaceContainerLow
        : scheme.surface;

    final card = Material(
      color: selected ? AppColors.primary.withAlpha((0.08 * 255).round()) : bgColor,
      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      child: InkWell(
        onTap: selectionMode ? onToggleSelect : onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              _avatar(scheme),
              const SizedBox(width: 16),
              Expanded(child: _info(scheme)),
              if (selectionMode)
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: selected ? AppColors.primary : scheme.onSurfaceVariant.withAlpha((0.5 * 255).round()),
                  size: 24,
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant.withAlpha((0.4 * 255).round()),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );

    // If in selection mode, disable swipe to delete.
    if (selectionMode) {
      return card;
    }

    return Dismissible(
      key: ValueKey(user.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.tertiary.withAlpha((0.15 * 255).round()),
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: AppColors.tertiary,
          size: 24,
        ),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false; // Dialog handles the actual delete
      },
      child: card,
    );
  }

  Widget _avatar(ColorScheme scheme) {
    final hasImage = user.image.isNotEmpty;

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        gradient: hasImage ? null : AppColors.primaryGradientSubtle,
        image: hasImage
            ? DecorationImage(
                image: MemoryImage(base64Decode(user.image)),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: hasImage
          ? null
          : Center(
              child: Text(
                _initials,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
    );
  }

  Widget _info(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          user.name,
          style: AppTypography.titleSmall.copyWith(color: scheme.onSurface),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          user.title,
          style: AppTypography.bodySmall.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String get _initials {
    final parts = user.name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first.substring(0, parts.first.length.clamp(0, 2)).toUpperCase();
  }
}
