import 'package:agapai/ui/session/view_model/session_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/text_styles.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/session/widgets/session_progress_card.dart';
import 'package:go_router/go_router.dart';


class SessionsTabScreen extends StatelessWidget {
  const SessionsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
  final vm = context.watch<SessionsTabViewModel>();
  final sessions = vm.sessions;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('My Sessions', style: AppTextStyles.titleM(context).copyWith(color: AppColors.textDark)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0, // Prevent tonal elevation / color shift when scrolling
        surfaceTintColor: Colors.transparent, // Disable Material 3 surface tint overlay
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(35, 10, 35, 0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: TextField(
                      onChanged: vm.setQuery,
                      decoration: InputDecoration(
                        hintText: 'Search sessions',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColors.lightgray),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: AppColors.lightgray),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 50,
                  width: 50,
                  child: OutlinedButton(
                    onPressed: () {
                      final subjects = vm.subjects;
                      final current = vm.activeSubject;
                      if (current == null) {
                        vm.toggleSubject(subjects.first);
                      } else {
                        final idx = subjects.indexOf(current);
                        final next = idx == subjects.length - 1 ? null : subjects[idx + 1];
                        vm.toggleSubject(next);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      side: BorderSide(color: AppColors.lightgray),
                      backgroundColor: vm.activeSubject != null ? AppColors.primary.withOpacity(0.15) : AppColors.surfaceVariant,
                    ),
                    child: Icon(Icons.filter_list, color: vm.activeSubject != null ? AppColors.primary : AppColors.textDark),
                  ),
                ),
              ],
            ),
            if (vm.activeSubject != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => vm.toggleSubject(null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(vm.activeSubject!, style: AppTextStyles.labelM(context).copyWith(color: AppColors.primary)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusScope.of(context).unfocus(),
                child: sessions.isEmpty
                    ? Center(
                        child: Text('No sessions found', style: AppTextStyles.bodyM(context).copyWith(color: AppColors.gray)),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.only(bottom: 35),
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: sessions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final s = sessions[i];
                          return SessionProgressCard(
                            subject: s.item.subtitle,
                            title: s.item.title,
                            date: s.item.date,
                            durationSeconds: s.sessionLength,
                            rating: s.sessionRating,
                            donutSize: 60,
                            onTap: () => context.push('/session/${s.item.id}'),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
