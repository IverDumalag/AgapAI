import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/view_model/selected_session_view_model.dart';
import 'package:agapai/ui/session/widgets/donut_rating.dart';

class SelectedSessionScreen extends StatelessWidget {
  final String sessionId;
  const SelectedSessionScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SelectedSessionViewModel(sessionId),
      child: const _SelectedSessionBody(),
    );
  }
}

class _SelectedSessionBody extends StatelessWidget {
  const _SelectedSessionBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SelectedSessionViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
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
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.error != null
              ? Center(child: Text(vm.error!, style: AppTextStyles.bodyM(context).copyWith(color: Colors.red)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(35, 10, 35, 35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.book, size: 32, color: AppColors.primary),
                          ),
                          const SizedBox(width: 16),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(vm.title, style: AppTextStyles.titleL(context).copyWith(fontWeight: FontWeight.w700, color: AppColors.textDark)),
                                        Text(vm.category, style: AppTextStyles.labelM(context).copyWith(color: AppColors.primary)),
                                        const SizedBox(height: 4),
                                      ],
                                    ),
                                    IconButton(
                                      tooltip: vm.isPublic ? 'Make Private' : 'Make Public',
                                      onPressed: vm.togglePublic,
                                      icon: Icon(vm.isPublic ? Icons.lock_open : Icons.lock_outline, color: AppColors.primary),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Content + TTS
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Summarized Text', style: AppTextStyles.titleS(context).copyWith(color: AppColors.textDark, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 12),
                            Text(vm.content, style: AppTextStyles.bodyM(context).copyWith(color: AppColors.textDark)),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.icon(
                                onPressed: vm.toggleTts,
                                icon: Icon(vm.ttsPlaying ? Icons.stop : Icons.volume_up),
                                label: Text(vm.ttsPlaying ? 'Stop TTS' : 'Play TTS'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 5,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: Slider(
                                value: vm.audioProgress,
                                onChanged: (v) => vm.seekAudio(v),
                                activeColor: AppColors.primary,
                                inactiveColor: AppColors.gray.withOpacity(0.3),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(vm.audioPositionText, style: AppTextStyles.labelS(context).copyWith(color: AppColors.gray)),
                              Text(vm.audioDurationText, style: AppTextStyles.labelS(context).copyWith(color: AppColors.gray)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.replay_10),
                                color: AppColors.primary,
                                onPressed: () {
                                  final newPos = vm.audioPosition - const Duration(seconds: 10);
                                  final totalMs = vm.audioDuration.inMilliseconds;
                                  if (totalMs > 0) {
                                    final clamped = newPos < Duration.zero ? Duration.zero : newPos;
                                    final progress = clamped.inMilliseconds / totalMs;
                                    vm.seekAudio(progress);
                                  }
                                },
                              ),
                              const SizedBox(width: 50),
                              IconButton.filled(
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: vm.toggleAudio,
                                icon: Icon(vm.audioPlaying ? Icons.pause : Icons.play_arrow, size: 28),
                              ),
                              const SizedBox(width: 50),
                              IconButton(
                                icon: const Icon(Icons.forward_10),
                                color: AppColors.primary,
                                onPressed: () {
                                  final newPos = vm.audioPosition + const Duration(seconds: 10);
                                  final totalMs = vm.audioDuration.inMilliseconds;
                                  if (totalMs > 0) {
                                    final clamped = newPos > vm.audioDuration ? vm.audioDuration : newPos;
                                    final progress = clamped.inMilliseconds / totalMs;
                                    vm.seekAudio(progress);
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 120), // spacer for sticky button
                    ],
                  ),
                ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: SizedBox(
          height: 60,
          child: ElevatedButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                builder: (_) {
                  final rating = vm.rating;
                  final feedback = _generateFeedback(rating);
                  return Padding(
                    padding: EdgeInsets.only(
                      left: 28,
                      right: 28,
                      top: 24,
                      bottom: MediaQuery.of(context).viewInsets.bottom + 32,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(color: AppColors.gray.withOpacity(0.3), borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(height: 24),
                        Text('Session Result', style: AppTextStyles.titleM(context).copyWith(fontWeight: FontWeight.w700, color: AppColors.textDark)),
                        const SizedBox(height: 24),
                        DonutRating(value: rating),
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(feedback, style: AppTextStyles.bodyM(context).copyWith(color: AppColors.textDark)),
                        ),
                        const SizedBox(height: 28),
                      ],
                    ),
                  );
                },
              );
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(55)),
            child: const Text('View Result'),
          ),
        ),
      ),
    );
  }
}

String _generateFeedback(double rating) {
  if (rating >= 0.85) return 'Excellent progress! Keep reinforcing advanced concepts.';
  if (rating >= 0.7) return 'Strong performance. A quick review of tricky areas could push you higher.';
  if (rating >= 0.5) return 'Decent effort. Revisit key sections to build confidence.';
  if (rating >= 0.3) return 'Early stage. Focus on fundamentals and short, frequent reviews.';
  return 'Getting started. Set a small daily goal to build momentum.';
}
