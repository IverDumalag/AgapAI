import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/explain/view_model/explain_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:audio_waveforms/audio_waveforms.dart';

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

class _ExplainBody extends StatelessWidget {
  const _ExplainBody();
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExplainViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Explain', style: AppTextStyles.titleM(context).copyWith(color: AppColors.textDark)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(vm: vm),
            const SizedBox(height: 24),
            _RecorderSection(vm: vm),
            const SizedBox(height: 24),
            _PlaybackSection(vm: vm),
            const Spacer(),
            FilledButton(
              onPressed: vm.filePath == null ? null : () {
                // Placeholder submit action
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Submission queued (placeholder)')));
              },
              child: const Text('Submit Explanation'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final ExplainViewModel vm;
  const _Header({required this.vm});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'Explain the material in your own words. Focus on: key ideas, relationships, and examples. Keep it concise (1-2 minutes).',
        style: AppTextStyles.bodyM(context).copyWith(color: AppColors.textDark),
      ),
    );
  }
}

class _RecorderSection extends StatelessWidget {
  final ExplainViewModel vm;
  const _RecorderSection({required this.vm});
  @override
  Widget build(BuildContext context) {
    final durationStr = DateFormat('mm:ss').format(DateTime(0).add(vm.elapsed));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(durationStr, style: AppTextStyles.titleL(context).copyWith(fontFeatures: const [FontFeature.tabularFigures()], color: AppColors.textDark)),
          const SizedBox(height: 12),
          // Placeholder waveform during recording (future: live waveform)
          Container(
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(vm.isRecording ? (vm.isPaused ? 'Paused' : 'Recording...') : 'Ready', style: AppTextStyles.bodyM(context).copyWith(color: AppColors.primary)),
          ),
          const SizedBox(height: 20),
          _RecorderControls(vm: vm),
        ],
      ),
    );
  }
}

class _RecorderControls extends StatelessWidget {
  final ExplainViewModel vm;
  const _RecorderControls({required this.vm});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!vm.isRecording) ...[
          FilledButton.icon(
            onPressed: vm.start,
            icon: const Icon(Icons.mic),
            label: const Text('Start'),
          ),
        ] else ...[
          IconButton.filledTonal(
            onPressed: vm.isPaused ? vm.resume : vm.pause,
            icon: Icon(vm.isPaused ? Icons.play_arrow : Icons.pause),
            tooltip: vm.isPaused ? 'Resume' : 'Pause',
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: vm.stop,
            icon: const Icon(Icons.stop),
            label: const Text('Stop'),
          ),
        ],
      ],
    );
  }
}

class _PlaybackSection extends StatelessWidget {
  final ExplainViewModel vm;
  const _PlaybackSection({required this.vm});
  @override
  Widget build(BuildContext context) {
    if (vm.filePath == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text('Record to enable playback', style: AppTextStyles.bodyM(context).copyWith(color: AppColors.textDark)),
      );
    }
  final isPlaying = vm.playerController.playerState == PlayerState.playing;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Preview', style: AppTextStyles.titleS(context).copyWith(color: AppColors.textDark, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          // Simple play/pause button (waveform rendering can be added later when we generate waveform data)
          Row(
            children: [
              IconButton.filled(
                onPressed: vm.playBack,
                icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(vm.filePath!.split('/').last, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyS(context).copyWith(color: AppColors.textDark)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
