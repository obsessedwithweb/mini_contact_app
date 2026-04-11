import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Camera interface for capturing profile photos.
///
/// Uses the low-level [CameraPlatform] interface directly instead of
/// [CameraController]. This is intentional: [CameraController] wraps
/// [CameraPlatform] with extra lifecycle logic that causes a crash on
/// camera_windows (texture handoff fails during preview init).
/// The official camera_windows example uses this exact same approach.
class CameraPickerScreen extends StatefulWidget {
  const CameraPickerScreen({super.key});

  @override
  State<CameraPickerScreen> createState() => _CameraPickerScreenState();
}

class _CameraPickerScreenState extends State<CameraPickerScreen> {
  List<CameraDescription> _cameras = [];
  int _cameraId = -1;
  int _selectedCameraIndex = 0;
  bool _isInitializing = true;
  String? _error;
  Size _previewSize = Size.zero;

  StreamSubscription<CameraErrorEvent>? _errorSub;
  StreamSubscription<CameraClosingEvent>? _closingSub;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (mounted) setState(() { _isInitializing = true; _error = null; });

    try {
      _cameras = await CameraPlatform.instance.availableCameras();
    } catch (e) {
      if (mounted) setState(() { _error = 'Could not list cameras: $e'; _isInitializing = false; });
      return;
    }

    if (_cameras.isEmpty) {
      if (mounted) setState(() { _error = 'No cameras found.'; _isInitializing = false; });
      return;
    }

    await _startCamera(_cameras[_selectedCameraIndex]);
  }

  Future<void> _startCamera(CameraDescription description) async {
    if (mounted) setState(() { _isInitializing = true; _error = null; });

    await _teardownCamera();

    int id;
    try {
      id = await CameraPlatform.instance.createCamera(
        description,
        ResolutionPreset.medium,
        enableAudio: false,
      );
    } catch (e) {
      if (mounted) setState(() { _error = 'Failed to open camera: $e'; _isInitializing = false; });
      return;
    }

    _errorSub = CameraPlatform.instance
        .onCameraError(id)
        .listen((CameraErrorEvent event) {
      if (mounted) setState(() => _error = event.description);
    });

    _closingSub = CameraPlatform.instance
        .onCameraClosing(id)
        .listen((_) {
      if (mounted) setState(() => _error = 'Camera closed unexpectedly.');
    });

    // Subscribe BEFORE calling initializeCamera so we don't miss the event.
    final initializedFuture =
        CameraPlatform.instance.onCameraInitialized(id).first;

    try {
      await CameraPlatform.instance.initializeCamera(id);
    } catch (e) {
      if (mounted) setState(() { _error = 'Camera init failed: $e'; _isInitializing = false; });
      await _teardownCamera();
      return;
    }

    CameraInitializedEvent event;
    try {
      event = await initializedFuture.timeout(const Duration(seconds: 5));
    } on TimeoutException {
      if (mounted) setState(() { _error = 'Camera timed out.'; _isInitializing = false; });
      return;
    }

    if (!mounted) return;
    setState(() {
      _cameraId = id;
      _previewSize = Size(event.previewWidth, event.previewHeight);
      _isInitializing = false;
    });
  }

  Future<void> _teardownCamera() async {
    await _errorSub?.cancel();
    _errorSub = null;
    await _closingSub?.cancel();
    _closingSub = null;
    if (_cameraId != -1) {
      try { await CameraPlatform.instance.dispose(_cameraId); } catch (_) {}
      _cameraId = -1;
    }
  }

  void _toggleCamera() {
    if (_cameras.length < 2 || _isInitializing) return;
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    _startCamera(_cameras[_selectedCameraIndex]);
  }

  Future<void> _takePhoto() async {
    if (_cameraId == -1 || _isInitializing) return;
    try {
      final file = await CameraPlatform.instance.takePicture(_cameraId);
      if (mounted) Navigator.pop(context, file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not capture: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _teardownCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Take Photo', style: TextStyle(color: Colors.white)),
        actions: [
          if (_cameras.length > 1)
            IconButton(
              icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white),
              onPressed: _isInitializing ? null : _toggleCamera,
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isInitializing) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text('Starting camera…', style: TextStyle(color: Colors.white70)),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: AppColors.tertiary, size: 48),
              const SizedBox(height: 16),
              Text(
                _error!,
                style: AppTypography.bodyLarge.copyWith(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _initCamera, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final preview = CameraPlatform.instance.buildPreview(_cameraId);

    return Column(
      children: [
        Expanded(
          child: ClipRect(
            child: Center(
              child: _previewSize != Size.zero
                  ? AspectRatio(
                      aspectRatio: _previewSize.width / _previewSize.height,
                      child: preview,
                    )
                  : preview,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: GestureDetector(
              onTap: _takePhoto,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                ),
                child: Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}