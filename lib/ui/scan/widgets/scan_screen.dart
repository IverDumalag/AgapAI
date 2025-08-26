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
  List<CameraDescription>? _cameras;
  bool _isInitializing = true;
  bool _cameraError = false;
  bool _permissionDenied = false;
  bool _flashOn = false;
  bool _isCapturing = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed) return;
    
    final CameraController? cameraController = _controller;
    
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.pausePreview();
    } else if (state == AppLifecycleState.resumed) {
      _onNewCameraSelected(cameraController.description);
    }
  }

  Future<void> _initializeCamera() async {
    if (_isDisposed) return;
    
    setState(() {
      _isInitializing = true;
      _cameraError = false;
      _permissionDenied = false;
    });

    // Request camera permission
    final status = await Permission.camera.request();
    
    if (!status.isGranted) {
      if (mounted && !_isDisposed) {
        setState(() {
          _permissionDenied = true;
          _isInitializing = false;
        });
      }
      return;
    }

    try {
      // Get available cameras
      _cameras = await availableCameras();
      
      if (_cameras == null || _cameras!.isEmpty) {
        if (mounted && !_isDisposed) {
          setState(() {
            _cameraError = true;
            _isInitializing = false;
          });
        }
        return;
      }

      // Select back camera or first available
      final camera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras!.first,
      );

      await _onNewCameraSelected(camera);
      
    } catch (e) {
      print('Camera initialization error: $e');
      if (mounted && !_isDisposed) {
        setState(() {
          _cameraError = true;
          _isInitializing = false;
        });
      }
    }
  }

  Future<void> _onNewCameraSelected(CameraDescription cameraDescription) async {
    if (_isDisposed) return;
    
    // Dispose existing controller
    final previousCameraController = _controller;
    if (previousCameraController != null) {
      // Changing camera, so dispose previous controller
      _controller = null;
      await previousCameraController.dispose();
    }

    // Create new controller
    final CameraController cameraController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    _controller = cameraController;

    // If the controller is disposed, don't proceed
    if (_isDisposed) {
      return;
    }

    try {
      await cameraController.initialize();
      await cameraController.setFlashMode(FlashMode.off);
    } catch (e) {
      print('Error initializing camera: $e');
      if (mounted && !_isDisposed) {
        setState(() {
          _cameraError = true;
          _isInitializing = false;
        });
      }
      return;
    }

    if (mounted && !_isDisposed) {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _disposeCamera();
    super.dispose();
  }

  Future<void> _disposeCamera() async {
    final controller = _controller;
    if (controller != null) {
      _controller = null;
      try {
        await controller.pausePreview();
        await controller.dispose();
      } catch (e) {
        print('Error disposing camera: $e');
      }
    }
  }

  Future<void> _captureAndNavigate() async {
    if (_isCapturing || 
        _controller == null || 
        !_controller!.value.isInitialized ||
        _isDisposed) return;

    setState(() => _isCapturing = true);

    try {
      final XFile file = await _controller!.takePicture();
      
      if (!mounted || _isDisposed) return;

      // Navigate to result screen
      final result = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanResultScreen(file: File(file.path)),
        ),
      );

      // Re-initialize camera when returning
      if (mounted && !_isDisposed) {
        setState(() => _isCapturing = false);
        // Small delay to ensure smooth transition
        await Future.delayed(const Duration(milliseconds: 300));
        if (!_isDisposed && _controller != null) {
          await _controller!.resumePreview();
        }
      }

    } catch (e) {
      print('Capture error: $e');
      if (mounted && !_isDisposed) {
        setState(() => _isCapturing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to capture image')),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    if (_isCapturing || _isDisposed) return;

    setState(() => _isCapturing = true);

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );

      if (image == null) {
        setState(() => _isCapturing = false);
        return;
      }

      if (!mounted || _isDisposed) return;

      // Navigate to result screen
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanResultScreen(file: File(image.path)),
        ),
      );

      if (mounted && !_isDisposed) {
        setState(() => _isCapturing = false);
      }

    } catch (e) {
      print('Gallery pick error: $e');
      if (mounted && !_isDisposed) {
        setState(() => _isCapturing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to pick image')),
        );
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized || _isDisposed) {
      return;
    }

    try {
      setState(() => _flashOn = !_flashOn);
      await _controller!.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
    } catch (e) {
      print('Flash toggle error: $e');
      setState(() => _flashOn = !_flashOn); // Revert on error
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _disposeCamera();
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Step 1 of 4',
              style: AppTextStyles.labelS(context).copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () async {
              await _disposeCamera();
              if (mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ),
        body: Stack(
          children: [
            // Camera preview or error states
            if (_permissionDenied)
              _buildPermissionDeniedWidget()
            else if (_cameraError)
              _buildCameraErrorWidget()
            else if (_isInitializing)
              const Center(child: CircularProgressIndicator(color: Colors.white))
            else if (_controller != null && _controller!.value.isInitialized)
              _buildCameraPreview()
            else
              const Center(child: CircularProgressIndicator(color: Colors.white)),

            // Bottom controls
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomControls(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(_controller!),
        
        // Scanning overlay
        Container(
          margin: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.primary.withOpacity(0.5),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        // Flash button
        Positioned(
          top: 20,
          right: 20,
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: _flashOn ? AppColors.primary : Colors.black45,
            ),
            onPressed: _toggleFlash,
            icon: Icon(
              _flashOn ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
            ),
          ),
        ),

        // Instructions
        Positioned(
          top: 100,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Position text within the frame',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyM(context).copyWith(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionDeniedWidget() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Camera permission required'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => openAppSettings(),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraErrorWidget() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Camera error'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _initializeCamera,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: (_isCapturing || _permissionDenied) ? null : _pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Gallery'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: (_isCapturing || _permissionDenied || !(_controller?.value.isInitialized ?? false)) 
                    ? null 
                    : _captureAndNavigate,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Scan'),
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
    );
  }
}