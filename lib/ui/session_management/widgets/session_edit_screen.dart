import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  int _countWords(String text) {
    if (text.trim().isEmpty) return 0;
    return text.trim().split(RegExp(r'\s+')).length;
  }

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
              onPressed: () => Navigator.of(context).pop(false),
            ),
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

          // Summary Text (Read-only)
          TextFormField(
            initialValue: vm.summaryText,
            decoration: InputDecoration(
              labelText: 'Summary Text (Read-only)',
              hintText: 'Session summary cannot be edited',
              border: const OutlineInputBorder(),
              counterText: '${_countWords(vm.summaryText)} words',
              filled: true,
              fillColor: AppColors.gray.withOpacity(0.05),
              suffixIcon: Icon(
                Icons.lock_outline,
                color: AppColors.gray,
                size: 20,
              ),
            ),
            maxLines: 4,
            enabled: false,
            style: TextStyle(color: AppColors.textDark),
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
                onChanged: (value) => _handlePublicToggle(context, vm, value),
                thumbColor: WidgetStateProperty.all(AppColors.primary),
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

  Future<void> _handlePublicToggle(
    BuildContext context,
    SessionEditViewModel vm,
    bool value,
  ) async {
    // If turning ON (making public), show confirmation
    if (value && !vm.isPublic) {
      final confirmed = await _showPublicConsentDialog(context);
      if (confirmed == true) {
        vm.setIsPublic(true);
      }
    } else {
      // If turning OFF, no confirmation needed
      vm.setIsPublic(value);
    }
  }

  Future<bool?> _showPublicConsentDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.public,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Make Session Public?',
                style: AppTextStyles.titleM(context).copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'By making this session public:',
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildConsentPoint(
              context,
              Icons.visibility,
              'Anyone with the link can view this session',
            ),
            const SizedBox(height: 8),
            _buildConsentPoint(
              context,
              Icons.share,
              'The session can be shared and accessed publicly',
            ),
            const SizedBox(height: 8),
            _buildConsentPoint(
              context,
              Icons.search,
              'The session may appear in public listings',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.orange.shade200,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You can make it private again at any time',
                      style: AppTextStyles.bodyS(context).copyWith(
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: AppTextStyles.bodyM(context).copyWith(
                color: AppColors.gray,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Make Public'),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentPoint(BuildContext context, IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyM(context).copyWith(
              color: AppColors.gray,
            ),
          ),
        ),
      ],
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
      Navigator.of(context).pop(true); // Return true to indicate success
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? 'Failed to update session'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showMakePublicConfirmation(
    BuildContext context,
    SessionEditViewModel vm,
    bool value,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.public, color: AppColors.primary),
              const SizedBox(width: 12),
              const Text('Make Session Public?'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Making this session public will:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              _buildConfirmationPoint(
                Icons.visibility,
                'Allow anyone to view this session',
              ),
              const SizedBox(height: 8),
              _buildConfirmationPoint(
                Icons.link,
                'Enable sharing via link',
              ),
              const SizedBox(height: 8),
              _buildConfirmationPoint(
                Icons.search,
                'Make it discoverable in explore',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'You can make it private again later',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.gray),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Make Public'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      vm.setIsPublic(value);
    }
  }

  Widget _buildConfirmationPoint(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }
}
