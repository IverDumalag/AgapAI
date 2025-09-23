import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/session_management/view_model/session_edit_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';

class SessionEditScreen extends StatefulWidget {
  const SessionEditScreen({super.key});

  @override
  State<SessionEditScreen> createState() => _SessionEditScreenState();
}

class _SessionEditScreenState extends State<SessionEditScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionEditViewModel>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionEditViewModel>(
      builder: (context, vm, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'Edit Session',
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
            actions: [
              if (!vm.isLoading)
                TextButton(
                  onPressed: vm.canUpdate ? () => _updateSession(vm) : null,
                  child: Text(
                    'Save',
                    style: TextStyle(
                      color: vm.canUpdate ? AppColors.primary : AppColors.gray,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          body: _buildBody(vm),
        );
      },
    );
  }

  Widget _buildBody(SessionEditViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (vm.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Error Loading Session',
              style: AppTextStyles.titleM(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              vm.error!,
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: vm.initialize,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (vm.session == null) {
      return const Center(
        child: Text('Session not found'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edit Session Information',
            style: AppTextStyles.titleL(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Update your session details below.',
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
          const SizedBox(height: 24),

          // Session Name
          TextFormField(
            initialValue: vm.sessionName,
            decoration: const InputDecoration(
              labelText: 'Session Name *',
              hintText: 'Enter session name',
              border: OutlineInputBorder(),
            ),
            onChanged: vm.setSessionName,
          ),
          const SizedBox(height: 16),

          // Category (readonly for now)
          DropdownButtonFormField<int>(
            value: vm.categoryId,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
              helperText: 'Category cannot be changed after creation',
            ),
            items: vm.categories.map((category) {
              return DropdownMenuItem(
                value: category.categoryId,
                child: Text(category.categoryName),
              );
            }).toList(),
            onChanged: null, // Disabled for now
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
                activeColor: AppColors.primary,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Update button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: vm.canUpdate && !vm.isLoading
                  ? () => _updateSession(vm)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: vm.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Update Session'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateSession(SessionEditViewModel vm) async {
    final success = await vm.updateSession();

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? 'Failed to update session'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
