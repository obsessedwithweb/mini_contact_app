import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/camera_service.dart';
import '../screens/camera_picker_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// A tappable area for picking an image from camera or gallery.
///
/// Displays a dashed-outline placeholder when no image is set,
/// and the chosen image as a clipped preview otherwise.
class ImagePickerArea extends StatefulWidget {
  const ImagePickerArea({
    super.key,
    required this.imageBase64,
    required this.onImagePicked,
  });

  /// Current image as a Base64 string, or empty.
  final String imageBase64;

  /// Called with the new Base64 string when an image is selected.
  final ValueChanged<String> onImagePicked;

  @override
  State<ImagePickerArea> createState() => _ImagePickerAreaState();
}

class _ImagePickerAreaState extends State<ImagePickerArea> {
  bool _hasCamera = false;
  bool _isCheckingHardware = true;

  @override
  void initState() {
    super.initState();
    _checkHardware();
  }

  Future<void> _checkHardware() async {
    final hasCamera = await CameraService.instance.hasCamera();
    if (mounted) {
      setState(() {
        _hasCamera = hasCamera;
        _isCheckingHardware = false;
      });
    }
  }

  bool get _isWindows => !kIsWeb && Platform.isWindows;

  Future<void> _pickImage(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;

    ImageSource? source;

    // Show bottom sheet to choose.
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
                enabled: _hasCamera,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _hasCamera 
                        ? AppColors.primary.withAlpha((0.12 * 255).round())
                        : scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  ),
                  child: Icon(
                    Icons.camera_alt_outlined,
                    color: _hasCamera ? AppColors.primary : scheme.onSurfaceVariant.withAlpha((0.4 * 255).round()),
                    size: 22,
                  ),
                ),
                title: Text(
                  'Take Photo',
                  style: AppTypography.bodyLarge.copyWith(
                    color: _hasCamera ? scheme.onSurface : scheme.onSurfaceVariant.withAlpha((0.6 * 255).round()),
                  ),
                ),
                subtitle: Text(
                  _isCheckingHardware 
                      ? 'Checking hardware...' 
                      : _hasCamera 
                          ? 'Use your camera' 
                          : 'No camera found or unsupported',
                  style: AppTypography.bodySmall.copyWith(
                    color: scheme.onSurfaceVariant.withAlpha((0.6 * 255).round()),
                  ),
                ),
                onTap: _hasCamera ? () => Navigator.pop(ctx, ImageSource.camera) : null,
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

    String? imagePath;

    if (source == ImageSource.camera && _isWindows) {
      // Use custom camera picker for Windows as image_picker doesn't support it
      if (!context.mounted) return;
      imagePath = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => const CameraPickerScreen()),
      );
    } else {
      // Use standard image_picker for gallery or mobile camera
      final picker = ImagePicker();
      final xFile = await picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 95,
      );
      imagePath = xFile?.path;
    }

    if (imagePath == null) return;

    final bytes = await File(imagePath).readAsBytes();
    final encoded = base64Encode(bytes);
    widget.onImagePicked(encoded);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasImage = widget.imageBase64.isNotEmpty;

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
                  image: MemoryImage(base64Decode(widget.imageBase64)),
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
                    _hasCamera ? 'Add Photo' : 'Browse…',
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
