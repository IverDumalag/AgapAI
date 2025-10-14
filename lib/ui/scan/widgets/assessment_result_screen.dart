import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:agapai/services/assessment_service.dart';
import 'package:agapai/services/database_service.dart';
import 'package:agapai/services/retake_session_service.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class AssessmentResultScreen extends StatefulWidget {
  final File audioFile;
  final String summary;
  final String sessionName;
  final AssessmentResult? precomputedResult;
  final File? imageFile;

  const AssessmentResultScreen({
    super.key,
    required this.audioFile,
    required this.summary,
    required this.sessionName,
    this.precomputedResult,
    this.imageFile,
  });

  @override
  State<AssessmentResultScreen> createState() => _AssessmentResultScreenState();
}

class _AssessmentResultScreenState extends State<AssessmentResultScreen> {
  bool _isAnalyzing = false;
  bool _isSaving = false;
  AssessmentResult? _assessmentResult;
  String? _error;
  bool _resultsSaved = false;
  bool _makePublic = false; // Privacy toggle state

  @override
  void initState() {
    super.initState();
    if (widget.precomputedResult != null) {
      // Use precomputed result
      _assessmentResult = widget.precomputedResult;
      _isAnalyzing = false;
    } else {
      // Perform assessment
      _startAssessment();
    }
  }

  Future<void> _startAssessment() async {
    setState(() {
      _isAnalyzing = true;
      _error = null;
    });

    try {
      debugPrint('=== ASSESSMENT RESULT SCREEN: STARTING ASSESSMENT ===');
      debugPrint('[AssessmentResultScreen] Assessment parameters:');
      debugPrint('  - Audio file path: ${widget.audioFile.path}');
      debugPrint('  - Audio file exists: ${await widget.audioFile.exists()}');
      debugPrint(
          '  - Audio file size: ${await widget.audioFile.length()} bytes');
      debugPrint('  - Summary text length: ${widget.summary.length}');
      debugPrint('  - Summary text: "${widget.summary}"');

      debugPrint(
          '[AssessmentResultScreen] Creating AssessmentService instance...');
      final assessmentService = AssessmentService();

      debugPrint('[AssessmentResultScreen] Calling assessAudio method...');
      final result = await assessmentService.assessAudio(
        audioFile: widget.audioFile,
        summary: widget.summary,
      );

      debugPrint(
          '[AssessmentResultScreen] Assessment call completed, checking result...');

      if (result != null) {
        debugPrint(
            '[AssessmentResultScreen] ✅ Assessment successful! Updating UI...');
        setState(() {
          _assessmentResult = result;
          _isAnalyzing = false;
        });
        debugPrint(
            '[AssessmentResultScreen] UI updated with assessment result');
        debugPrint(
            '=== ASSESSMENT RESULT SCREEN: ASSESSMENT COMPLETED (SUCCESS) ===');
      } else {
        debugPrint(
            '[AssessmentResultScreen] ❌ Assessment returned null result');
        setState(() {
          _error =
              'Failed to analyze your speech. Please check your internet connection and try again.';
          _isAnalyzing = false;
        });
        debugPrint(
            '=== ASSESSMENT RESULT SCREEN: ASSESSMENT COMPLETED (FAILED) ===');
      }
    } catch (e, stackTrace) {
      debugPrint(
          '=== ASSESSMENT RESULT SCREEN: ASSESSMENT COMPLETED (ERROR) ===');
      debugPrint('[AssessmentResultScreen] ❌ Assessment exception:');
      debugPrint('[AssessmentResultScreen] Error type: ${e.runtimeType}');
      debugPrint('[AssessmentResultScreen] Error message: $e');
      debugPrint('[AssessmentResultScreen] Stack trace: $stackTrace');
      setState(() {
        _error = 'An error occurred during analysis. Please try again.';
        _isAnalyzing = false;
      });
      debugPrint('=== ASSESSMENT RESULT SCREEN: ERROR HANDLING COMPLETED ===');
    }
  }

