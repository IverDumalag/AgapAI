import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:agapai/ui/core/themes/colors.dart';
import 'package:agapai/ui/core/widgets/now_playing_bar.dart';
import 'package:agapai/services/global_audio_provider.dart';

class ScaffoldWithNestedNavigation extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNestedNavigation(
      {super.key, required this.navigationShell});

  // Explicit bottom navigation bar height (excluding safe area bottom padding)
  static const double _bottomNavBarHeight = 75;

  @override
  Widget build(BuildContext context) {
    // Check if we're on the trending page or any explore page to hide FABs
    final currentLocation = GoRouterState.of(context).matchedLocation;
    final isOnTrendingPage = currentLocation.contains('/explore/trending');
    final isOnExplorePage = currentLocation.contains('/explore');

    return Consumer<GlobalAudioProvider>(
      builder: (context, audioProvider, child) {
        return Scaffold(
          body: navigationShell,
          floatingActionButton: (navigationShell.currentIndex != 4 && !isOnTrendingPage && !isOnExplorePage)
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Plus button for session management
                    FloatingActionButton(
                      heroTag: "session_management",
                      backgroundColor: AppColors.primary,
                      onPressed: () {
                        context.push('/session-management');
                      },
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    // Scan button
                    FloatingActionButton(
                      heroTag: "scan",
                      backgroundColor: AppColors.primary,
                      onPressed: () {
                        context.push('/scan');
                      },
                      child:
                          const Icon(Icons.document_scanner, color: Colors.white),
                    ),
                  ],
                )
              : null,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          bottomNavigationBar: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Now Playing Bar - only show if there's a current session or should keep bar visible
                if (audioProvider.shouldShowBar && !currentLocation.contains('/session/'))
                  NowPlayingBar(
                    sessionTitle: audioProvider.currentSessionTitle,
                    sessionId: audioProvider.currentSessionId,
                    isPlaying: audioProvider.isPlaying,
                    onPlayPause: audioProvider.hasCurrentSession ? () => audioProvider.togglePlayback() : null,
                    onSkipNext: audioProvider.hasCurrentSession ? () => audioProvider.skipNext() : null,
                    progress: audioProvider.progress,
                    position: audioProvider.position,
                    duration: audioProvider.duration,
                    onSeek: audioProvider.hasCurrentSession ? (value) => audioProvider.seekTo(value) : null,
                  ),
                // Bottom Navigation Bar
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      top:
                          BorderSide(color: AppColors.gray.withValues(alpha: 0.25), width: 1),
                    ),
                    color: Theme.of(context).bottomNavigationBarTheme.backgroundColor ??
                        Theme.of(context).colorScheme.surface,
                  ),
                  child: SizedBox(
                    height: _bottomNavBarHeight,
                    child: BottomNavigationBar(
                      type: BottomNavigationBarType.fixed,
                      currentIndex: navigationShell.currentIndex,
                      onTap: (index) => navigationShell.goBranch(index),
                      // Colors are provided by ThemeData.bottomNavigationBarTheme
                      items: const [
                        BottomNavigationBarItem(
                          icon: Icon(Icons.home),
                          label: 'Home',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.schedule),
                          label: 'Sessions',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.explore),
                          label: 'Explore',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.leaderboard),
                          label: 'Leader..',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.person),
                          label: 'Profile',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}