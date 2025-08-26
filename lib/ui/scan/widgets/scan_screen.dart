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

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  Future<void>? _initFuture;
  bool _cameraError = false;
  bool _permissionDenied = false;
  bool _flashOn = false;
  bool _isCapturing = false;
  bool _isPaused = false; // Track if camera is paused

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;

    // App state changed before we got the chance to initialize
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _pauseCamera();
    } else if (state == AppLifecycleState.resumed && !_isPaused) {
      _resumeCamera();
    }
  }

  Future<void> _initCamera() async {
    // Request permissions first
    final camStatus = await Permission.camera.request();
    
    if (!camStatus.isGranted) {
      if (mounted) {
        setState(() => _permissionDenied = true);
      }
      return;
    }

    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        if (mounted) {
          setState(() => _cameraError = true);
        }
        return;
      }

      final back = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );

      _controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      _initFuture = _controller!.initialize().then((_) {
        if (!mounted) return;
        // Set initial flash mode
        _controller?.setFlashMode(FlashMode.off);
      }).catchError((e) {
        if (mounted) {
          setState(() => _cameraError = true);
        }
      });

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Camera initialization error: $e');
      if (mounted) {
        setState(() => _cameraError = true);
      }
    }
  }

  Future<void> _pauseCamera() async {
    if (_controller != null && _controller!.value.isInitialized) {
      try {
        await _controller!.pausePreview();
        if (_flashOn) {
          await _controller!.setFlashMode(FlashMode.off);
        }
        _isPaused = true;
      } catch (e) {
        print('Error pausing camera: $e');
      }
    }
  }

  Future<void> _resumeCamera() async {
    if (_controller != null && 
        _controller!.value.isInitialized && 
        _isPaused) {
      try {
        await _controller!.resumePreview();
        if (_flashOn) {
          await _controller!.setFlashMode(FlashMode.torch);
        }
        _isPaused = false;
      } catch (e) {
        print('Error resuming camera: $e');
        // Try to reinitialize if resume fails
        _initCamera();
      }
    }
  }

  Future<void> _disposeCamera() async {
    final controller = _controller;
    _controller = null;
    
    if (controller != null) {
      try {
        // Turn off flash before disposing
        if (_flashOn) {
          await controller.setFlashMode(FlashMode.off);
        }
        await controller.pausePreview();
        await controller.dispose();
      } catch (e) {
        print('Error disposing camera: $e');
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeCamera();
    super.dispose();
  }

  Future<void> _captureAndNavigate() async {
    if (_isCapturing || 
        _controller == null || 
        !_controller!.value.isInitialized) return;

    setState(() => _isCapturing = true);

    try {
      // Take the picture first
      final file = await _controller!.takePicture();
      
      if (!mounted) return;

      // Pause camera before navigation to free resources
      await _pauseCamera();

      // Navigate to result screen
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanResultScreen(file: File(file.path)),
        ),
      );

      // Resume camera when returning
      if (mounted) {
        setState(() => _isCapturing = false);
        await _resumeCamera();
      }

    } catch (e) {
      print('Capture error: $e');
      if (mounted) {
        setState(() => _isCapturing = false);
        _showErrorDialog('Failed to capture image. Please try again.');
      }
    }
  }

  Future<void> _pickAndNavigate(ImageSource source) async {
    if (_isCapturing) return;

    // Check permissions
    if (Platform.isIOS) {
      final photos = await Permission.photos.status;
      if (!photos.isGranted) {
        final res = await Permission.photos.request();
        if (!res.isGranted) {
          _showPermissionDialog('Photos permission required to pick images.');
          return;
        }
      }
    } else if (Platform.isAndroid) {
      // For Android 13+ (API 33+), we need photo picker permission
      final deviceInfo = await Permission.photos.status;
      if (!deviceInfo.isGranted) {
        final res = await Permission.photos.request();
        if (!res.isGranted) {
          _showPermissionDialog('Media permission required to pick images.');
          return;
        }
      }
    }

    setState(() => _isCapturing = true);

    try {
      // Pause camera before opening picker to free resources
      await _pauseCamera();

      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1920, // Limit image size to prevent memory issues
        maxHeight: 1920,
        imageQuality: 90,
      );
      
      if (picked == null) {
        setState(() => _isCapturing = false);
        await _resumeCamera();
        return;
      }

      if (!mounted) return;

      // Navigate to result screen
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanResultScreen(file: File(picked.path)),
        ),
      );

      // Resume camera when returning
      if (mounted) {
        setState(() => _isCapturing = false);
        await _resumeCamera();
      }

    } catch (e) {
      print('Pick image error: $e');
      if (mounted) {
        setState(() => _isCapturing = false);
        await _resumeCamera();
        _showErrorDialog('Failed to pick image. Please try again.');
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || 
        !_controller!.value.isInitialized || 
        _isPaused) return;

    try {
      _flashOn = !_flashOn;
      await _controller!.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Flash toggle error: $e');
      // Flash toggle failed, revert state
      if (mounted) {
        setState(() => _flashOn = !_flashOn);
      }
    }
  }

  void _onViewFinderTap(TapDownDetails details, BoxConstraints constraints) {
    if (_controller == null || 
        !_controller!.value.isInitialized || 
        _isPaused) return;

    final offset = Offset(
      details.localPosition.dx / constraints.maxWidth,
      details.localPosition.dy / constraints.maxHeight,
    );

    try {
      _controller!.setFocusPoint(offset);
      _controller!.setExposurePoint(offset);
    } catch (e) {
      print('Focus/exposure error: $e');
    }
  }

  void _showPermissionDialog(String message) {
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Permission Needed'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await openAppSettings();
              // Try to reinitialize camera when returning from settings
              if (mounted) {
                _initCamera();
              }
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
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
            // Dispose camera before navigating back
            await _disposeCamera();
            if (mounted) {
              Navigator.of(context).maybePop();
            }
          },
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_permissionDenied)
            Container(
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
            )
          else if (_cameraError)
            Container(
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
            )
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
                                    backgroundColor: _flashOn 
                                        ? AppColors.primary 
                                        : Colors.black45,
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
                                  style: AppTextStyles.bodyM(context).copyWith(
                                    color: Colors.white,
                                  ),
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
                        onPressed: (_permissionDenied || _isCapturing) 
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
                        onPressed: (_permissionDenied || _isCapturing) 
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
}