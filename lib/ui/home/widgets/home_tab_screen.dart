import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/home/widgets/home_header.dart';
import 'package:agapai/ui/home/widgets/popular_categories.dart';
import 'package:agapai/ui/home/widgets/recent_sessions.dart';

class HomeTabScreen extends StatelessWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeTabViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeHeader(streakDays: vm.streakDays, points: vm.points),
            const SizedBox(height: 24),
            Text('Popular categories', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            PopularCategories(items: vm.categories),
            const SizedBox(height: 24),
            Text('Recent sessions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            RecentSessions(items: vm.recentSessions),
          ],
        ),
      ),
    );
  }
}
