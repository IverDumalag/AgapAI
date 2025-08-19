import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:agapai/ui/scan/view_model/scan_result_view_model.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';

class ScanResultScreen extends StatelessWidget {
  final File file;
  const ScanResultScreen({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    final input = InputImage.fromFile(file);
    return ChangeNotifierProvider(
      create: (_) => ScanResultViewModel(input),
      child: const _ScanResultBody(),
    );
  }
}

class _ScanResultBody extends StatelessWidget {
  const _ScanResultBody();
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScanResultViewModel>();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Result', style: AppTextStyles.titleM(context).copyWith(color: AppColors.textDark)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.error != null
              ? Center(child: Text(vm.error!, style: AppTextStyles.bodyM(context).copyWith(color: Colors.red)))
              : Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Extracted Text', style: AppTextStyles.titleS(context).copyWith(color: AppColors.textDark, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(vm.rawText.isEmpty ? 'No text detected.' : vm.rawText, style: AppTextStyles.bodyM(context)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Summary', style: AppTextStyles.titleS(context).copyWith(color: AppColors.textDark, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(vm.summary.isEmpty ? 'No summary available.' : vm.summary, style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray)),
                    ],
                  ),
                ),
    );
  }
}
