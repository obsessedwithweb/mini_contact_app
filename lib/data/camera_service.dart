import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

/// Service to handle camera hardware detection and availability.
class CameraService {
  CameraService._();
  static final CameraService instance = CameraService._();

  /// Check if any camera hardware is available on the device.
  Future<bool> hasCamera() async {
    final cameras = await getAvailableCameras();
    return cameras.isNotEmpty;
  }

  /// Get list of all available cameras.
  Future<List<CameraDescription>> getAvailableCameras() async {
    if (kIsWeb) return [];
    
    try {
      return await availableCameras();
    } catch (e) {
      debugPrint('Error detecting cameras: $e');
      // Return empty list but don't cache it, so we can retry later.
      return [];
    }
  }
}
