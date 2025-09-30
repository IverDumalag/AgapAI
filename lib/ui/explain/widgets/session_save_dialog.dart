import 'package:flutter/material.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/explain/view_model/session_save_view_model.dart';
import 'package:provider/provider.dart';

class SessionSaveDialog extends StatelessWidget {
  final String? initialTitle;
  final String? initialTopic;
  final DateTime? initialDate;

  const SessionSaveDialog({
    super.key,
    this.initialTitle,
    this.initialTopic,
    this.initialDate,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SessionSaveViewModel(
        initialTitle: initialTitle,
        initialTopic: initialTopic,
        initialDate: initialDate,
      ),
      child: const _SessionSaveForm(),
    );
  }
}

class _SessionSaveForm extends StatefulWidget {
  const _SessionSaveForm();

  @override
  State<_SessionSaveForm> createState() => _SessionSaveFormState();
}

class _SessionSaveFormState extends State<_SessionSaveForm> {
  bool showMore = false;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SessionSaveViewModel>();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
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
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),

                const SizedBox(height: 20),

                // Title Field
                TextField(
                  controller: vm.titleController,
                  style: AppTextStyles.bodyM(context),
                  decoration: InputDecoration(
                    labelText: 'Session Title',
                    hintText: 'Give this session a memorable name…',
                    hintStyle: AppTextStyles.bodyM(context).copyWith(
                      color: AppColors.gray.withOpacity(0.6),
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.gray.withOpacity(0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.gray.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.red.shade300, width: 1.5),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.red.shade300, width: 1.5),
                    ),
                    errorText: vm.titleError,
                    prefixIcon: Icon(
                      Icons.edit_note,
                      color: vm.titleError != null
                          ? Colors.red.shade300
                          : AppColors.primary,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceVariant.withOpacity(0.3),
                  ),
                  onChanged: vm.setTitle,
                  textCapitalization: TextCapitalization.sentences,
                ),

                const SizedBox(height: 16),

                // Category Dropdown
                DropdownButtonFormField<String>(
                  initialValue: vm.topic,
                  items: vm.topics
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(
                              t,
                              style: AppTextStyles.bodyM(context),
                            ),
                          ))
                      .toList(),
                  onChanged: vm.setTopic,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.gray.withOpacity(0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.gray.withOpacity(0.3)),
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
                    color: vm.isPublic
                        ? AppColors.primary.withOpacity(0.05)
                        : AppColors.surfaceVariant.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: vm.isPublic
                          ? AppColors.primary.withOpacity(0.2)
                          : AppColors.gray.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: vm.isPublic
                              ? AppColors.primary.withOpacity(0.1)
                              : AppColors.gray.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          vm.isPublic ? Icons.public : Icons.lock_outline,
                          color: vm.isPublic ? AppColors.primary : AppColors.gray,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vm.isPublic
                                  ? 'Public Session'
                                  : 'Private Session',
                              style: AppTextStyles.bodyM(context).copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              vm.isPublic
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
                        value: vm.isPublic,
                        onChanged: vm.setPublic,
                        activeColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),

                if (!showMore)
                  Center(
                    child: TextButton.icon(
                      onPressed: () => setState(() => showMore = true),
                      icon: const Icon(Icons.expand_more),
                      label: Text(
                        'Add notes',
                        style: AppTextStyles.labelM(context).copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                if (showMore)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: TextField(
                      controller: vm.notesController,
                      style: AppTextStyles.bodyM(context),
                      decoration: InputDecoration(
                        labelText: 'Notes & Reflections',
                        hintText: 'Add any thoughts or key takeaways...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: Icon(Icons.note_add, color: AppColors.primary),
                        filled: true,
                        fillColor: AppColors.surfaceVariant.withOpacity(0.3),
                      ),
                      maxLines: 3,
                      minLines: 3,
                      onChanged: vm.setNotes,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ),

                const SizedBox(height: 28),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: vm.isValid
                            ? () async {
                                await vm.saveSession();
                                if (context.mounted) {
                                  Navigator.of(context).pop(true);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: const [
                                          Icon(Icons.check_circle,
                                              color: Colors.white, size: 20),
                                          SizedBox(width: 8),
                                          Text('Session saved successfully!'),
                                        ],
                                      ),
                                      backgroundColor: AppColors.primary,
                                    ),
                                  );
                                }
                              }
                            : null,
                        icon: const Icon(Icons.save),
                        label: const Text('Save Session'),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}