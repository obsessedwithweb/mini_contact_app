import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../theme/app_theme.dart';

class UnsavedChangesDialog extends StatelessWidget {
  const UnsavedChangesDialog({super.key});

  /// Displays the dialog and returns true if changes should be discarded,
  /// or false if the user wants to stay on the screen.
  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => const UnsavedChangesDialog(),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      ),
      title: Text(
        'Discard Changes?',
        style: AppTypography.headlineSmall.copyWith(
          color: scheme.onSurface,
        ),
      ),
      content: Text(
        'You have unsaved changes. Are you sure you want to go back? Your changes will be lost.',
        style: AppTypography.bodyLarge.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false), // Cancel, stay
          child: Text(
            'Keep Editing',
            style: AppTypography.labelLarge.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          ),
          onPressed: () => Navigator.pop(context, true), // Discard
          child: Text(
            'Discard',
            style: AppTypography.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
