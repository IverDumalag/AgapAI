import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:agapai/ui/scan/view_model/scan_result_view_model.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/routing/routes.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class ScanResultScreen extends StatelessWidget {
  final File file;
  const ScanResultScreen({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    final input = InputImage.fromFile(file);
    return ChangeNotifierProvider(
      create: (_) => ScanResultViewModel(input),
      child: _ScanResultBody(file: file),
    );
  }
}

class _ScanResultBody extends StatefulWidget {
  final File file;
  const _ScanResultBody({required this.file});

  @override
  State<_ScanResultBody> createState() => _ScanResultBodyState();
}

class _ScanResultBodyState extends State<_ScanResultBody>
    with SingleTickerProviderStateMixin {
  bool _showExtractedText = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  ImageProvider? _imageProvider;
  ImageProvider? _fullscreenImageProvider;
  ImageStream? _imageStream;
  ImageStreamListener? _imageStreamListener;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    
    // Initialize image providers
    _initializeImageProviders();
  }
  
  void _initializeImageProviders() {
    // Thumbnail image provider with lower resolution
    _imageProvider = ResizeImage(
      FileImage(widget.file),
      width: 800,
      allowUpscaling: false,
    );
    
    // Full screen image provider with higher resolution
    _fullscreenImageProvider = ResizeImage(
      FileImage(widget.file),
      width: 1920,
      allowUpscaling: false,
    );
    
    // Preload the thumbnail image
    if (_imageProvider != null) {
      _imageStream = _imageProvider!.resolve(const ImageConfiguration());
      _imageStreamListener = ImageStreamListener(
        (ImageInfo image, bool synchronousCall) {
          // Image loaded successfully
          if (mounted) {
            setState(() {}); // Refresh UI once image is loaded
          }
        },
        onError: (dynamic exception, StackTrace? stackTrace) {
          print('Error loading image: $exception');
        },
      );
      _imageStream?.addListener(_imageStreamListener!);
    }
  }

  @override
  void dispose() {
    if (_imageStreamListener != null && _imageStream != null) {
      _imageStream!.removeListener(_imageStreamListener!);
    }
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScanResultViewModel>();
    
    return Scaffold(
      backgroundColor: Colors.white,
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
                  Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Step 2 of 4',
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
        actions: [
          IconButton(
            icon: Icon(
              _showExtractedText ? Icons.summarize : Icons.text_snippet,
              color: AppColors.primary,
            ),
            tooltip: _showExtractedText ? 'Show Summary' : 'Show Raw Text',
            onPressed: () {
              setState(() {
                _showExtractedText = !_showExtractedText;
              });
            },
          ),
        ],
      ),
      body: vm.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Processing your text...',
                    style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray),
                  ),
                ],
              ),
            )
          : vm.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                      const SizedBox(height: 16),
                      Text(
                        vm.error!,
                        style: AppTextStyles.bodyM(context).copyWith(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      // Compact image preview at top
                      Container(
                        margin: const EdgeInsets.fromLTRB(35, 12, 35, 16),
                        height: 80,
                        child: GestureDetector(
                          onTap: () => _showImageFullscreen(context),
                          child: Hero(
                            tag: 'scan-image-${widget.file.path}',
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.gray.withOpacity(0.3),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: Stack(
                                  children: [
                                    _imageProvider != null
                                        ? Image(
                                            image: _imageProvider!,
                                            width: double.infinity,
                                            height: 80,
                                            fit: BoxFit.cover,
                                            gaplessPlayback: true,
                                            errorBuilder: (context, error, stackTrace) {
                                              return _buildImageError();
                                            },
                                          )
                                        : _buildImageError(),
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.3),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 8,
                                      bottom: 8,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(
                                          Icons.fullscreen,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 8,
                                      bottom: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Source Image',
                                          style: AppTextStyles.labelS(context).copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Main content area - Focus on text
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 35),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: _showExtractedText
                                ? _buildExtractedTextView(vm.rawText)
                                : _buildSummaryView(vm),
                          ),
                        ),
                      ),

                      // Bottom action area
                      Container(
                        padding: const EdgeInsets.fromLTRB(35, 16, 35, 25),
                        child: SafeArea(
                          child: Column(
                            children: [
                              // Next step indicator
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.record_voice_over,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Next: Explain in your own words',
                                      style: AppTextStyles.labelM(context).copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Action button
                              SizedBox(
                                height: 56,
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: vm.summary.isEmpty
                                      ? null
                                      : () => context.push(AppRoutes.explain),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: AppColors.gray.withOpacity(0.3),
                                    elevation: vm.summary.isEmpty ? 0 : 2,
                                    shadowColor: AppColors.primary.withOpacity(0.3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        vm.summary.isEmpty
                                            ? Icons.hourglass_empty
                                            : Icons.mic,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        vm.summary.isEmpty
                                            ? 'Processing...'
                                            : 'Start Explaining',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildImageError() {
    return Container(
      color: AppColors.surfaceVariant,
      child: Center(
        child: Icon(
          Icons.image_not_supported,
          color: AppColors.gray,
          size: 32,
        ),
      ),
    );
  }

  Widget _buildSummaryView(ScanResultViewModel vm) {
    return Container(
      key: const ValueKey('summary'),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: vm.ttsPlaying
              ? AppColors.primary.withOpacity(0.3)
              : Colors.transparent,
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with TTS button
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                size: 20,
                color: AppColors.textDark.withOpacity(0.7),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'AI Summary',
                  style: AppTextStyles.titleM(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: vm.summary.isEmpty ? null : vm.toggleTts,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: vm.ttsPlaying
                          ? AppColors.primary
                          : AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          vm.ttsPlaying ? Icons.stop : Icons.volume_up,
                          color: vm.ttsPlaying
                              ? Colors.white
                              : AppColors.primary,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          vm.ttsPlaying ? 'Stop' : 'Listen',
                          style: AppTextStyles.labelM(context).copyWith(
                            color: vm.ttsPlaying
                                ? Colors.white
                                : AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Summary content
          Expanded(
            child: vm.summary.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Creating summary...',
                          style: AppTextStyles.bodyM(context).copyWith(
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  )
                : Scrollbar(
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: AppTextStyles.bodyL(context).copyWith(
                          color: AppColors.textDark,
                          height: 1.6,
                        ),
                        child: Text(vm.summary),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtractedTextView(String text) {
    return Container(
      key: const ValueKey('extracted'),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.text_snippet,
                size: 20,
                color: AppColors.textDark.withOpacity(0.7),
              ),
              const SizedBox(width: 8),
              Text(
                'Extracted Text',
                style: AppTextStyles.titleM(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: text.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.text_fields,
                          size: 48,
                          color: AppColors.gray.withOpacity(0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No text detected in image',
                          style: AppTextStyles.bodyM(context).copyWith(
                            color: AppColors.gray,
                          ),
                        ),
                      ],
                    ),
                  )
                : Scrollbar(
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      child: Text(
                        text,
                        style: AppTextStyles.bodyM(context).copyWith(
                          color: AppColors.textDark,
                          height: 1.5,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
  
  void _showImageFullscreen(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black87,
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: Stack(
                  children: [
                    Center(
                      child: Hero(
                        tag: 'scan-image-${widget.file.path}',
                        child: InteractiveViewer(
                          minScale: 0.5,
                          maxScale: 4.0,
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width,
                              maxHeight: MediaQuery.of(context).size.height * 0.9,
                            ),
                            child: _fullscreenImageProvider != null
                                ? Image(
                                    image: _fullscreenImageProvider!,
                                    fit: BoxFit.contain,
                                    gaplessPlayback: true,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: AppColors.surfaceVariant,
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.broken_image,
                                                size: 64,
                                                color: AppColors.gray,
                                              ),
                                              const SizedBox(height: 16),
                                              Text(
                                                'Failed to load image',
                                                style: TextStyle(color: AppColors.gray),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : Container(
                                    color: AppColors.surfaceVariant,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16,
                      right: 16,
                      child: IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 24),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }
}