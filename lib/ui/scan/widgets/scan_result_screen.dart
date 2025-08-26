import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:agapai/ui/scan/view_model/scan_result_view_model.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/routing/routes.dart';

class ScanResultScreen extends StatelessWidget {
  final File file;
  const ScanResultScreen({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    final input = InputImage.fromFile(file);
    return ChangeNotifierProvider(
      create: (_) => ScanResultViewModel(input),
    child: _ScanResultBody(file: file),
    );
  }
}

class _ScanResultBody extends StatelessWidget {
  final File file;
  const _ScanResultBody({required this.file});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScanResultViewModel>();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Result', style: AppTextStyles.titleM(context).copyWith(color: AppColors.textDark)),
        centerTitle: true,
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
              : DefaultTabController(
                  length: 2,
                  initialIndex: 1, // Summary first
                  child: Column(
                    children: [
                      // Image preview card
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                        child: GestureDetector(
                          onTap: () => _showImageFullscreen(context, file),
                          child: Hero(
                            tag: 'scan-image-${file.path}',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Stack(
                                children: [
                                  SizedBox(
                                    height: 140,
                                    width: double.infinity,
                                    child: Image.file(file, fit: BoxFit.cover),
                                  ),
                                  Positioned(
                                    right: 8,
                                    bottom: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.black45,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.fullscreen, color: Colors.white, size: 18),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Tabs
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TabBar(
                            indicator: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            labelColor: AppColors.primary,
                            unselectedLabelColor: AppColors.textDark,
                            tabs: const [
                              Tab(text: 'Extracted'),
                              Tab(text: 'Summary'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24,0,24,0),
                          child: TabBarView(
                            children: [
                              // Extracted Tab
                              _ExtractedTextView(text: vm.rawText),
                              // Summary Tab
                              _SummaryView(summary: vm.summary, ttsPlaying: vm.ttsPlaying, onToggleTts: vm.toggleTts),
                            ],
                          ),
                        ),
                      ),
                      // Bottom button
                      SafeArea(
                        minimum: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: SizedBox(
                          height: 60,
                          child: ElevatedButton(
                            onPressed: vm.summary.isEmpty ? null : () => context.push(AppRoutes.explain),
                            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(55)),
                            child: const Text('Test My Understanding'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _ExtractedTextView extends StatelessWidget {
  final String text;
  const _ExtractedTextView({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Scrollbar(
        child: SingleChildScrollView(
          child: Text(
            text.isEmpty ? 'No text detected.' : text,
            style: AppTextStyles.bodyM(context).copyWith(color: AppColors.textDark),
          ),
        ),
      ),
    );
  }
}

class _SummaryView extends StatelessWidget {
  final String summary;
  final bool ttsPlaying;
  final Future<void> Function() onToggleTts;
  const _SummaryView({required this.summary, required this.ttsPlaying, required this.onToggleTts});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Summary', style: AppTextStyles.titleS(context).copyWith(color: AppColors.textDark, fontWeight: FontWeight.w600)),
              ),
              FilledButton.icon(
                onPressed: summary.isEmpty ? null : onToggleTts,
                icon: Icon(ttsPlaying ? Icons.stop : Icons.volume_up),
                label: Text(ttsPlaying ? 'Stop' : 'Listen'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Scrollbar(
              child: SingleChildScrollView(
                child: Text(
                  summary.isEmpty ? 'No summary available.' : summary,
                  style: AppTextStyles.bodyM(context).copyWith(color: AppColors.textDark),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showImageFullscreen(BuildContext context, File file) {
  showDialog(
    context: context,
    barrierColor: Colors.black87,
    builder: (_) => GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Stack(
        children: [
          Center(
            child: Hero(
              tag: 'scan-image-${file.path}',
              child: InteractiveViewer(
                child: AspectRatio(
                  aspectRatio: 3/4,
                  child: Image.file(file, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// Previous _showExplainPrompt removed: direct navigation now
