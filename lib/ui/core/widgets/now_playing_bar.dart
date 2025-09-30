import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:go_router/go_router.dart';

class NowPlayingBar extends StatelessWidget {
  final String? sessionTitle;
  final String? sessionId;
  final bool isPlaying;
  final VoidCallback? onPlayPause;
  final VoidCallback? onTap;

  const NowPlayingBar({
    super.key,
    this.sessionTitle,
    this.sessionId,
    this.isPlaying = false,
    this.onPlayPause,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Don't show if no session is playing
    if (sessionTitle == null || sessionId == null) {
      return const SizedBox.shrink();
    }

    return Semantics(
      label: 'Now playing: $sessionTitle. ${isPlaying ? 'Playing' : 'Paused'}. Double tap to open session.',
      button: true,
      child: GestureDetector(
        onTap: onTap ?? () {
          if (sessionId != null) {
            context.push('/session/$sessionId');
          }
        },
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            border: Border(
              top: BorderSide(
                color: AppColors.gray.withOpacity(0.2),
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
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.play_circle_outline,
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
                        sessionTitle!,
                        style: AppTextStyles.bodyM(context).copyWith(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Now Playing',
                        style: AppTextStyles.bodyS(context).copyWith(
                          color: AppColors.gray,
                          fontSize: 12,
                        ),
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
                      color: AppColors.primary,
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
                    onPressed: () {
                      // TODO: Implement next functionality
                    },
                    icon: Icon(
                      Icons.skip_next,
                      color: AppColors.gray,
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
}