import 'dart:io';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/explain/view_model/explain_view_model.dart';
import 'package:agapai/ui/explain/widgets/feedback_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'dart:ui';

class ExplainScreen extends StatelessWidget {
  const ExplainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExplainViewModel(),
      child: const _ExplainBody(),
    );
  }
}

class _ExplainBody extends StatefulWidget {
  const _ExplainBody();

  @override
  State<_ExplainBody> createState() => _ExplainBodyState();
}

class _ExplainBodyState extends State<_ExplainBody> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _showSummary = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)
    );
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
                            scale: vm.isRecording && !vm.isPaused ? _pulseAnimation.value : 1.0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                                      fontFeatures: const [FontFeature.tabularFigures()],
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
                            _showAnalysisDialog(context, vm);
                          }
                        : null,
                    icon: const Icon(Icons.insights, size: 20),
                    label: const Text(
                      'Analyze & Get Feedback',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
                            Icon(Icons.article, color: AppColors.primary, size: 24),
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
                                _buildSummaryPoint('Key Concept 1', 'Brief explanation of the first main concept you should cover'),
                                _buildSummaryPoint('Key Concept 2', 'Brief explanation of the second main concept you should cover'),
                                _buildSummaryPoint('Key Concept 3', 'Brief explanation of the third main concept you should cover'),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.tips_and_updates, 
                                           color: AppColors.primary, size: 16),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Tip: Use your own words to explain these concepts',
                                          style: AppTextStyles.labelM(context).copyWith(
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

  Widget _buildSummaryPoint(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.bodyM(context).copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
              height: 1.4,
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

  void _showAnalysisDialog(BuildContext context, ExplainViewModel vm) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              'Analyzing your explanation...',
              style: AppTextStyles.bodyM(context).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );

    vm.analyzeRecording().then((feedback) {
      Navigator.pop(context);
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => FeedbackScreen(feedback: feedback),
          ),
        );
      }
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}