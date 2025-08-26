import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'scan_result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraController? _controller;
  Future<void>? _initFuture;
  bool _cameraError = false;
  bool _permissionDenied = false;
  bool _flashOn = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    // Request permissions first (camera + photos for gallery access)
    final camStatus = await Permission.camera.request();
    final photosStatus = Platform.isIOS ? await Permission.photos.request() : await Permission.storage.request();
    if (!camStatus.isGranted) {
      setState(() => _permissionDenied = true);
      return;
    }
    if (!photosStatus.isGranted) {
      // Not critical for camera preview, proceed but gallery upload will be blocked later
    }
    try {
      final cams = await availableCameras();
      final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
      _controller = CameraController(back, ResolutionPreset.medium, enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
      _initFuture = _controller!.initialize().then((_) {
        if (!mounted) return;
        // Sync flash mode with state (default off)
        _controller!.setFlashMode(FlashMode.off);
      });
      setState(() {});
    } catch (e) {
      setState(() => _cameraError = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _captureAndNavigate() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      final file = await _controller!.takePicture();
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ScanResultScreen(file: File(file.path)),
      ));
    } catch (_) {}
  }

  Future<void> _pickAndNavigate(ImageSource source) async {
    // Ensure permission still granted
    if (Platform.isIOS) {
      final photos = await Permission.photos.status;
      if (!photos.isGranted) {
        final res = await Permission.photos.request();
        if (!res.isGranted) {
          _showPermissionDialog('Photos permission required to pick images.');
          return;
        }
      }
    } else {
      final storage = await Permission.storage.status;
      if (!storage.isGranted) {
        final res = await Permission.storage.request();
        if (!res.isGranted) {
          _showPermissionDialog('Storage permission required to pick images.');
          return;
        }
      }
    }
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked == null) return;
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ScanResultScreen(file: File(picked.path)),
    ));
  }

  void _toggleFlash() async {
    if (_controller == null) return;
    try {
      _flashOn = !_flashOn;
      await _controller!.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() {});
    } catch (_) {}
  }

  void _onViewFinderTap(TapDownDetails details, BoxConstraints constraints) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    final offset = Offset(
      details.localPosition.dx / constraints.maxWidth,
      details.localPosition.dy / constraints.maxHeight,
    );
    _controller!.setFocusPoint(offset);
    _controller!.setExposurePoint(offset);
  }

  void _showPermissionDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Permission Needed'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scan', style: AppTextStyles.titleM(context).copyWith(color: AppColors.primary)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          color: AppColors.primary,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_permissionDenied)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, size: 64, color: Colors.grey.shade600),
                    const SizedBox(height: 16),
                    Text('Camera permission denied', style: AppTextStyles.titleS(context).copyWith(color: AppColors.textDark)),
                    const SizedBox(height: 8),
                    Text('Enable camera access in system settings to scan documents.', textAlign: TextAlign.center, style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray)),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        await openAppSettings();
                      },
                      child: const Text('Open Settings'),
                    ),
                  ],
                ),
              ),
            )
          else if (_cameraError)
            Center(child: Text('Camera unavailable', style: AppTextStyles.bodyM(context).copyWith(color: Colors.red)))
          else if (_initFuture == null)
            const Center(child: CircularProgressIndicator())
          else
            FutureBuilder(
              future: _initFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return LayoutBuilder(
                    builder: (context, constraints) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) => _onViewFinderTap(d, constraints),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CameraPreview(_controller!),
                          Positioned(
                            top: 20,
                            right: 20,
                            child: IconButton(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black45,
                              ),
                              onPressed: _toggleFlash,
                              icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          // Gradient overlay bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.55), Colors.black.withOpacity(0.0)],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                        backgroundColor: Colors.white.withOpacity(0.15),
                      ),
                      onPressed: _permissionDenied ? null : () => _pickAndNavigate(ImageSource.gallery),
                      icon: const Icon(Icons.upload),
                      label: const Text('Upload'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _permissionDenied ? null : _captureAndNavigate,
                      icon: const Icon(Icons.document_scanner),
                      label: const Text('Scan'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
