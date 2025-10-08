import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:agapai/ui/profile/view_model/profile_tab_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/data/services/profile_services.dart';
import 'package:agapai/ui/core/utils/validation_utils.dart';

class EditProfileDialog extends StatefulWidget {
  final ProfileTabViewModel viewModel;

  const EditProfileDialog({super.key, required this.viewModel});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _usernameController;
  bool _isLoading = false;
  String? _errorMessage;
  bool _avatarLoadedSuccessfully = false;

  @override
  void initState() {
    super.initState();
    _firstNameController =
        TextEditingController(text: widget.viewModel.firstName);
    _lastNameController =
        TextEditingController(text: widget.viewModel.lastName);
    _usernameController =
        TextEditingController(text: widget.viewModel.username);
    _avatarLoadedSuccessfully = widget.viewModel.avatarUrl != null &&
        widget.viewModel.avatarUrl!.isNotEmpty;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Widget _buildDefaultAvatarDialog(String firstName, String lastName) {
    final initial = (firstName.isNotEmpty ? firstName[0] : '') +
        (lastName.isNotEmpty ? lastName[0] : '');
    final displayInitial = initial.isNotEmpty ? initial.toUpperCase() : '?';

    return Container(
      width: 100,
      height: 100,
      decoration:
          const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
      child: Center(
        child: Text(
          displayInitial,
          style: AppTextStyles.h4(context)
              .copyWith(color: AppColors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _showError(String message) => setState(() => _errorMessage = message);
  void _clearError() => setState(() => _errorMessage = null);

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final availableHeight = screenHeight - keyboardHeight - 48;

    final hasAvatar = widget.viewModel.avatarUrl != null &&
        widget.viewModel.avatarUrl!.isNotEmpty;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: availableHeight * 0.9),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Edit Profile',
                          style: AppTextStyles.titleL(context).copyWith(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close)),
                      ]),
                  const SizedBox(height: 16),

                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withOpacity(0.25)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: AppTextStyles.bodyM(context)
                                  .copyWith(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Avatar
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.primary.withOpacity(0.2),
                                width: 2),
                          ),
                          child: (hasAvatar)
                              ? ClipOval(
                                  child: Image.network(
                                    widget.viewModel.avatarUrl!,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          if (mounted)
                                            setState(() =>
                                                _avatarLoadedSuccessfully =
                                                    true);
                                        });
                                        return child;
                                      }
                                      return child;
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                        if (mounted)
                                          setState(() =>
                                              _avatarLoadedSuccessfully =
                                                  false);
                                      });
                                      return _buildDefaultAvatarDialog(
                                        _firstNameController.text.trim(),
                                        _lastNameController.text.trim(),
                                      );
                                    },
                                  ),
                                )
                              : _buildDefaultAvatarDialog(
                                  _firstNameController.text.trim(),
                                  _lastNameController.text.trim(),
                                ),
                        ),
                        // Camera - update avatar
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Tooltip(
                            message: 'Change photo',
                            child: GestureDetector(
                              onTap: _updateAvatar,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: AppColors.white, width: 2),
                                ),
                                child: const Icon(Icons.camera_alt,
                                    color: AppColors.white, size: 16),
                              ),
                            ),
                          ),
                        ),
                        // NEW: Remove avatar  only when existing and loaded
                        if (hasAvatar && _avatarLoadedSuccessfully)
                          Positioned(
                            top: -6,
                            right: 28,
                            child: Tooltip(
                              message: 'Remove photo',
                              child: GestureDetector(
                                onTap: _removeAvatar,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade400,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.white, width: 2),
                                  ),
                                  child: const Icon(Icons.close,
                                      color: AppColors.white, size: 14),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Form fields (Material text fields, min 48px targets)
                  TextFormField(
                    controller: _firstNameController,
                    textInputAction: TextInputAction.next,
                    validator: ValidationUtils.validateFirstName,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r"[A-Za-z'-]")),
                      LengthLimitingTextInputFormatter(30),
                    ],
                    decoration: InputDecoration(
                      labelText: 'First Name',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lastNameController,
                    textInputAction: TextInputAction.next,
                    validator: ValidationUtils.validateLastName,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r"[A-Za-z'-]")),
                      LengthLimitingTextInputFormatter(30),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Last Name',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _usernameController,
                    textInputAction: TextInputAction.done,
                    validator: ValidationUtils.validateUsername,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r"[A-Za-z0-9]")),
                      LengthLimitingTextInputFormatter(30),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                              minimumSize: const Size.fromHeight(48)),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.white),
                                  ),
                                )
                              : const Text('Save'),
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
    );
  }

  Future<bool> _checkUsernameAvailability(String username) async {
    try {
      final profileService = ProfileService();
      final isAvailable = await profileService.isUsernameAvailable(username);
      if (!isAvailable) {
        _showError('Username is already taken');
        return false;
      }
      return true;
    } catch (e) {
      _showError('Error checking username: ${e.toString()}');
      return false;
    }
  }

  Future<void> _updateAvatar() async {
    _clearError();
    setState(() => _isLoading = true);
    try {
      final success = await widget.viewModel.updateAvatar();
      if (success && mounted) {
        setState(() => _avatarLoadedSuccessfully =
            false); // will re-evaluate on load builder
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to update avatar');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _removeAvatar() async {
    _clearError();
    setState(() => _isLoading = true);
    try {
      final success = await widget.viewModel.removeAvatar();
      if (success && mounted) {
        setState(() => _avatarLoadedSuccessfully = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo removed')),
        );
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to remove avatar');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    _clearError();

    // Validate the form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final username = _usernameController.text.trim();

    if (username != widget.viewModel.username) {
      setState(() => _isLoading = true);
      final isAvailable = await _checkUsernameAvailability(username);
      setState(() => _isLoading = false);
      if (!isAvailable) return;
    }

    setState(() => _isLoading = true);
    try {
      final success = await widget.viewModel.updateProfile(
        firstName: firstName,
        lastName: lastName,
        username: username,
      );

      if (success && mounted) {
        Navigator.of(context).pop();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Profile updated successfully!'),
                backgroundColor: Colors.green),
          );
        }
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to update profile');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
