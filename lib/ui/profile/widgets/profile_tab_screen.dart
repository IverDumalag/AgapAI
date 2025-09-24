import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:agapai/ui/profile/view_model/profile_tab_view_model.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/routing/routes.dart';
import 'package:agapai/data/services/profile_services.dart';

class ProfileTabScreen extends StatefulWidget {
  const ProfileTabScreen({super.key});

  @override
  State<ProfileTabScreen> createState() => _ProfileTabScreenState();
}

class _ProfileTabScreenState extends State<ProfileTabScreen> {
  @override
  void initState() {
    super.initState();
    // Load profile data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileTabViewModel>().loadUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileTabViewModel>(
      builder: (context, vm, child) {
        if (vm.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.white,
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        if (vm.error != null) {
          return Scaffold(
            backgroundColor: AppColors.white,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading profile',
                    style: AppTextStyles.titleL(context).copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      vm.error!,
                      style: AppTextStyles.bodyM(context).copyWith(
                        color: AppColors.gray,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => vm.loadUserProfile(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return _buildProfileContent(context, vm);
      },
    );
  }

  Widget _buildProfileContent(BuildContext context, ProfileTabViewModel vm) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo_AgapAI.png',
              height: 26,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12), // Space between logo and text
            Text(
              'Profile',
              style: AppTextStyles.titleL(context).copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            tooltip: 'Log out',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirm Logout'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                final success = await vm.logout();
                if (success) {
                  if (context.mounted) {
                    context.go(AppRoutes.login);
                  }
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Logout failed. Please try again.')),
                    );
                  }
                }
              }
            },
          ),
        ],
        // Add bottom border
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: AppColors.gray.withOpacity(0.1), // Border color
            height: 1.0,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await vm.loadUserProfile();
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 40),
                _buildProfileSection(context, vm),
                const SizedBox(height: 40),
                _buildMainStats(context, vm),
                const SizedBox(height: 40),
                _buildStatisticsSection(context, vm),
                const SizedBox(height: 100), // Extra space for bottom navigation
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, ProfileTabViewModel vm) {
    return Column(
      children: [
        Stack(
          children: [
            GestureDetector(
              onTap: () => _showEditProfileDialog(context, vm),
              child: vm.avatarUrl != null
                  ? Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.network(
                          vm.avatarUrl!,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildDefaultAvatar(vm.firstName, vm.lastName);
                          },
                        ),
                      ),
                    )
                  : _buildDefaultAvatar(vm.firstName, vm.lastName),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => _showEditProfileDialog(context, vm),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 3),
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: AppColors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          vm.fullName,
          style: AppTextStyles.h5(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          vm.joinDateFormatted,
          style: AppTextStyles.bodyM(context).copyWith(
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  Widget _buildMainStats(BuildContext context, ProfileTabViewModel vm) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(context, vm.totalSessions.toString(), 'Sessions'),
        _buildStatItem(context, vm.totalPlays.toString(), 'Plays'),
        _buildStatItem(context, '${vm.avgAccuracy}%', 'Avg. Accuracy'),
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.h4(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodyM(context).copyWith(
            color: AppColors.gray,
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsSection(BuildContext context, ProfileTabViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Statistics',
          style: AppTextStyles.titleL(context).copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
          children: [
            _buildStatCard(
              context,
              Icons.calendar_today,
              'Recent Activity',
              '${vm.recentSessions} sessions',
              'this week',
            ),
            _buildStatCard(
              context,
              Icons.bar_chart,
              'Most Active Category',
              vm.mostActiveCategory,
              '${vm.categorySessionCount} sessions',
            ),
            _buildStatCard(
              context,
              Icons.emoji_events,
              'Best Accuracy Score',
              '${vm.bestAccuracyScore}%',
              vm.bestAccuracySubject,
            ),
            _buildStatCard(
              context,
              Icons.play_arrow,
              'Top Played Session',
              vm.topPlayedSession,
              '${vm.topSessionPlays} plays',
            ),
            _buildStatCard(
              context,
              Icons.bookmark,
              'Saved Categories',
              vm.savedCategories.toString(),
              'bookmarked',
            ),
            _buildStatCard(
              context,
              Icons.trending_up,
              'Accuracy Trend',
              '+${vm.accuracyTrend}%',
              'this week',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.titleM(context).copyWith(
              color: AppColors.textDark,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitle,
            style: AppTextStyles.bodyS(context).copyWith(
              color: AppColors.gray,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar(String firstName, String lastName) {
    final initial = (firstName.isNotEmpty ? firstName[0] : '') +
        (lastName.isNotEmpty ? lastName[0] : '');
    final displayInitial = initial.isNotEmpty ? initial.toUpperCase() : '?';

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          displayInitial,
          style: AppTextStyles.h3(context).copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, ProfileTabViewModel vm) {
    showDialog(
      context: context,
      builder: (context) => EditProfileDialog(viewModel: vm),
    );
  }
} // End of _buildProfileContent method

class EditProfileDialog extends StatefulWidget {
  final ProfileTabViewModel viewModel;

  const EditProfileDialog({super.key, required this.viewModel});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _usernameController;
  bool _isLoading = false;
  String? _errorMessage;
  bool _shouldRemoveAvatar = false;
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
    _avatarLoadedSuccessfully = widget.viewModel.avatarUrl != null;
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
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          displayInitial,
          style: AppTextStyles.h4(context).copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    setState(() => _errorMessage = message);
  }

  void _clearError() {
    setState(() => _errorMessage = null);
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final availableHeight = screenHeight - keyboardHeight - 48; // 48 for top/bottom padding

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: availableHeight * 0.9,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Error message display
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: AppTextStyles.bodyM(context).copyWith(
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            if (_errorMessage != null) const SizedBox(height: 16),

            // Avatar section
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.2),
                        width: 2,
                      ),
                    ),
                    child: (widget.viewModel.avatarUrl != null && !_shouldRemoveAvatar)
                        ? ClipOval(
                            child: Image.network(
                              widget.viewModel.avatarUrl!,
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) {
                                  // Image loaded successfully
                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                    if (mounted) {
                                      setState(() {
                                        _avatarLoadedSuccessfully = true;
                                      });
                                    }
                                  });
                                  return child;
                                }
                                return child; // Show loading child
                              },
                              errorBuilder: (context, error, stackTrace) {
                                // Image failed to load
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  if (mounted) {
                                    setState(() {
                                      _avatarLoadedSuccessfully = false;
                                    });
                                  }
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
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _updateAvatar,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: AppColors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                  // if (widget.viewModel.avatarUrl != null && !_shouldRemoveAvatar && _avatarLoadedSuccessfully)
                  //   Positioned(
                  //     top: 0,
                  //     right: 0,
                  //     child: GestureDetector(
                  //       onTap: _removeAvatar,
                  //       child: Container(
                  //         width: 24,
                  //         height: 24,
                  //         decoration: BoxDecoration(
                  //           color: Colors.red,
                  //           shape: BoxShape.circle,
                  //           border: Border.all(color: AppColors.white, width: 2),
                  //         ),
                  //         child: const Icon(
                  //           Icons.close,
                  //           color: AppColors.white,
                  //           size: 14,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form fields
            TextField(
              controller: _firstNameController,
              decoration: InputDecoration(
                labelText: 'First Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _lastNameController,
              decoration: InputDecoration(
                labelText: 'Last Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.white,
                              ),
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
    );
  }

  Future<bool> _checkUsernameAvailability(String username) async {
    try {
      // Import the profile service to check username availability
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
        // Success - avatar will be updated automatically
        setState(() {
          _avatarLoadedSuccessfully = false; // Reset to check loading again
        });
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to update avatar');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _removeAvatar() async {
    _clearError();
    setState(() => _isLoading = true);

    try {
      final success = await widget.viewModel.removeAvatar();
      if (success && mounted) {
        // Avatar removed successfully - update local state
        setState(() {
          _shouldRemoveAvatar = false;
          _avatarLoadedSuccessfully = false;
        });
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to remove avatar');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    _clearError();

    // Form validation
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final username = _usernameController.text.trim();

    if (firstName.isEmpty) {
      _showError('First name is required');
      return;
    }

    if (lastName.isEmpty) {
      _showError('Last name is required');
      return;
    }

    if (username.isEmpty) {
      _showError('Username is required');
      return;
    }

    if (username.length < 3) {
      _showError('Username must be at least 3 characters long');
      return;
    }

    // Check username availability if it's being changed
    if (username != widget.viewModel.username) {
      setState(() => _isLoading = true);
      final isAvailable = await _checkUsernameAvailability(username);
      setState(() => _isLoading = false);

      if (!isAvailable) {
        return; // Error already shown
      }
    }

    setState(() => _isLoading = true);

    try {
      final success = await widget.viewModel.updateProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        username: _usernameController.text.trim(),
      );

      if (success && mounted) {
        // Reset the remove avatar flag on successful save
        _shouldRemoveAvatar = false;
        Navigator.of(context).pop();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else if (mounted) {
        _showError(widget.viewModel.error ?? 'Failed to update profile');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
