import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:io';
import 'package:agapai/ui/scan/view_model/scan_result_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/services/scan_data_service.dart';

class ScanResultScreen extends StatelessWidget {
  final File file;
  const ScanResultScreen({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    print('[ScanResultScreen] Building with file: ${file.path}');
    return ChangeNotifierProvider(
      create: (_) {
        print('[ScanResultScreen] Creating ScanResultViewModel');
        return ScanResultViewModel(InputImage.fromFile(file));
      },
      child: const _ScanResultBody(),
    );
  }
}

class _ScanResultBody extends StatefulWidget {
  const _ScanResultBody();

  @override
  State<_ScanResultBody> createState() => _ScanResultBodyState();
}

class _ScanResultBodyState extends State<_ScanResultBody> {
  @override
  void initState() {
    super.initState();
    print('[_ScanResultBody] initState called');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScanResultViewModel>();
    
    // Debug print on every build
    print('[_ScanResultBody] Building...');
    print('[_ScanResultBody] isLoading: ${vm.isLoading}');
    print('[_ScanResultBody] error: ${vm.error}');
    print('[_ScanResultBody] summary: "${vm.summary}"');
    print('[_ScanResultBody] summary length: ${vm.summary.length}');
    print('[_ScanResultBody] rawText length: ${vm.rawText.length}');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Step 2 of 4',
            style: AppTextStyles.labelS(context).copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          color: AppColors.primary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: vm.isLoading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Processing image...', style: AppTextStyles.bodyM(context)),
                ],
              ),
            )
          : vm.error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${vm.error}',
                        style: AppTextStyles.bodyM(context),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Debug info container
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.purple.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.purple),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('🔍 DEBUG INFO', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
                                  const SizedBox(height: 8),
                                  Text('Summary exists: ${vm.summary.isNotEmpty}'),
                                  Text('Summary length: ${vm.summary.length}'),
                                  Text('Raw text length: ${vm.rawText.length}'),
                                  if (vm.summary.isNotEmpty)
                                    Text('Summary preview: "${vm.summary.substring(0, vm.summary.length > 50 ? 50 : vm.summary.length)}..."'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            // Summary section
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.auto_awesome,
                                        color: AppColors.primary,
                                        size: 24,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Summary',
                                        style: AppTextStyles.titleS(context).copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: Icon(
                                          vm.ttsPlaying
                                              ? Icons.stop_circle
                                              : Icons.play_circle,
                                          color: AppColors.primary,
                                        ),
                                        onPressed: vm.toggleTts,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    vm.summary.isNotEmpty
                                        ? vm.summary
                                        : 'No summary available',
                                    style: AppTextStyles.bodyM(context).copyWith(
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            // Original text section
                            Text(
                              'Original Text',
                              style: AppTextStyles.titleS(context).copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.gray.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                vm.rawText.isNotEmpty
                                    ? vm.rawText
                                    : 'No text detected',
                                style: AppTextStyles.bodyS(context).copyWith(
                                  height: 1.5,
                                  color: AppColors.textDark.withOpacity(0.8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Bottom button
                    Container(
                      padding: const EdgeInsets.all(24),
                      child: SizedBox(
                        height: 56,
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: vm.summary.isNotEmpty
                              ? () {
                                  print('\n[_ScanResultBody] BUTTON PRESSED - Test My Understanding');
                                  print('[_ScanResultBody] Current summary: "${vm.summary}"');
                                  print('[_ScanResultBody] Summary length: ${vm.summary.length}');
                                  
                                  // Store summary in service
                                  final scanDataService = ScanDataService();
                                  print('[_ScanResultBody] Storing summary in ScanDataService...');
                                  scanDataService.setSummary(vm.summary);
                                  
                                  // Verify it was stored
                                  final storedSummary = scanDataService.currentSummary;
                                  print('[_ScanResultBody] Verified stored summary: "$storedSummary"');
                                  print('[_ScanResultBody] Stored summary length: ${storedSummary.length}');
                                  
                                  // Navigate
                                  print('[_ScanResultBody] Navigating to ${AppRoutes.explain}');
                                  context.push(AppRoutes.explain);
                                  print('[_ScanResultBody] Navigation initiated\n');
                                }
                              : () {
                                  print('[_ScanResultBody] Button pressed but summary is empty!');
                                },
                          icon: const Icon(Icons.mic, size: 20),
                          label: const Text(
                            'Test My Understanding',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: vm.summary.isNotEmpty
                                ? AppColors.primary
                                : AppColors.gray.withOpacity(0.3),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}