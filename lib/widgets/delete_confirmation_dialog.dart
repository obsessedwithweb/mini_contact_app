import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Confirmation dialog for destructive actions.
///
/// Uses `tertiary` (#FFB691) for the danger button per DESIGN.md.
class DeleteConfirmationDialog extends StatelessWidget {
  const DeleteConfirmationDialog({
    super.key,
    this.userName,
    this.userCount,
  });

  final String? userName;
  final int? userCount;

  /// Show the dialog and return `true` if user confirmed deletion.
  static Future<bool> show(BuildContext context, {String? userName, int? userCount}) {
    return showDialog<bool>(
      context: context,
      builder: (_) => DeleteConfirmationDialog(userName: userName, userCount: userCount),
    ).then((value) => value ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      icon: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.tertiary.withAlpha((0.12 * 255).round()),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.tertiary,
          size: 28,
        ),
      ),
      title: Text(
        userCount != null ? 'Delete Selected?' : 'Delete Record',
        style: AppTypography.titleLarge.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
      content: Text(
        userCount != null 
          ? 'Are you sure you want to remove $userCount contacts? This action cannot be undone.'
          : 'Are you sure you want to remove "$userName"? This action cannot be undone.',
        style: AppTypography.bodyMedium.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.onSurfaceVariant,
                  side: BorderSide(
                    color: AppColors.outlineVariant.withAlpha((0.3 * 255).round()),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: AppTypography.labelLarge.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tertiary,
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  ),
                ),
                child: Text(
                  'Delete',
                  style: AppTypography.labelLarge.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
