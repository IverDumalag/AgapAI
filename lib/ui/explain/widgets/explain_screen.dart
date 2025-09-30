import 'dart:io';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/explain/view_model/explain_view_model.dart';
import 'package:agapai/ui/scan/widgets/assessment_result_screen.dart';
import 'package:agapai/services/assessment_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'dart:ui';
import 'package:agapai/services/scan_data_service.dart';

class ExplainScreen extends StatelessWidget {
  const ExplainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ExplainBody();
  }
}

class _ExplainBody extends StatefulWidget {
  const _ExplainBody();

  @override
  State<_ExplainBody> createState() => _ExplainBodyState();
}

class _ExplainBodyState extends State<_ExplainBody>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _showSummary = false;
  final ScanDataService _scanDataService = ScanDataService();
  late String summaryText;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    // Get summary from service
    summaryText = _scanDataService.currentSummary;
    print('[ExplainScreen] Retrieved summary from service: $summaryText');
    print('[ExplainScreen] Summary length: ${summaryText.length}');
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExplainViewModel>();
    final durationStr = _formatDuration(vm.elapsed);

    // Handle recording animation
    if (vm.isRecording && !vm.isPaused) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
      _pulseController.reset();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Step 3 of 4',
            style: AppTextStyles.labelS(context).copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          color: AppColors.primary,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showSummary ? Icons.close : Icons.article_outlined,
              color: AppColors.primary,
            ),
            onPressed: () {
              setState(() {
                _showSummary = !_showSummary;
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main content
          Column(
            children: [
              // Debug info at top - Remove in production

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Header
                      Text(
                        'Explain in your own words',
                        style: AppTextStyles.titleM(context).copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Speak for 30-90 seconds about key concepts.',
                        style: AppTextStyles.bodyM(context).copyWith(
                          color: AppColors.gray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),

                      // Timer with recording indicator
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: vm.isRecording && !vm.isPaused
                                ? _pulseAnimation.value
                                : 1.0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 16),
                              decoration: BoxDecoration(
                                color: vm.isRecording && !vm.isPaused
                                    ? AppColors.primary.withOpacity(0.1)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: vm.isRecording && !vm.isPaused
                                      ? AppColors.primary
                                      : AppColors.gray.withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (vm.isRecording && !vm.isPaused) ...[
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  Text(
                                    durationStr,
                                    style: AppTextStyles.h6(context).copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ],
                                      color: vm.isRecording && !vm.isPaused
                                          ? AppColors.primary
                                          : AppColors.textDark,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 28,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 32),

                      // Waveform
                      Container(
                        height: 80,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: vm.isRecording
                              ? AppColors.primary.withOpacity(0.05)
                              : AppColors.gray.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: vm.isRecording
                                ? AppColors.primary.withOpacity(0.3)
                                : AppColors.gray.withOpacity(0.2),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: AudioWaveforms(
                            recorderController: vm.recorderController,
                            size: const Size(double.infinity, 80),
                            waveStyle: const WaveStyle(
                              waveColor: AppColors.primary,
                              extendWaveform: true,
                              showMiddleLine: false,
                              waveThickness: 3,
                            ),
                            enableGesture: false,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Status
                      _buildStatusText(vm),

                      const SizedBox(height: 32),

                      // Controls
                      _buildControls(vm),
                    ],
                  ),
                ),
              ),

              // Bottom button
              Container(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: vm.filePath != null && !vm.isRecording
                        ? () async {
                            HapticFeedback.lightImpact();

                            print('[ExplainScreen] Analyze button pressed');
                            print(
                                '[ExplainScreen] Summary text to send: "$summaryText"');
                            print(
                                '[ExplainScreen] Audio file path: ${vm.filePath}');

                            if (summaryText.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'No summary text available. Please go back and scan a document.'),
                                  backgroundColor: Colors.red,
                                  duration: Duration(seconds: 3),
                                ),
                              );
                              return;
                            }

                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const CircularProgressIndicator(
                                        color: AppColors.primary),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Analyzing your explanation...',
                                      style:
                                          AppTextStyles.bodyM(context).copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );

                            try {
                              final result = await vm.analyzeRecordingWithApi(
                                  summaryText: summaryText);
                              print('[ExplainScreen] API Response: $result');

                              if (!context.mounted) return;
                              Navigator.pop(context); // Close loading dialog

                              if (result['status'] == 'success') {
                                // Navigate to assessment result screen
                                final audioFile = result['audioFile'] as File;
                                final summary = result['summary'] as String;
                                final assessmentResult = result['assessmentResult'] as AssessmentResult?;
                                
                                // Get the scanned image from ScanDataService
                                final imageFile = _scanDataService.currentImage;
                                debugPrint('[ExplainScreen] Retrieved image from ScanDataService:');
                                debugPrint('  - Image file path: ${imageFile?.path ?? "null"}');
                                debugPrint('  - Image file exists: ${imageFile != null ? await imageFile.exists() : "N/A"}');
                                if (imageFile != null) {
                                  debugPrint('  - Image file size: ${await imageFile.length()} bytes');
                                }
                                
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => AssessmentResultScreen(
                                      audioFile: audioFile,
                                      summary: summary,
                                      sessionName: 'Explanation Session',
                                      precomputedResult: assessmentResult,
                                      imageFile: imageFile,
                                    ),
                                  ),
                                );
                              } else {
                                // Show error dialog
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16)),
                                    title: Text(
                                      'Analysis Failed',
                                      style: AppTextStyles.titleS(context).copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.red,
                                      ),
                                    ),
                                    content: Text(
                                      'Error: ${result['message'] ?? "Unknown error occurred during analysis"}',
                                      style: AppTextStyles.bodyM(context),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: Text(
                                          'OK',
                                          style: TextStyle(color: AppColors.primary),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            } catch (e) {
                              print('[ExplainScreen] Error: $e');
                              if (!context.mounted) return;
                              Navigator.pop(context); // Close loading dialog

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('Error analyzing recording: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        : null,
                    icon: const Icon(Icons.insights, size: 20),
                    label: const Text(
                      'Analyze & Get Feedback',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: vm.filePath != null && !vm.isRecording
                          ? AppColors.primary
                          : AppColors.gray.withOpacity(0.3),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Summary overlay
          if (_showSummary)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.article,
                                color: AppColors.primary, size: 24),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Summary Reference',
                                style: AppTextStyles.titleS(context).copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  _showSummary = false;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (summaryText.isNotEmpty) ...[
                                  Text(
                                    'Summary to explain:',
                                    style:
                                        AppTextStyles.bodyM(context).copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.gray.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      summaryText,
                                      style:
                                          AppTextStyles.bodyS(context).copyWith(
                                        color: AppColors.textDark,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ] else ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.warning_amber_rounded,
                                            color: Colors.orange.shade700,
                                            size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'No summary available. Please scan a document first.',
                                            style: AppTextStyles.bodyS(context)
                                                .copyWith(
                                              color: Colors.orange.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.tips_and_updates,
                                          color: AppColors.primary, size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Tip: Use your own words to explain these concepts',
                                          style: AppTextStyles.labelM(context)
                                              .copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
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
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusText(ExplainViewModel vm) {
    String statusText;
    Color statusColor;

    if (!vm.isRecording && vm.filePath == null) {
      statusText = 'Ready to record';
      statusColor = AppColors.textDark;
    } else if (vm.isRecording && !vm.isPaused) {
      statusText = 'Recording...';
      statusColor = AppColors.primary;
    } else if (vm.isPaused) {
      statusText = 'Paused';
      statusColor = Colors.orange.shade700;
    } else {
      statusText = 'Recording complete';
      statusColor = Colors.green.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusText,
        style: AppTextStyles.bodyM(context).copyWith(
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildControls(ExplainViewModel vm) {
    if (!vm.isRecording && vm.filePath == null) {
      // Start recording
      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: () {
            HapticFeedback.selectionClick();
            vm.start();
          },
          icon: const Icon(Icons.mic, size: 24),
          label: const Text(
            'Start Recording',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      );
    }

    if (vm.isRecording) {
      // Recording controls
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                vm.isPaused ? vm.resume() : vm.pause();
              },
              icon: Icon(vm.isPaused ? Icons.play_arrow : Icons.pause),
              label: Text(vm.isPaused ? 'Resume' : 'Pause'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary.withOpacity(0.1),
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                vm.stop();
              },
              icon: const Icon(Icons.stop),
              label: const Text('Stop'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red.shade700,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (vm.filePath != null && !vm.isRecording) {
      // Playback and re-record
      return Column(
        children: [
          // Playback controls
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    vm.isPlaying ? vm.pausePlayback() : vm.playPlayback();
                  },
                  icon: Icon(vm.isPlaying ? Icons.pause : Icons.play_arrow),
                  label: Text(vm.isPlaying ? 'Pause' : 'Play'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    vm.reset();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Re-record'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gray.withOpacity(0.1),
                    foregroundColor: AppColors.textDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
