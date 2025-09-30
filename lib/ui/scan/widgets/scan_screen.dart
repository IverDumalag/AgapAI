import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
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

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  Future<void>? _initFuture;
  bool _cameraError = false;
  bool _permissionDenied = false;
  bool _flashOn = false;
  bool _isCapturing = false;
  bool _isPaused = false; // Track if camera is paused
  bool _navigating = false; // Prevent double navigations / race

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        if (!_navigating) {
          _pauseCamera();
        }
        break;
      case AppLifecycleState.resumed:
        if (!_navigating && _isPaused) {
          _resumeCamera();
        }
        break;
      case AppLifecycleState.detached:
        // App is being terminated, dispose camera
        _disposeCamera();
        break;
      default:
        break;
    }
  }

  Future<void> _initCamera() async {
    try {
      // Check camera permission first
      final camStatus = await Permission.camera.request();
      if (!camStatus.isGranted) {
        if (mounted) {
          setState(() => _permissionDenied = true);
        }
        return;
      }

      // Get available cameras with error handling
      List<CameraDescription> cams = [];
      try {
        cams = await availableCameras();
      } catch (e) {
        debugPrint('Error getting available cameras: $e');
        if (mounted) setState(() => _cameraError = true);
        return;
      }

      if (cams.isEmpty) {
        debugPrint('No cameras available');
        if (mounted) setState(() => _cameraError = true);
        return;
      }

      // Find back camera or use first available
      final back = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );

      // Dispose existing controller if any
      if (_controller != null) {
        try {
          await _controller!.dispose();
        } catch (e) {
          debugPrint('Error disposing old controller: $e');
        }
      }

      // Create new camera controller with conservative settings
      _controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      _initFuture = _controller!.initialize().then((_) async {
        if (!mounted) return;
        
        // Set initial camera settings with error handling
        try {
          await _controller?.setFlashMode(FlashMode.off);
          await _controller?.setFocusMode(FocusMode.auto);
          await _controller?.setExposureMode(ExposureMode.auto);
          debugPrint('Camera initialized successfully');
        } catch (e) {
          debugPrint('Error setting camera modes: $e');
          // Continue even if some settings fail
        }
        
        if (mounted) setState(() {});
      }).catchError((e) {
        debugPrint('Camera initialization error: $e');
        if (mounted) setState(() => _cameraError = true);
      });

      if (mounted) setState(() {});
      
    } catch (e) {
      debugPrint('Critical camera initialization error: $e');
      if (mounted) setState(() => _cameraError = true);
    }
  }

  Future<void> _pauseCamera() async {
    if (_controller != null && _controller!.value.isInitialized && !_isPaused) {
      try {
        // Turn off flash first to avoid surface conflicts
        if (_flashOn) {
          await _controller!.setFlashMode(FlashMode.off);
        }
        
        // Pause preview but keep surface alive
        await _controller!.pausePreview();
        _isPaused = true;
        debugPrint('Camera paused successfully');
      } catch (e) {
        debugPrint('Error pausing camera: $e');
      }
    }
  }

  Future<void> _resumeCamera() async {
    if (_controller != null && _controller!.value.isInitialized && _isPaused) {
      try {
        // Resume preview
        await _controller!.resumePreview();
        
        // Restore flash if it was on
        if (_flashOn) {
          await _controller!.setFlashMode(FlashMode.torch);
        }
        
        _isPaused = false;
        debugPrint('Camera resumed successfully');
      } catch (e) {
        debugPrint('Error resuming camera: $e');
        // If resume fails, try to reinitialize
        _isPaused = false;
        await _initCamera();
      }
    }
  }

  Future<void> _disposeCamera() async {
    final controller = _controller;
    _controller = null;
    _initFuture = null;

    if (controller != null) {
      try {
        // Turn off flash before disposing
        if (_flashOn) {
          await controller.setFlashMode(FlashMode.off);
          _flashOn = false;
        }
        
        // Pause preview first to stop active surface usage
        await controller.pausePreview();
        
        // Add a small delay to ensure surfaces are properly released
        await Future.delayed(const Duration(milliseconds: 100));
        
        // Dispose the controller
        await controller.dispose();
      } catch (e) {
        // Log the error but don't throw to prevent cascading issues
        debugPrint('Error disposing camera: $e');
      }
    }
  }

  Future<void> _navigateToResult(File file) async {
    if (!mounted) return;
    
    debugPrint('Starting navigation to result screen with file: ${file.path}');
    debugPrint('File exists: ${file.existsSync()}');
    debugPrint('File size: ${file.existsSync() ? file.lengthSync() : 'N/A'} bytes');
    
    _navigating = true;
    
    // Pause camera instead of disposing to prevent surface abandonment
    await _pauseCamera();
    
    try {
      // Navigate to result screen
      debugPrint('Navigating to ScanResultScreen...');
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanResultScreen(file: file),
        ),
      );
      debugPrint('Returned from ScanResultScreen');
    } catch (e) {
      debugPrint('Error during navigation: $e');
    }

    // After returning from navigation, properly handle camera state
    if (mounted) {
      setState(() {
        _isCapturing = false;
        _navigating = false;
      });
      
      // Resume camera or reinitialize if needed
      try {
        if (_controller != null && _controller!.value.isInitialized) {
          await _resumeCamera();
        } else {
          await _initCamera();
        }
      } catch (e) {
        debugPrint('Error resuming camera after navigation: $e');
        await _initCamera();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Dispose camera synchronously to avoid race conditions
    _disposeCamera();
    super.dispose();
  }

  Future<void> _captureAndNavigate() async {
    if (_isCapturing || _controller == null || !_controller!.value.isInitialized || _navigating) return;

    setState(() => _isCapturing = true);

    try {
      // Capture image without interrupting the camera surface
      final file = await _controller!.takePicture();
      if (!mounted) return;

      // Navigate with the captured file (camera surface stays alive)
      await _navigateToResult(File(file.path));
    } catch (e) {
      debugPrint('Image capture error: $e');
      if (mounted) {
        setState(() => _isCapturing = false);
        _showErrorDialog('Failed to capture image. Please try again.');
      }
    }
  }

  Future<void> _pickAndNavigate(ImageSource source) async {
    if (_isCapturing || _navigating) return;

    setState(() => _isCapturing = true);

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );

      if (picked == null) {
        if (mounted) setState(() => _isCapturing = false);
        return;
      }

      if (!mounted) return;
      await _navigateToResult(File(picked.path));
    } catch (e) {
      if (mounted) {
        setState(() => _isCapturing = false);
        _showErrorDialog('Failed to pick image. Please try again.');
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized || _isPaused) return;

    try {
      _flashOn = !_flashOn;
      await _controller!.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _flashOn = !_flashOn);
    }
  }

  void _onViewFinderTap(TapDownDetails details, BoxConstraints constraints) {
    if (_controller == null || !_controller!.value.isInitialized || _isPaused) return;

    final offset = Offset(
      details.localPosition.dx / constraints.maxWidth,
      details.localPosition.dy / constraints.maxHeight,
    );

    try {
      _controller!.setFocusPoint(offset);
      _controller!.setExposurePoint(offset);
    } catch (_) {}
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.document_scanner, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Step 1 of 4',
                    style: AppTextStyles.labelS(context).copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          color: Colors.white,
          onPressed: () async {
            await _disposeCamera();
            if (mounted) Navigator.of(context).maybePop();
          },
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_permissionDenied)
            _buildPermissionDenied()
          else if (_cameraError)
            _buildCameraError()
          else if (_initFuture == null)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else
            FutureBuilder(
              future: _initFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (_controller != null && _controller!.value.isInitialized) {
                    return LayoutBuilder(
                      builder: (context, constraints) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => _onViewFinderTap(d, constraints),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CameraPreview(_controller!),
                            // Scanning overlay
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                              margin: const EdgeInsets.all(40),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 2,
                                  ),
                                ),
                                margin: const EdgeInsets.all(20),
                              ),
                            ),
                            // Flash toggle
                            Positioned(
                              top: 20,
                              right: 20,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                child: IconButton(
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        _flashOn ? AppColors.primary : Colors.black45,
                                  ),
                                  onPressed: _toggleFlash,
                                  icon: Icon(
                                    _flashOn ? Icons.flash_on : Icons.flash_off,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            // Instructions
                            Positioned(
                              top: 100,
                              left: 20,
                              right: 20,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Position text within the frame and tap Scan',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyM(context)
                                      .copyWith(color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                }
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              },
            ),

          // Bottom controls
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
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.black.withOpacity(0.0),
                  ],
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          backgroundColor: Colors.white.withOpacity(0.15),
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: (_permissionDenied || _isCapturing || _navigating)
                            ? null
                            : () => _pickAndNavigate(ImageSource.gallery),
                        icon: _isCapturing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.photo_library),
                        label: Text(_isCapturing ? 'Loading...' : 'Gallery'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (_permissionDenied || _isCapturing || _navigating)
                            ? null
                            : _captureAndNavigate,
                        icon: _isCapturing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.camera_alt),
                        label: Text(_isCapturing ? 'Capturing...' : 'Scan'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(50),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionDenied() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 64, color: Colors.grey.shade600),
              const SizedBox(height: 16),
              Text(
                'Camera permission denied',
                style: AppTextStyles.titleS(context).copyWith(
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enable camera access in system settings to scan documents.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.gray,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  await openAppSettings();
                  // Try to reinitialize when returning
                  if (mounted) {
                    setState(() => _permissionDenied = false);
                    _initCamera();
                  }
                },
                icon: const Icon(Icons.settings),
                label: const Text('Open Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraError() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.camera_alt_outlined, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Camera unavailable',
              style: AppTextStyles.titleS(context).copyWith(color: Colors.red),
            ),
            const SizedBox(height: 8),
            Text(
              'Please check camera permissions and try again.',
              style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() => _cameraError = false);
                _initCamera();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}