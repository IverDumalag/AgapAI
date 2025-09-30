import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/widgets/donut_rating.dart';
import 'package:agapai/ui/session/view_model/session_feedback_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/services/retake_session_service.dart';

class SessionFeedbackBottomSheet extends StatelessWidget {
  final double rating;
  final bool isRatingPercentage;
  final String? feedbackText;
  final String? sessionId;
  final String? sessionTitle;
  final String? sessionContent;
  final bool isOwner;

  const SessionFeedbackBottomSheet({
    super.key,
    required this.rating,
    this.isRatingPercentage = false,
    this.feedbackText,
    this.sessionId,
    this.sessionTitle,
    this.sessionContent,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SessionFeedbackViewModel(rating,
          isRatingPercentage: isRatingPercentage, feedbackText: feedbackText),
      child: Consumer<SessionFeedbackViewModel>(
        builder: (context, vm, _) => Padding(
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
                decoration: BoxDecoration(
                  color: AppColors.gray.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Session Result',
                style: AppTextStyles.titleM(context).copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Here's how you did in this session.",
                style: AppTextStyles.bodyS(context).copyWith(
                  color: AppColors.gray,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              DonutRating(
                value: rating,
                isValuePercentage: isRatingPercentage,
              ),
              const SizedBox(height: 16),
              Text(
                "Your Score",
                style: AppTextStyles.labelL(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Feedback",
                      style: AppTextStyles.labelM(context).copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      vm.feedback,
                      style: AppTextStyles.bodyM(context)
                          .copyWith(color: AppColors.textDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lightbulb_outline,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      "Tip: Review your mistakes and try again to improve your score!",
                      style: AppTextStyles.bodyS(context)
                          .copyWith(color: AppColors.gray),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              // Only show retake button if user owns the session
              if (isOwner) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.replay),
                    label: const Text("Retake Session"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _retakeSession(context);
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ] else ...[
                // Show informational text for sessions not owned by user
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.gray.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gray.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.gray,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "You can only retake sessions you created",
                          style: AppTextStyles.bodyS(context).copyWith(
                            color: AppColors.gray,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Close"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _retakeSession(BuildContext context) {
    // Store the session data for retaking
    if (sessionId != null && sessionTitle != null && sessionContent != null) {
      final retakeService = RetakeSessionService();
      retakeService.setRetakeSession(
        sessionId: sessionId!,
        sessionTitle: sessionTitle!,
        sessionContent: sessionContent!,
      );

      // Navigate to scan screen for retake
      context.go('/scan');
    } else {
      // If session data is incomplete, still navigate to scan screen
      context.go('/scan');
    }
  }
}
