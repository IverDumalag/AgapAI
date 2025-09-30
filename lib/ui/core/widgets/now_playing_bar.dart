import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:go_router/go_router.dart';

class NowPlayingBar extends StatelessWidget {
  final String? sessionTitle;
  final String? sessionId;
  final bool isPlaying;
  final VoidCallback? onPlayPause;
  final VoidCallback? onSkipNext;
  final VoidCallback? onTap;
  final double? progress;
  final Duration? position;
  final Duration? duration;
  final ValueChanged<double>? onSeek;

  const NowPlayingBar({
    super.key,
    this.sessionTitle,
    this.sessionId,
    this.isPlaying = false,
    this.onPlayPause,
    this.onSkipNext,
    this.onTap,
    this.progress,
    this.position,
    this.duration,
    this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    // Don't show if no session info at all
    if (sessionTitle == null && sessionId == null) {
      return const SizedBox.shrink();
    }

    final displayTitle = sessionTitle ?? 'Recently Played';
    final displaySubtitle = sessionTitle != null ? 'Now Playing' : 'Tap to resume';

    return Semantics(
      label: 'Now playing: $displayTitle. ${isPlaying ? 'Playing' : 'Paused'}. Double tap to open session.',
      button: true,
      child: GestureDetector(
        onTap: onTap ?? () {
          if (sessionId != null) {
            context.push('/session/$sessionId');
          }
        },
        child: Container(
          height: sessionId != null && progress != null ? 80 : 64, // Taller when showing progress bar
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            border: Border(
              top: BorderSide(
                color: AppColors.gray.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Session thumbnail with proper accessibility
                Semantics(
                  label: 'Session thumbnail',
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Icon(
                        sessionId != null ? Icons.play_circle_outline : Icons.history,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Session info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        displayTitle,
                        style: AppTextStyles.bodyM(context).copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        displaySubtitle,
                        style: AppTextStyles.bodyS(context).copyWith(
                          color: AppColors.gray,
                          fontSize: 12,
                        ),
                      ),
                      // Progress bar (only show if we have progress data)
                      if (progress != null && position != null && duration != null)
                        Column(
                          children: [
                            const SizedBox(height: 4),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 4,
                                ),
                                overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 6,
                                ),
                              ),
                              child: Slider(
                                value: progress!.clamp(0.0, 1.0),
                                onChanged: onSeek != null && sessionId != null ? onSeek : null,
                                activeColor: AppColors.primary,
                                inactiveColor: AppColors.gray.withOpacity(0.2),
                              ),
                            ),
                            // Time labels
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(position!),
                                    style: AppTextStyles.labelS(context).copyWith(
                                      color: AppColors.gray,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(duration!),
                                    style: AppTextStyles.labelS(context).copyWith(
                                      color: AppColors.gray,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                // Play/Pause button with proper accessibility
                Semantics(
                  label: isPlaying ? 'Pause session' : 'Play session',
                  button: true,
                  child: IconButton(
                    onPressed: onPlayPause,
                    icon: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      color: onPlayPause != null ? AppColors.primary : AppColors.gray,
                      size: 24,
                    ),
                    padding: const EdgeInsets.all(8), // Minimum 48x48 touch target
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Next button with proper accessibility
                Semantics(
                  label: 'Skip to next session',
                  button: true,
                  child: IconButton(
                    onPressed: onSkipNext,
                    icon: Icon(
                      Icons.skip_next,
                      color: onSkipNext != null ? AppColors.primary : AppColors.gray,
                      size: 20,
                    ),
                    padding: const EdgeInsets.all(8), // Minimum 48x48 touch target
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(1, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}