  Future<void> _showSaveDialog() async {
    if (_assessmentResult == null) return;

    bool tempMakePublic = _makePublic; // Local copy for dialog
    final titleController = TextEditingController(text: widget.sessionName);
    String selectedTopic = '';
    List<Map<String, dynamic>> categories = [];

    // Fetch categories from database
    final databaseService = DatabaseService();
    try {
      categories = await databaseService.getCategories();
      if (categories.isNotEmpty) {
        selectedTopic = categories.first['category_name'];
      }
    } catch (e) {
      debugPrint('[AssessmentResultScreen] Error loading categories: $e');
      // Fallback categories
      categories = [
        {'category_id': 1, 'category_name': 'General'},
        {'category_id': 2, 'category_name': 'Learning'},
        {'category_id': 3, 'category_name': 'Practice'},
        {'category_id': 4, 'category_name': 'Assessment'},
        {'category_id': 5, 'category_name': 'Study'},
      ];
      selectedTopic = 'General';
    }

    final result = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: Material(
              borderRadius: BorderRadius.circular(28),
              color: Colors.white,
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar removed — instead we add a close button top right
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.save_alt,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Save Session',
                                style: AppTextStyles.titleM(context).copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                'Keep track of your learning progress',
                                style: AppTextStyles.labelS(context).copyWith(
                                  color: AppColors.gray,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.black54),
                          splashRadius: 20,
                          onPressed: () => Navigator.of(context).pop('cancel'),
                        )
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Title Field
                    TextField(
                      controller: titleController,
                      style: AppTextStyles.bodyM(context),
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(50),
                      ],
                      onChanged: (value) {
                        setDialogState(
                            () {}); // Trigger rebuild to update counter
                      },
                      decoration: InputDecoration(
                        labelText: 'Session Title',
                        hintText: 'Give this session a memorable name…',
                        hintStyle: AppTextStyles.bodyM(context).copyWith(
                          color: AppColors.gray.withOpacity(0.6),
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: AppColors.gray.withOpacity(0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: AppColors.gray.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: AppColors.primary, width: 1.5),
                        ),
                        prefixIcon: Icon(
                          Icons.edit_note,
                          color: AppColors.primary,
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceVariant.withOpacity(0.3),
                        counterText: '${titleController.text.length}/50',
                        helperText: titleController.text.length > 50
                            ? 'Exceeds 50 character limit'
                            : null,
                        helperStyle: titleController.text.length > 50
                            ? const TextStyle(color: Colors.red)
                            : null,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                    ),

                    const SizedBox(height: 16),

                    // Category Dropdown
                    DropdownButtonFormField<String>(
                      initialValue:
                          selectedTopic.isEmpty ? null : selectedTopic,
                      items: categories
                          .map((category) => DropdownMenuItem(
                                value: category['category_name'] as String,
                                child: Text(
                                  category['category_name'] as String,
                                  style: AppTextStyles.bodyM(context),
                                ),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedTopic = value ?? '';
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Category',
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: AppColors.gray.withOpacity(0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: AppColors.gray.withOpacity(0.3)),
                        ),
                        prefixIcon: Icon(
                          Icons.category_outlined,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceVariant.withOpacity(0.3),
                      ),
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.gray,
                      ),
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),

                    const SizedBox(height: 16),

                    // Privacy toggle
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: tempMakePublic
                            ? AppColors.primary.withOpacity(0.05)
                            : AppColors.surfaceVariant.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: tempMakePublic
                              ? AppColors.primary.withOpacity(0.2)
                              : AppColors.gray.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: tempMakePublic
                                  ? AppColors.primary.withOpacity(0.1)
                                  : AppColors.gray.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              tempMakePublic
                                  ? Icons.public
                                  : Icons.lock_outline,
                              color: tempMakePublic
                                  ? AppColors.primary
                                  : AppColors.gray,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tempMakePublic
                                      ? 'Public Session'
                                      : 'Private Session',
                                  style: AppTextStyles.bodyM(context).copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  tempMakePublic
                                      ? 'Others can view and learn from this'
                                      : 'Only you can access this session',
                                  style: AppTextStyles.labelS(context).copyWith(
                                    color: AppColors.gray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: tempMakePublic,
                            onChanged: (value) {
                              setDialogState(() {
                                tempMakePublic = value;
                              });
                            },
                            activeColor: AppColors.primary,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                Navigator.of(context).pop('cancel'),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.of(context).pop('save'),
                            icon: const Icon(Icons.save),
                            label: const Text('Save Session'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              elevation: 2,
                              shadowColor: AppColors.primary.withOpacity(0.3),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (result == 'save') {
      // Update the actual state with dialog choice
      setState(() {
        _makePublic = tempMakePublic;
      });
      // Proceed with saving
      await _saveResultsWithCategory(selectedTopic, titleController.text);
    }
  }

  Future<void> _showSuccessDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Success!',
              style: AppTextStyles.titleM(context).copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.green,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your session results have been saved successfully!',
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    _makePublic ? Icons.public : Icons.lock,
                    color: Colors.green,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _makePublic
                        ? 'Saved as Public Session'
                        : 'Saved as Private Session',
                    style: AppTextStyles.bodyS(context).copyWith(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Stay Here',
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.gray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context)
                  .popUntil((route) => route.isFirst); // Return to home
            },
            icon: const Icon(Icons.home, size: 20),
            label: Text(
              'Return Home',
              style: AppTextStyles.bodyM(context).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveResultsWithCategory(
      String categoryName, String sessionTitle) async {
    if (_assessmentResult == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      debugPrint('[AssessmentResultScreen] Saving results to database...');
      final databaseService = DatabaseService();
      final retakeService = RetakeSessionService();

      Map<String, dynamic>? result;

      // Check if this is a retake session
      if (retakeService.hasRetakeSession) {
        debugPrint('[AssessmentResultScreen] Detected RETAKE session');
        debugPrint(
            '[AssessmentResultScreen] Session ID to update: ${retakeService.sessionId}');

        // Parse session ID
        final sessionIdInt = int.tryParse(retakeService.sessionId ?? '');
        if (sessionIdInt == null) {
          throw Exception('Invalid session ID for retake');
        }

        // Update existing session instead of creating new one
        result = await databaseService.updateRetakeSession(
          sessionId: sessionIdInt,
          audioFile: widget.audioFile,
          imageFile: widget.imageFile,
          assessmentResult: _assessmentResult!,
        );

        // Clear retake session data after successful update
        if (result != null) {
          retakeService.clearRetakeSession();
          debugPrint('[AssessmentResultScreen] Retake session data cleared');
        }
      } else {
        debugPrint('[AssessmentResultScreen] Creating NEW session');

        // Get category ID from category name
        int? categoryId =
            await databaseService.getCategoryIdByName(categoryName);

        // Create new session (original behavior)
        result = await databaseService.saveSessionResults(
          sessionName:
              sessionTitle.isNotEmpty ? sessionTitle : widget.sessionName,
          summaryText: widget.summary,
          audioFile: widget.audioFile,
          imageFile: widget.imageFile,
          assessmentResult: _assessmentResult!,
          categoryId: categoryId ?? 1,
          isPublic: _makePublic,
        );
      }

      if (result != null) {
        setState(() {
          _resultsSaved = true;
          _isSaving = false;
        });

        // Show success dialog with return home option
        if (mounted) {
          _showSuccessDialog();
        }

        debugPrint('[AssessmentResultScreen] Results saved successfully');
      } else {
        setState(() => _isSaving = false);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to save results. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('[AssessmentResultScreen] Save error: $e');
      setState(() => _isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving results: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  Icon(Icons.analytics, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Step 4 of 4',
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
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isAnalyzing) {
      return _buildAnalyzingState();
    } else if (_error != null) {
      return _buildErrorState();
    } else if (_assessmentResult != null) {
      return _buildResultsState();
    } else {
      return _buildAnalyzingState(); // Fallback
    }
  }

  Widget _buildAnalyzingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(
                Icons.analytics,
                size: 60,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            Text(
              'Analyzing Your Speech...',
              style: AppTextStyles.titleM(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Please wait while we assess your pronunciation, fluency, grammar, and vocabulary.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.gray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(
                Icons.error_outline,
                size: 60,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Analysis Failed',
              style: AppTextStyles.titleM(context).copyWith(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _error ?? 'An unknown error occurred.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.gray,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _startAssessment,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsState() {
    final result = _assessmentResult!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overall Score Card
          _buildOverallScoreCard(result),
          const SizedBox(height: 24),

          // Detailed Scores
          _buildDetailedScores(result),
          const SizedBox(height: 24),

          // Feedback Section
          _buildFeedbackSection(result),
          const SizedBox(height: 24),

          // Action Buttons
          _buildActionButtons(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildOverallScoreCard(AssessmentResult result) {
    final score = result.overallLearningScore;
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
                    score.toStringAsFixed(1),
                    style: AppTextStyles.h4(context).copyWith(
                      color: scoreColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    scoreLabel,
                    style: AppTextStyles.labelM(context).copyWith(
                      color: scoreColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedScores(AssessmentResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detailed Assessment',
          style: AppTextStyles.titleS(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        _buildScoreRow('Pronunciation', result.accuracy),
        _buildScoreRow('Fluency', result.fluency),
        _buildScoreRow('Grammar', result.nlpAssessment.grammarScore),
        _buildScoreRow('Vocabulary', result.nlpAssessment.vocabScore),
        _buildScoreRow('Coherence', result.nlpAssessment.coherenceScore),
        const SizedBox(height: 16),
        _buildStatRow('Speaking Rate',
            '${result.userSpeakingRateWps.toStringAsFixed(1)} words/sec'),
        _buildStatRow('Prosody Score', result.prosody.toStringAsFixed(1)),
      ],
    );
  }

  Widget _buildScoreRow(String label, double score) {
    final percentage = (score / 100).clamp(0.0, 1.0);
    Color color = score >= 70
        ? Colors.green
        : score >= 50
            ? Colors.orange
            : Colors.red;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${score.toStringAsFixed(1)}%',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection(AssessmentResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personalized Feedback',
          style: AppTextStyles.titleS(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        if (result.nlpAssessment.explanation.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Analysis',
                      style: AppTextStyles.labelM(context).copyWith(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  result.nlpAssessment.explanation,
                  style: AppTextStyles.bodyS(context).copyWith(
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (result.nlpAssessment.suggestions.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.tips_and_updates_outlined,
                        color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Improvement Tips',
                      style: AppTextStyles.labelM(context).copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...result.nlpAssessment.suggestions.map((suggestion) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: Colors.green)),
                          Expanded(
                            child: Text(
                              suggestion,
                              style: AppTextStyles.bodyS(context).copyWith(
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              onPressed:
                  _resultsSaved ? null : (_isSaving ? null : _showSaveDialog),
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(_resultsSaved ? Icons.check : Icons.save),
              label: Text(
                _isSaving
                    ? 'Saving Results...'
                    : _resultsSaved
                        ? 'Results Saved!'
                        : 'Save Results',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _resultsSaved ? Colors.green : AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.gray.withOpacity(0.3),
                elevation: _resultsSaved ? 0 : 2,
                shadowColor: AppColors.primary.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.home),
              label: const Text('Home'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
