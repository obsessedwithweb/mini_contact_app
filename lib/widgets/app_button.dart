import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Design-system button with three variants:
/// - [AppButtonVariant.primary]   — gradient fill
/// - [AppButtonVariant.secondary] — surface fill
/// - [AppButtonVariant.tertiary]  — ghost (text only)
enum AppButtonVariant { primary, secondary, tertiary }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return switch (variant) {
      AppButtonVariant.primary => _PrimaryButton(
          label: label,
          onPressed: onPressed,
          icon: icon,
          isLoading: isLoading,
          isExpanded: isExpanded,
        ),
      AppButtonVariant.secondary => _buildSecondary(context, scheme),
      AppButtonVariant.tertiary => _buildTertiary(context, scheme),
    };
  }

  Widget _buildSecondary(BuildContext context, ColorScheme scheme) {
    final child = _buttonContent(
      scheme.onSurface,
      isLoading,
    );
    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: scheme.surfaceContainerHighest,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        textStyle: AppTypography.labelMedium,
      ),
      child: child,
    );

    return isExpanded ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _buildTertiary(BuildContext context, ColorScheme scheme) {
    final child = _buttonContent(scheme.primary, isLoading);
    final button = TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        ),
        textStyle: AppTypography.labelMedium,
      ),
      child: child,
    );

    return isExpanded ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _buttonContent(Color color, bool loading) {
    if (loading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: color,
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(label),
        ],
      );
    }

    return Text(label);
  }
}

/// Primary button with gradient background.
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || isLoading;

    return Container(
      width: isExpanded ? double.infinity : null,
      decoration: BoxDecoration(
        gradient: disabled ? null : AppColors.primaryGradient,
        color: disabled
            ? AppColors.outlineVariant.withAlpha((0.3 * 255).round())
            : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: disabled
            ? null
            : [
                BoxShadow(
                  color: AppColors.primary.withAlpha((0.08 * 255).round()),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: disabled ? null : onPressed,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          splashColor: Colors.white.withAlpha((0.1 * 255).round()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Center(child: _content()),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    if (isLoading) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      );
    }

    final textWidget = Text(
      label,
      style: AppTypography.labelLarge.copyWith(
        color: AppColors.onPrimary,
        fontWeight: FontWeight.w600,
      ),
    );

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.onPrimary),
          const SizedBox(width: 8),
          textWidget,
        ],
      );
    }

    return textWidget;
  }
}
