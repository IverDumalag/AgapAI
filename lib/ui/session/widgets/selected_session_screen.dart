import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/view_model/selected_session_view_model.dart';
import 'package:agapai/ui/session/widgets/share_session_bottom_sheet.dart';
import 'package:agapai/ui/session/widgets/session_assessment_result_screen.dart';
import 'package:agapai/routing/routes.dart';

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

class _SelectedSessionBody extends StatefulWidget {
  const _SelectedSessionBody();

  @override
  State<_SelectedSessionBody> createState() => _SelectedSessionBodyState();
}

class _SelectedSessionBodyState extends State<_SelectedSessionBody>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showFullScreenImage(BuildContext context, String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      // Show placeholder or no-image dialog
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No image available for this session'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black87,
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: SafeArea(
                child: Stack(
                  children: [
                    InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Center(
                        child: Hero(
                          tag: 'session_image_$imagePath',
                          child: imagePath.startsWith('http')
                              ? Image.network(
                                  imagePath,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Image.asset(
                                      'assets/images/image_sample.png',
                                      fit: BoxFit.contain,
                                    );
                                  },
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value: loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                    .cumulativeBytesLoaded /
                                                loadingProgress
                                                    .expectedTotalBytes!
                                            : null,
                                        color: Colors.white,
                                      ),
                                    );
                                  },
                                )
                              : Image.asset(
                                  imagePath,
                                  fit: BoxFit.contain,
                                ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16,
                      right: 16,
                      child: IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 24),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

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
          onPressed: () {
            // Try to pop the navigation stack
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              // If can't pop (e.g., deep link entry point), go to home
              debugPrint('[SelectedSessionScreen] No navigation stack, navigating to home');
              context.go(AppRoutes.home);
            }
          },
        ),
        actions: [
          Builder(
            builder: (context) => Container(
              margin: const EdgeInsets.only(right: 10),
              child: IconButton(
                icon: const Icon(Icons.ios_share_rounded,
                    color: AppColors.primary),
                tooltip: 'Share Session',
                onPressed: () => _showShareBottomSheet(context, vm),
              ),
            ),
          ),
        ],
      ),
      body: vm.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Loading session...',
                    style: AppTextStyles.bodyM(context)
                        .copyWith(color: AppColors.gray),
                  ),
                ],
              ),
            )
          : vm.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 48, color: Colors.red.shade300),
                      const SizedBox(height: 16),
                      Text(
                        vm.error!,
                        style: AppTextStyles.bodyM(context)
                            .copyWith(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      // Scrollable content area
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(35, 10, 35, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Section with Image
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () => _showFullScreenImage(
                                      context,
                                      vm.sessionImageUrl,
                                    ),
                                    child: Hero(
                                      tag:
                                          'session_image_${vm.sessionImageUrl ?? 'placeholder'}',
                                      child: Container(
                                        width: 70,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color:
                                                AppColors.gray.withOpacity(0.4),
                                            width: 0.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withOpacity(0.08),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                          image: vm.sessionImageUrl != null &&
                                                  vm.sessionImageUrl!.isNotEmpty
                                              ? DecorationImage(
                                                  image: vm.sessionImageUrl!
                                                          .startsWith('http')
                                                      ? NetworkImage(vm
                                                              .sessionImageUrl!)
                                                          as ImageProvider
                                                      : AssetImage(
                                                          vm.sessionImageUrl!),
                                                  fit: BoxFit.cover,
                                                  onError: (error, stackTrace) {
                                                    // If network image fails, fallback will be handled by error widget
                                                  },
                                                )
                                              : DecorationImage(
                                                  image: AssetImage(
                                                      'assets/images/image_sample.png'),
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                        child: vm.sessionImageUrl == null ||
                                                vm.sessionImageUrl!.isEmpty
                                            ? Material(
                                                color: Colors.transparent,
                                                child: InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  onTap: () =>
                                                      _showFullScreenImage(
                                                    context,
                                                    'assets/images/image_sample.png',
                                                  ),
                                                  child: Center(
                                                    child: Icon(
                                                      Icons.image_outlined,
                                                      color: AppColors.gray,
                                                      size: 24,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : Material(
                                                color: Colors.transparent,
                                                child: InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  onTap: () =>
                                                      _showFullScreenImage(
                                                    context,
                                                    vm.sessionImageUrl,
                                                  ),
                                                  child: Align(
                                                    alignment:
                                                        Alignment.bottomRight,
                                                    child: Container(
                                                      margin:
                                                          const EdgeInsets.all(
                                                              4),
                                                      padding:
                                                          const EdgeInsets.all(
                                                              4),
                                                      decoration: BoxDecoration(
                                                        color: Colors.black54,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.fullscreen,
                                                        color: Colors.white,
                                                        size: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          vm.title,
                                          style: AppTextStyles.titleL(context)
                                              .copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            vm.category,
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
                              const SizedBox(height: 24),

                              // Content Section with TTS - This will fill remaining space
                              Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: vm.ttsPlaying
                                          ? AppColors.primary.withOpacity(0.3)
                                          : Colors.transparent,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // TTS Button Row
                                      Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(24),
                                          onTap: vm.toggleTts,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              AnimatedContainer(
                                                duration: const Duration(
                                                    milliseconds: 200),
                                                decoration: BoxDecoration(
                                                  color: vm.ttsPlaying
                                                      ? AppColors.primary
                                                      : AppColors.primary
                                                          .withOpacity(0.12),
                                                  shape: BoxShape.circle,
                                                ),
                                                padding:
                                                    const EdgeInsets.all(8),
                                                child: Icon(
                                                  vm.ttsPlaying
                                                      ? Icons.stop
                                                      : Icons.volume_up,
                                                  color: vm.ttsPlaying
                                                      ? Colors.white
                                                      : AppColors.primary,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                vm.ttsPlaying
                                                    ? 'Stop Listening'
                                                    : 'Listen to Summary',
                                                style: AppTextStyles.labelM(
                                                        context)
                                                    .copyWith(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      // Summarized Text label
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.article_outlined,
                                            size: 18,
                                            color: AppColors.textDark
                                                .withOpacity(0.7),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Summarized Text',
                                            style: AppTextStyles.titleS(context)
                                                .copyWith(
                                              color: AppColors.textDark,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      // Scrollable summarized text - This will fill remaining space
                                      Expanded(
                                        child: Scrollbar(
                                          thumbVisibility: true,
                                          child: SingleChildScrollView(
                                            child: AnimatedDefaultTextStyle(
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              style:
                                                  AppTextStyles.bodyM(context)
                                                      .copyWith(
                                                color: AppColors.textDark,
                                                height: 1.5,
                                              ),
                                              child: Text(vm.content),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),

                      // Sticky Bottom Section
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(35, 16, 35, 25),
                          child: Column(
                            children: [
                              // Audio Player Controls
                              Column(
                                children: [
                                  // Progress Bar
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 4,
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 6,
                                      ),
                                      overlayShape:
                                          const RoundSliderOverlayShape(
                                        overlayRadius: 8,
                                      ),
                                    ),
                                    child: Slider(
                                      value: vm.audioProgress,
                                      onChanged: (v) => vm.seekAudio(v),
                                      activeColor: AppColors.primary,
                                      inactiveColor:
                                          AppColors.gray.withOpacity(0.2),
                                    ),
                                  ),

                                  // Time Labels
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          vm.audioPositionText,
                                          style: AppTextStyles.labelS(context)
                                              .copyWith(
                                            color: AppColors.gray,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          vm.audioDurationText,
                                          style: AppTextStyles.labelS(context)
                                              .copyWith(
                                            color: AppColors.gray,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // Playback Controls
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _buildControlButton(
                                        icon: Icons.replay_10,
                                        onPressed: () => _seekBackward(vm),
                                      ),
                                      const SizedBox(width: 24),
                                      _buildPlayPauseButton(vm),
                                      const SizedBox(width: 24),
                                      _buildControlButton(
                                        icon: Icons.forward_10,
                                        onPressed: () => _seekForward(vm),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 42),

                              // View Result Button
                              SizedBox(
                                height: 52,
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: vm.latestScores != null
                                      ? () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  SessionAssessmentResultScreen(
                                                sessionScore: vm.latestScores!,
                                                sessionTitle: vm.title,
                                                sessionContent: vm.content,
                                                sessionId: vm
                                                    .sessionId, // Pass the sessionId
                                                isOwner: vm
                                                    .isOwner, // Pass the ownership status
                                              ),
                                            ),
                                          );
                                        }
                                      : null, // Disable button if no scores available
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: vm.latestScores != null
                                        ? AppColors.primary
                                        : AppColors.gray.withOpacity(0.5),
                                    foregroundColor: Colors.white,
                                    elevation: vm.latestScores != null ? 2 : 0,
                                    shadowColor:
                                        AppColors.primary.withOpacity(0.3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                          vm.latestScores != null
                                              ? Icons.insights
                                              : Icons.info_outline,
                                          size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        vm.latestScores != null
                                            ? 'View Result'
                                            : 'No Results',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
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
                    ],
                  ),
                ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: Icon(
          icon,
          color: AppColors.primary,
          size: 35,
        ),
      ),
    );
  }

  Widget _buildPlayPauseButton(SelectedSessionViewModel vm) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: vm.toggleAudio,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: vm.audioBuffering
                  ? SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Icon(
                      vm.audioPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 28,
                      key: ValueKey(vm.audioPlaying),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void _seekBackward(SelectedSessionViewModel vm) {
    final newPos = vm.audioPosition - const Duration(seconds: 10);
    final totalMs = vm.audioDuration.inMilliseconds;
    if (totalMs > 0) {
      final clamped = newPos < Duration.zero ? Duration.zero : newPos;
      final progress = clamped.inMilliseconds / totalMs;
      vm.seekAudio(progress);
    }
  }

  void _seekForward(SelectedSessionViewModel vm) {
    final newPos = vm.audioPosition + const Duration(seconds: 10);
    final totalMs = vm.audioDuration.inMilliseconds;
    if (totalMs > 0) {
      final clamped = newPos > vm.audioDuration ? vm.audioDuration : newPos;
      final progress = clamped.inMilliseconds / totalMs;
      vm.seekAudio(progress);
    }
  }

  void _showShareBottomSheet(
      BuildContext context, SelectedSessionViewModel vm) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ChangeNotifierProvider.value(
        value: vm,
        child: const ShareSessionBottomSheet(),
      ),
    );
  }
}
