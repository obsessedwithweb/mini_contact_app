import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutUsDialog extends StatelessWidget {
  const AboutUsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'About Us',
      barrierColor: Colors.black.withAlpha((0.5 * 255).round()),
      transitionDuration: const Duration(milliseconds: 400),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack).value,
          child: Opacity(
            opacity: anim1.value,
            child: child,
          ),
        );
      },
      pageBuilder: (context, anim1, anim2) => const AboutUsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                isDark ? scheme.surfaceContainerHigh.withAlpha((0.8 * 255).round()) : Colors.white.withAlpha((0.8 * 255).round()),
                isDark ? Colors.black.withAlpha((0.8 * 255).round()) : scheme.surfaceContainerLow.withAlpha((0.8 * 255).round()),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((0.2 * 255).round()),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: AppColors.primary.withAlpha((0.15 * 255).round()),
                blurRadius: 24,
                spreadRadius: -8,
              ),
            ],
            border: Border.all(
              color: Colors.white.withAlpha((isDark ? 0.1 : 0.3 * 255).round()),
              width: 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha((0.15 * 255).round()),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withAlpha((0.3 * 255).round()),
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.contacts_rounded,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // App Name & Version
                    Text(
                      'Premium Contacts',
                      style: AppTypography.headlineSmall.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: scheme.onSurfaceVariant.withAlpha((0.15 * 255).round()),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'v1.0.0',
                        style: AppTypography.labelSmall.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Details
                    _buildDetailRow(context, Icons.person_outline_rounded, 'Developer', 'RMA/ G1'),
                    const SizedBox(height: 12),
                    _buildDetailRow(context, Icons.update_rounded, 'Last Update', '10 April 2026'),
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      context, 
                      Icons.code_rounded, 
                      'GitHub', 
                      'obsessedwithweb',
                      url: 'https://github.com/obsessedwithweb/mini_contact_app',
                    ),
                    
                    const SizedBox(height: 32),

                    // Close Button
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: 'Close',
                        onPressed: () => Navigator.pop(context),
                        isExpanded: true,
                        // Tertiary or secondary style to fit the close action nicely
                        // the primary color might be too aggressive
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value, {String? url}) {
    final scheme = Theme.of(context).colorScheme;
    Widget valueWidget = Text(
      value,
      style: AppTypography.bodyMedium.copyWith(
        color: url != null ? scheme.primary : scheme.onSurfaceVariant,
        fontWeight: FontWeight.w500,
        decoration: url != null ? TextDecoration.underline : null,
        decorationColor: url != null ? scheme.primary : null,
      ),
    );

    if (url != null) {
      valueWidget = GestureDetector(
        onTap: () async {
          final uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        },
        child: valueWidget,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: AppColors.primary.withAlpha((0.8 * 255).round())),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.bodyLarge.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              valueWidget,
            ],
          ),
        ),
      ],
    );
  }
}
