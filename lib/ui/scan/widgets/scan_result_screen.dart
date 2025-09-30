import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:agapai/ui/scan/view_model/scan_result_view_model.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/services/scan_data_service.dart';

class ScanResultScreen extends StatelessWidget {
  final File file;
  const ScanResultScreen({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    // Verify file exists before creating InputImage
    if (!file.existsSync()) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(
          child: Text('Image file not found. Please try capturing again.'),
        ),
      );
    }
    
    try {
      final input = InputImage.fromFile(file);
      return ChangeNotifierProvider(
        create: (_) => ScanResultViewModel(input),
        child: _ScanResultBody(file: file),
      );
    } catch (e) {
      debugPrint('Error creating InputImage: $e');
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Failed to load image: $e'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }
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
  final bool _showExtractedText = false; // only used for the AppBar icon state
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
    _initializeImageProviders();
  }

  void _initializeImageProviders() {
    _imageProvider = ResizeImage(
      FileImage(widget.file),
      width: 800,
      allowUpscaling: false,
    );
    _fullscreenImageProvider = ResizeImage(
      FileImage(widget.file),
      width: 1920,
      allowUpscaling: false,
    );

    if (_imageProvider != null) {
      _imageStream = _imageProvider!.resolve(const ImageConfiguration());
      _imageStreamListener = ImageStreamListener(
        (ImageInfo image, bool synchronousCall) {
          if (mounted) setState(() {});
        },
        onError: (dynamic exception, StackTrace? stackTrace) {
          debugPrint('Error loading image: $exception');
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
          // IconButton(
          //   icon: Icon(
          //     _showExtractedText ? Icons.summarize : Icons.text_snippet,
          //     color: AppColors.primary,
          //   ),
          //   tooltip: _showExtractedText ? 'Show Summary' : 'Show Raw Text',
          //   onPressed: () async {
          //     final vm = context.read<ScanResultViewModel>();
          //     if (vm.rawText.isEmpty) {
          //       ScaffoldMessenger.of(context).showSnackBar(
          //         const SnackBar(content: Text('No extracted text available')),
          //       );
          //       return;
          //     }
          //     // toggle icon state
          //     setState(() => _showExtractedText = true);

          //     // let the frame finish to avoid stutter
          //     WidgetsBinding.instance.addPostFrameCallback((_) async {
          //       await _showRawTextModal(context, vm.rawText);
          //       if (!mounted) return;
          //       setState(() => _showExtractedText = false);
          //     });
          //   },
          // ),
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
                      // Compact image preview
                      Container(
                        margin: const EdgeInsets.fromLTRB(35, 12, 35, 16),
                        height: 80,
                        child: GestureDetector(
                          onTap: () => _showImageFullscreen(context),
                          // remove Hero to avoid extra GPU work on MIUI while in heavy UI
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

                      // Main content (summary)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 35),
                          child: _buildSummaryView(vm),
                        ),
                      ),

                      // Bottom action
                      Container(
                        padding: const EdgeInsets.fromLTRB(35, 16, 35, 25),
                        child: SafeArea(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.record_voice_over, size: 16, color: AppColors.primary),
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
                              SizedBox(
                                height: 56,
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: vm.summary.isEmpty
                                      ? null
                                      : () {
                                          final scanDataService = ScanDataService();
                                          scanDataService.setSummary(vm.summary);
                                          scanDataService.setImage(widget.file); // Store the scanned image
                                          context.push(AppRoutes.explain);
                                        },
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
                                      Icon(vm.summary.isEmpty ? Icons.hourglass_empty : Icons.mic, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        vm.summary.isEmpty ? 'Processing...' : 'Start Explaining',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
        child: Icon(Icons.image_not_supported, color: AppColors.gray, size: 32),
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
          color: vm.ttsPlaying ? AppColors.primary.withOpacity(0.3) : Colors.transparent,
          width: 2,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 20, color: AppColors.textDark.withOpacity(0.7)),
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
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: vm.ttsPlaying ? AppColors.primary : AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(vm.ttsPlaying ? Icons.stop : Icons.volume_up,
                            color: vm.ttsPlaying ? Colors.white : AppColors.primary, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          vm.ttsPlaying ? 'Stop' : 'Listen',
                          style: AppTextStyles.labelM(context).copyWith(
                            color: vm.ttsPlaying ? Colors.white : AppColors.primary,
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
          Expanded(
            child: vm.summary.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                        const SizedBox(height: 12),
                        Text('Creating summary...', style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray)),
                      ],
                    ),
                  )
                : Scrollbar(
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: AppTextStyles.bodyL(context).copyWith(color: AppColors.textDark, height: 1.6),
                        child: Text(vm.summary),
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
                                            Icon(Icons.broken_image, size: 64, color: AppColors.gray),
                                            const SizedBox(height: 16),
                                            Text('Failed to load image', style: TextStyle(color: AppColors.gray)),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : Container(
                                  color: AppColors.surfaceVariant,
                                  child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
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
                          decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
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

  Future<void> _showRawTextModal(BuildContext context, String rawText) async {
    // Split text off the UI thread to avoid jank
    final chunks = await compute(_splitTextIntoChunks, rawText);

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                    child: Row(
                      children: [
                        Icon(Icons.text_snippet, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Extracted Text',
                            style: AppTextStyles.titleM(context).copyWith(fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy all',
                          icon: const Icon(Icons.copy),
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: rawText));
                            if (!mounted) return;
                            ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
                          },
                        ),
                        IconButton(
                          tooltip: 'Close',
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Content
                  Expanded(
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: chunks.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: SelectableText(
                              chunks[index],
                              style: AppTextStyles.bodyM(context).copyWith(
                                color: AppColors.textDark,
                                height: 1.5,
                                fontFamily: 'monospace',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// For compute()
List<String> _splitTextIntoChunks(String text) {
  const maxChunk = 1500;
  final lines = text.split('\n');
  final chunks = <String>[];
  final buffer = StringBuffer();

  for (final line in lines) {
    if (buffer.length + line.length + 1 > maxChunk) {
      chunks.add(buffer.toString());
      buffer.clear();
    }
    buffer.writeln(line);
  }
  if (buffer.isNotEmpty) {
    chunks.add(buffer.toString());
  }
  return chunks;
}