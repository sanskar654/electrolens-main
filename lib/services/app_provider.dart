import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vibration/vibration.dart';
import '../models/component.dart';
import '../services/vision_service.dart';
import '../services/auth_service.dart';

class AppProvider with ChangeNotifier {
  final VisionService _visionService = VisionService();

  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isProcessing = false;
  ComponentModel? _selectedComponent;
  String? _lastScanImagePath;
  String? _scanErrorMessage;
  final List<ComponentModel> _scanHistory = [];

  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;
  bool get isProcessing => _isProcessing;
  ComponentModel? get selectedComponent => _selectedComponent;
  String? get lastScanImagePath => _lastScanImagePath;
  String? get scanErrorMessage => _scanErrorMessage;
  List<ComponentModel> get scanHistory => List.unmodifiable(_scanHistory);

  Future<void> initialize() async {
    final status = await Permission.camera.request();
    if (status.isPermanentlyDenied) {
      openAppSettings();
      return;
    }

    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      _controller = CameraController(
        _cameras![0],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> scanComponent(AuthService auth) async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _isProcessing) return;

    _isProcessing = true;
    _selectedComponent = null;
    _scanErrorMessage = null;
    notifyListeners();

    try {
      final XFile image = await _controller!.takePicture();
      _lastScanImagePath = image.path;
      print("SCANNER: Captured image → ${image.path}");

      final result = await _visionService.identifyComponent(image.path);

      if (result != null && result.id != 'scan_error') {
        print("SCANNER: Identified → ${result.name}");
        _selectedComponent = result;
        _addToHistory(result);
        auth.addPoints(50);
        Vibration.vibrate(pattern: [0, 100, 50, 100]);
      } else if (result != null && result.id == 'scan_error') {
        _scanErrorMessage = result.description;
      } else {
        _scanErrorMessage = "Could not identify. Please try with better lighting.";
      }
    } catch (e) {
      print("Scan error: $e");
      _scanErrorMessage = "Network error. Please check your connection.";
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> scanImageFromGallery(String path, AuthService auth) async {
    if (_isProcessing) return;

    _isProcessing = true;
    _selectedComponent = null;
    _scanErrorMessage = null;
    notifyListeners();

    try {
      _lastScanImagePath = path;
      print("GALLERY SCAN: Processing → $path");

      final result = await _visionService.identifyComponent(path);

      if (result != null && result.id != 'scan_error') {
        print("GALLERY SCAN: Identified → ${result.name}");
        _selectedComponent = result;
        _addToHistory(result);
        auth.addPoints(50);
        Vibration.vibrate(pattern: [0, 100, 50, 100]);
      } else if (result != null && result.id == 'scan_error') {
        _scanErrorMessage = result.description;
      } else {
        _scanErrorMessage = "Could not analyze image. Please try a clearer photo.";
      }
    } catch (e) {
      print("Gallery scan error: $e");
      _scanErrorMessage = "Error processing image: ${e.toString().substring(0, 80)}";
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void _addToHistory(ComponentModel component) {
    // Avoid duplicates at top
    if (_scanHistory.isNotEmpty && _scanHistory.first.id == component.id) return;
    _scanHistory.insert(0, component);
    if (_scanHistory.length > 20) _scanHistory.removeLast();
  }

  void resetScan() {
    _selectedComponent = null;
    _lastScanImagePath = null;
    _scanErrorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
