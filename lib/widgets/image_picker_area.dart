import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// A tappable area for picking an image from camera or gallery.
///
/// Displays a dashed-outline placeholder when no image is set,
/// and the chosen image as a clipped preview otherwise.
/// On desktop (Linux/Windows/macOS), only gallery is available.
class ImagePickerArea extends StatelessWidget {
  const ImagePickerArea({
    super.key,
    required this.imageBase64,
    required this.onImagePicked,
  });

  /// Current image as a Base64 string, or empty.
  final String imageBase64;

  /// Called with the new Base64 string when an image is selected.
  final ValueChanged<String> onImagePicked;

  bool get _isDesktop =>
      !kIsWeb &&
      (Platform.isLinux || Platform.isWindows || Platform.isMacOS);

  Future<void> _pickImage(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;

    ImageSource source;

    if (_isDesktop) {
      // Camera not supported on desktop — go straight to gallery.
      source = ImageSource.gallery;
    } else {
      // Mobile: show bottom sheet to choose.
      final picked = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: scheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withAlpha((0.3 * 255).round()),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Choose Photo',
                  style: AppTypography.titleMedium.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha((0.12 * 255).round()),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'Take Photo',
                    style: AppTypography.bodyLarge.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    'Use your camera',
                    style: AppTypography.bodySmall.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, ImageSource.camera),
                ),
                ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha((0.12 * 255).round()),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    ),
                    child: const Icon(
                      Icons.photo_library_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'Choose from Gallery',
                    style: AppTypography.bodyLarge.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    'Select an existing photo',
                    style: AppTypography.bodySmall.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      );

      if (picked == null) return;
      source = picked;
    }

    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 95,
    );

    if (xFile == null) return;

    final bytes = await File(xFile.path).readAsBytes();
    final encoded = base64Encode(bytes);
    onImagePicked(encoded);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasImage = imageBase64.isNotEmpty;

    return GestureDetector(
      onTap: () => _pickImage(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl * 2),
          color: hasImage ? null : scheme.surfaceContainerLow,
          border: hasImage
              ? null
              : Border.all(
                  color: AppColors.outlineVariant.withAlpha((0.25 * 255).round()),
                  width: 1.5,
                ),
          image: hasImage
              ? DecorationImage(
                  image: MemoryImage(base64Decode(imageBase64)),
                  fit: BoxFit.cover,
                )
              : null,
          boxShadow: hasImage
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha((0.08 * 255).round()),
                    blurRadius: 32,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: hasImage
            ? null
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    color: scheme.onSurfaceVariant,
                    size: 28,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isDesktop ? 'Browse…' : 'Add Photo',
                    style: AppTypography.labelSmall.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
