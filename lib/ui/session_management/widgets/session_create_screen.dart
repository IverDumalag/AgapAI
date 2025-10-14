import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/session_management/view_model/session_create_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';

class SessionCreateScreen extends StatefulWidget {
  const SessionCreateScreen({super.key});

  @override
  State<SessionCreateScreen> createState() => _SessionCreateScreenState();
}

class _SessionCreateScreenState extends State<SessionCreateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionCreateViewModel>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionCreateViewModel>(
      builder: (context, vm, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'Create Session',
              style: AppTextStyles.titleL(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w700,
              ),
            ),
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
          body: Column(
            children: [
              // Step indicator
              _buildStepIndicator(vm),

              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: _buildStepContent(vm),
                ),
              ),

              // Navigation buttons
              _buildNavigationButtons(vm),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepIndicator(SessionCreateViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _buildStepItem(0, 'Session Info', vm.currentStep),
          Expanded(
              child:
                  Container(height: 2, color: AppColors.gray.withOpacity(0.3))),
          _buildStepItem(1, 'History', vm.currentStep),
          Expanded(
              child:
                  Container(height: 2, color: AppColors.gray.withOpacity(0.3))),
          _buildStepItem(2, 'Scores', vm.currentStep),
        ],
      ),
    );
  }

  Widget _buildStepItem(int stepIndex, String title, int currentStep) {
    final isActive = stepIndex == currentStep;
    final isCompleted = stepIndex < currentStep;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.primary
            : isCompleted
                ? AppColors.primary.withOpacity(0.2)
                : AppColors.gray.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: AppTextStyles.labelM(context).copyWith(
          color: isActive
              ? Colors.white
              : isCompleted
                  ? AppColors.primary
                  : AppColors.gray,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildStepContent(SessionCreateViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    switch (vm.currentStep) {
      case 0:
        return _buildSessionInfoStep(vm);
      case 1:
        return _buildHistoryStep(vm);
      case 2:
        return _buildScoresStep(vm);
      default:
        return const SizedBox();
    }
  }

  Widget _buildSessionInfoStep(SessionCreateViewModel vm) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Session Information',
            style: AppTextStyles.titleL(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Provide basic information about your session.',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
          const SizedBox(height: 24),

          // Session Name
          TextFormField(
            initialValue: vm.sessionName,
            decoration: InputDecoration(
              labelText: 'Session Name *',
              hintText: 'Enter session name',
              border: const OutlineInputBorder(),
              counterText: '${vm.sessionName.length}/50',
              helperText: vm.sessionName.length > 50
                  ? 'Exceeds 50 character limit'
                  : null,
              helperStyle: vm.sessionName.length > 50
                  ? const TextStyle(color: Colors.red)
                  : null,
            ),
            inputFormatters: [
              LengthLimitingTextInputFormatter(50),
            ],
            onChanged: vm.setSessionName,
          ),
          const SizedBox(height: 16),

          // Category
          DropdownButtonFormField<int>(
            value: vm.categoryId,
            decoration: const InputDecoration(
              labelText: 'Category *',
              border: OutlineInputBorder(),
            ),
            items: vm.categories.map((category) {
              return DropdownMenuItem(
                value: category.categoryId,
                child: Text(category.categoryName),
              );
            }).toList(),
            onChanged: vm.setCategoryId,
          ),
          const SizedBox(height: 16),

          // Summary Text
          TextFormField(
            initialValue: vm.summaryText,
            decoration: const InputDecoration(
              labelText: 'Summary Text *',
              hintText: 'Enter session summary',
              border: OutlineInputBorder(),
            ),
            maxLines: 4,
            onChanged: vm.setSummaryText,
          ),
          const SizedBox(height: 16),

          // Image URL (optional)
          TextFormField(
            initialValue: vm.sessionImageUrl ?? '',
            decoration: const InputDecoration(
              labelText: 'Image URL (Optional)',
              hintText: 'Enter image URL',
              border: OutlineInputBorder(),
            ),
            onChanged: vm.setSessionImageUrl,
          ),
          const SizedBox(height: 16),

          // Public toggle
          Row(
            children: [
              Text(
                'Make Public',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.textDark,
                ),
              ),
              const Spacer(),
              Switch(
                value: vm.isPublic,
                onChanged: vm.setIsPublic,
                thumbColor: WidgetStateProperty.all(AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryStep(SessionCreateViewModel vm) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Session History',
            style: AppTextStyles.titleL(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add audio recording information for this session.',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
          const SizedBox(height: 24),

          // Audio URL
          TextFormField(
            initialValue: vm.audioUrl,
            decoration: const InputDecoration(
              labelText: 'Audio URL *',
              hintText: 'Enter audio file URL',
              border: OutlineInputBorder(),
            ),
            onChanged: vm.setAudioUrl,
          ),
          const SizedBox(height: 16),

          // Duration
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Duration (minutes) *',
                    hintText: 'Enter duration',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final minutes = int.tryParse(value) ?? 0;
                    vm.setDuration(Duration(minutes: minutes));
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  initialValue: vm.attemptNumber.toString(),
                  decoration: const InputDecoration(
                    labelText: 'Attempt Number',
                    hintText: 'Enter attempt number',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final attempt = int.tryParse(value) ?? 1;
                    vm.setAttemptNumber(attempt);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScoresStep(SessionCreateViewModel vm) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Session Scores',
            style: AppTextStyles.titleL(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Rate different aspects of the session performance.',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
          const SizedBox(height: 24),

          // Score sliders
          _buildScoreSlider('Accuracy', vm.accuracy, vm.setAccuracy),
          _buildScoreSlider('Fluency', vm.fluency, vm.setFluency),
          _buildScoreSlider('Coherence', vm.coherence, vm.setCoherence),
          _buildScoreSlider('Grammar', vm.grammar, vm.setGrammar),
          _buildScoreSlider('Vocabulary', vm.vocab, vm.setVocab),
          _buildScoreSlider(
              'Speaking Rate', vm.speakingRate, vm.setSpeakingRate),

          const SizedBox(height: 16),

          // Overall Score (calculated)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(
                  'Overall Score:',
                  style: AppTextStyles.titleM(context).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${vm.overallScore.round()}%',
                  style: AppTextStyles.titleM(context).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Feedback Text
          TextFormField(
            initialValue: vm.feedbackText,
            decoration: const InputDecoration(
              labelText: 'Feedback Text',
              hintText: 'Enter feedback or comments',
              border: OutlineInputBorder(),
            ),
            maxLines: 4,
            onChanged: vm.setFeedbackText,
          ),
        ],
      ),
    );
  }

  Widget _buildScoreSlider(
      String label, double value, Function(double) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                '${value.round()}%',
                style: AppTextStyles.bodyM(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: 1.0,
            max: 100.0,
            divisions: 99,
            activeColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(SessionCreateViewModel vm) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          if (vm.currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: vm.previousStep,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                ),
                child: const Text('Previous'),
              ),
            ),
          if (vm.currentStep > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _getNextButtonAction(vm),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(_getNextButtonText(vm)),
            ),
          ),
        ],
      ),
    );
  }

  VoidCallback? _getNextButtonAction(SessionCreateViewModel vm) {
    if (vm.isLoading) return null;

    switch (vm.currentStep) {
      case 0:
        return vm.canProceedFromStep0 ? vm.nextStep : null;
      case 1:
        return vm.canProceedFromStep1 ? vm.nextStep : null;
      case 2:
        return vm.canCreateSession ? () => _createSession(vm) : null;
      default:
        return null;
    }
  }

  String _getNextButtonText(SessionCreateViewModel vm) {
    if (vm.isLoading) return 'Loading...';

    switch (vm.currentStep) {
      case 0:
      case 1:
        return 'Next';
      case 2:
        return 'Create Session';
      default:
        return 'Next';
    }
  }

  Future<void> _createSession(SessionCreateViewModel vm) async {
    final success = await vm.createCompleteSession();

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? 'Failed to create session'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
