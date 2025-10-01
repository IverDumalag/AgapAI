import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/domain/models/sessions_history_scores_model.dart';
import 'package:agapai/services/retake_session_service.dart';
import 'package:go_router/go_router.dart';

class SessionAssessmentResultScreen extends StatelessWidget {
  final SessionHistoryScoreModel sessionScore;
  final String sessionTitle;
  final String sessionContent;
  final String? sessionId; // Add optional sessionId parameter
  final bool? isOwner; // Add isOwner parameter to avoid checking in build

  const SessionAssessmentResultScreen({
    super.key,
    required this.sessionScore,
    required this.sessionTitle,
    required this.sessionContent,
    this.sessionId, // Add sessionId parameter
    this.isOwner, // Add isOwner parameter
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.analytics, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Assessment Results',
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
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Session Info Header
                  _buildSessionHeader(),
                  const SizedBox(height: 24),

                  // Overall Score Card
                  _buildOverallScoreCard(),
                  const SizedBox(height: 24),

                  // Detailed Scores
                  _buildDetailedScores(),
                  const SizedBox(height: 24),

                  // Feedback Section
                  _buildFeedbackSection(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          // Bottom action buttons
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildSessionHeader() {
    return Builder(
      builder: (context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.gray.withOpacity(0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.assignment, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Session Details',
                  style: AppTextStyles.titleS(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              sessionTitle,
              style: AppTextStyles.bodyL(context).copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Evaluated on ${_formatDate(sessionScore.evaluatedAt)}',
              style: AppTextStyles.bodyS(context).copyWith(
                color: AppColors.gray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallScoreCard() {
    return Builder(
      builder: (context) {
        final score = sessionScore.overallScore;
        final percentage = (score / 100).clamp(0.0, 1.0);

        Color scoreColor;
        String scoreLabel;

        if (score >= 80) {
          scoreColor = Colors.green;
          scoreLabel = 'Excellent';
        } else if (score >= 60) {
          scoreColor = Colors.orange;
          scoreLabel = 'Good';
        } else if (score >= 40) {
          scoreColor = Colors.amber;
          scoreLabel = 'Fair';
        } else {
          scoreColor = Colors.red;
          scoreLabel = 'Needs Improvement';
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: scoreColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scoreColor.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Text(
                'Overall Score',
                style: AppTextStyles.titleS(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: percentage,
                      strokeWidth: 8,
                      backgroundColor: scoreColor.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        '${score.toStringAsFixed(1)}',
                        style: AppTextStyles.titleL(context).copyWith(
                          color: scoreColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '/100',
                        style: AppTextStyles.bodyM(context).copyWith(
                          color: scoreColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                scoreLabel,
                style: AppTextStyles.titleS(context).copyWith(
                  color: scoreColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailedScores() {
    return Builder(
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gray.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Detailed Scores',
                  style: AppTextStyles.titleS(context).copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildScoreRow(
                'Accuracy', sessionScore.accuracy, Icons.gps_fixed, context),
            const SizedBox(height: 16),
            _buildScoreRow(
                'Fluency', sessionScore.fluency, Icons.voice_chat, context),
            const SizedBox(height: 16),
            _buildScoreRow(
                'Grammar', sessionScore.grammar, Icons.check_circle, context),
            const SizedBox(height: 16),
            _buildScoreRow(
                'Vocabulary', sessionScore.vocab, Icons.book, context),
            const SizedBox(height: 16),
            _buildScoreRow(
                'Coherence', sessionScore.coherence, Icons.timeline, context),
            const SizedBox(height: 16),
            _buildSpeakingRateRow(context),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreRow(
      String label, double score, IconData icon, BuildContext context) {
    final percentage = (score / 100).clamp(0.0, 1.0);
    Color scoreColor = score >= 70
        ? Colors.green
        : score >= 50
            ? Colors.orange
            : Colors.red;

    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.gray),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTextStyles.bodyM(context).copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.gray.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: Container(
                decoration: BoxDecoration(
                  color: scoreColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 45,
          child: Text(
            '${score.toStringAsFixed(1)}%',
            style: AppTextStyles.bodyS(context).copyWith(
              fontWeight: FontWeight.w600,
              color: scoreColor,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Widget _buildSpeakingRateRow(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.speed, size: 18, color: AppColors.gray),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(
            'Speaking Rate',
            style: AppTextStyles.bodyM(context).copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(flex: 3, child: Container()), // Empty space for alignment
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: Text(
            '${sessionScore.speakingRate.toStringAsFixed(2)} wps',
            style: AppTextStyles.bodyS(context).copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackSection() {
    // Parse the feedback text to extract different sections
    final feedbackSections = _parseFeedbackText(sessionScore.feedbackText);

    return Column(
      children: [
        // Suggestions for Improvement
        if (feedbackSections['suggestions'] != null) ...[
          _buildFeedbackCard(
            'Suggestions for Improvement',
            feedbackSections['suggestions']!,
            Icons.lightbulb_outline,
            Colors.orange,
          ),
          const SizedBox(height: 16),
        ],

        // Detailed Analysis
        if (feedbackSections['analysis'] != null) ...[
          _buildFeedbackCard(
            'Detailed Analysis',
            feedbackSections['analysis']!,
            Icons.analytics_outlined,
            Colors.blue,
          ),
        ],
      ],
    );
  }

  Widget _buildFeedbackCard(
      String title, String content, IconData icon, Color color) {
    return Builder(
      builder: (context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: AppTextStyles.titleS(context).copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: AppTextStyles.bodyM(context).copyWith(
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, String> _parseFeedbackText(String feedbackText) {
    final Map<String, String> sections = {};

    // Split by common section headers in the feedback
    final lines = feedbackText.split('\n');
    String? currentSection;
    List<String> currentContent = [];

    for (String line in lines) {
      final trimmedLine = line.trim();

      // Skip empty lines
      if (trimmedLine.isEmpty) continue;

      // Skip "Speech Assessment Results:" and "Language Assessment:" sections
      if (trimmedLine.startsWith('Speech Assessment Results:') ||
          trimmedLine.startsWith('Language Assessment:') ||
          trimmedLine.contains('Overall Score:') ||
          trimmedLine.contains('Accuracy:') ||
          trimmedLine.contains('Fluency:') ||
          trimmedLine.contains('Speaking Rate:') ||
          trimmedLine.contains('Grammar Score:') ||
          trimmedLine.contains('Vocabulary Score:') ||
          trimmedLine.contains('Coherence Score:')) {
        continue;
      }

      // Check for section headers
      if (trimmedLine.startsWith('Suggestions for Improvement:')) {
        // Save previous section if any
        if (currentSection != null && currentContent.isNotEmpty) {
          sections[currentSection] = currentContent.join('\n').trim();
        }
        currentSection = 'suggestions';
        currentContent = [];
      } else if (trimmedLine.startsWith('Detailed Analysis:')) {
        // Save previous section if any
        if (currentSection != null && currentContent.isNotEmpty) {
          sections[currentSection] = currentContent.join('\n').trim();
        }
        currentSection = 'analysis';
        currentContent = [];
      } else if (currentSection != null) {
        // Add content to current section (skip bullet points and clean up)
        String cleanLine = trimmedLine;
        if (cleanLine.startsWith('•')) {
          cleanLine = cleanLine.substring(1).trim();
        }
        if (cleanLine.isNotEmpty) {
          currentContent.add(cleanLine);
        }
      }
    }

    // Save the last section
    if (currentSection != null && currentContent.isNotEmpty) {
      sections[currentSection] = currentContent.join('\n').trim();
    }

    return sections;
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// Check if the current user owns this session
  bool _checkIsOwner() {
    // Use passed isOwner parameter if available, otherwise default to false
    return isOwner ?? false;
  }

  /// Build action buttons at the bottom of the screen
  Widget _buildActionButtons(BuildContext context) {
    final isOwner = _checkIsOwner();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.gray.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isOwner && sessionId != null) ...[
            // Retake Session Button (only show for session owners)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _retakeSession(context),
                icon: Icon(Icons.refresh, color: Colors.white),
                label: Text(
                  'Retake Session',
                  style: AppTextStyles.bodyM(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: AppColors.primary.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ] else if (!isOwner) ...[
            // Show informational text for sessions not owned by user
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          // Close Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Handle retake session action
  void _retakeSession(BuildContext context) {
    if (sessionId == null) return;

    // Store the session data for retaking
    final retakeService = RetakeSessionService();
    retakeService.setRetakeSession(
      sessionId: sessionId!,
      sessionTitle: sessionTitle,
      sessionContent: sessionContent,
    );

    // Navigate to scan screen for retake
    context.go('/scan');
  }
}
