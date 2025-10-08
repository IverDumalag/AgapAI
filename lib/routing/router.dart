import 'package:agapai/data/services/auth_service.dart';
import 'package:agapai/data/services/points_services.dart';
import 'package:agapai/services/pending_deep_link_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';

import 'package:agapai/routing/routes.dart';

// Views
import 'package:agapai/ui/splash/widgets/splash_screen.dart';
import 'package:agapai/ui/login/widgets/login_screen.dart';
import 'package:agapai/ui/core/widgets/edge_swipe_back.dart';
import 'package:agapai/ui/landing_screen/widgets/landing_screen.dart';
import 'package:agapai/ui/forgot_password/widgets/forgot_password_screen.dart';
import 'package:agapai/ui/register/widgets/register_screen.dart';
import 'package:agapai/ui/verify/widgets/verify_email_screen.dart';
import 'package:agapai/ui/verify/widgets/check_mail_screen.dart';
import 'package:agapai/ui/forgot_password/widgets/reset_password_code_screen.dart';
import 'package:agapai/ui/forgot_password/widgets/reset_password_new_screen.dart';
import 'package:agapai/ui/forgot_password/widgets/reset_password_success_screen.dart';
import 'package:agapai/ui/home/widgets/home_tab_screen.dart';
import 'package:agapai/ui/session/widgets/sessions_tab_screen.dart';
import 'package:agapai/ui/explore/widgets/explore_tab_screen.dart';
import 'package:agapai/ui/explore/widgets/trending_sessions_page.dart';
import 'package:agapai/ui/explore/view_model/explore_view_model.dart';
import 'package:agapai/ui/explore/widgets/view_all_recommended_page.dart';
import 'package:agapai/ui/leaderboard/widgets/leaderboard_tab_screen.dart';
import 'package:agapai/ui/profile/widgets/profile_tab_screen.dart';
import 'package:agapai/ui/core/widgets/scaffold_with_nav.dart';
import 'package:agapai/ui/scan/widgets/scan_screen.dart';
import 'package:agapai/ui/scan/view_model/scan_view_model.dart';
import 'package:agapai/ui/session/widgets/selected_session_screen.dart';
import 'package:agapai/ui/explain/widgets/explain_screen.dart';
import 'package:agapai/ui/explain/view_model/explain_view_model.dart';
import 'package:agapai/ui/session_management/widgets/session_management_screen.dart';
import 'package:agapai/ui/session_management/widgets/session_create_screen.dart';
import 'package:agapai/ui/session_management/widgets/session_edit_screen.dart';
import 'package:agapai/ui/session_management/view_model/session_management_view_model.dart';
import 'package:agapai/ui/session_management/view_model/session_create_view_model.dart';
import 'package:agapai/ui/session_management/view_model/session_edit_view_model.dart';
import 'package:agapai/ui/legal/widgets/terms_of_service_screen.dart';
import 'package:agapai/ui/legal/widgets/privacy_policy_screen.dart';
import 'package:agapai/ui/category/widgets/category_details_screen.dart';
import 'package:agapai/ui/category/view_model/category_view_model.dart';
import 'package:agapai/ui/notifications/widgets/notifications_screen.dart';
import 'package:agapai/ui/profile/widgets/public_profile_screen.dart';
import 'package:agapai/ui/profile/widgets/activity_log_screen.dart';

// ViewModels
import 'package:agapai/ui/landing_screen/view_model/landing_view_model.dart';
import 'package:agapai/ui/forgot_password/view_model/forgot_password_view_model.dart';
import 'package:agapai/ui/login/view_model/login_view_model.dart';
import 'package:agapai/ui/register/view_model/register_view_model.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';
import 'package:agapai/ui/leaderboard/view_model/leaderboard_view_model.dart';
import 'package:agapai/ui/session/view_model/session_view_model.dart';
import 'package:agapai/ui/verify/view_model/verify_view_model.dart';
import 'package:agapai/ui/verify/view_model/check_mail_view_model.dart';
import 'package:agapai/ui/forgot_password/view_model/reset_password_code_view_model.dart';
import 'package:agapai/ui/forgot_password/view_model/reset_password_new_view_model.dart';
import 'package:agapai/ui/forgot_password/view_model/reset_password_success_view_model.dart';
import 'package:agapai/ui/profile/view_model/profile_tab_view_model.dart';

//Service
import 'package:agapai/services/scan_data_service.dart';

export 'package:agapai/routing/routes.dart' show rootNavigatorKey;

final goRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  navigatorKey: rootNavigatorKey,
  // Handle errors when GoRouter can't find a route (e.g., custom scheme deep links)
  errorBuilder: (context, state) {
    debugPrint('[Router] Error handling route: ${state.uri}');
    // If it's a custom scheme (like agapai://), ignore and go to splash
    // The DeepLinkHandler will handle the actual navigation
    if (state.uri.scheme == 'agapai') {
      debugPrint('[Router] Ignoring custom scheme, DeepLinkHandler will process it');
      return const SplashScreen();
    }
    // For other errors, show error screen or redirect to home
    debugPrint('[Router] Unknown route error, redirecting to splash');
    return const SplashScreen();
  },
  // Disable automatic deep link handling - we handle it manually in DeepLinkHandler
  // This prevents GoRouter from trying to navigate to "agapai://session/21" as a route
  redirect: (context, state) {
    // Block any non-HTTP(S) schemes from being processed as routes
    // BUT only if we're trying to navigate TO that scheme, not FROM it
    final currentLocation = state.matchedLocation;
    
    // If the current matched location is already a valid route (starts with /), allow it
    if (currentLocation.startsWith('/')) {
      // This is a normal route, proceed with auth checks
    } else if (state.uri.scheme != 'http' && state.uri.scheme != 'https' && state.uri.scheme != 'file' && state.uri.scheme != '') {
      debugPrint('[Router] Blocking non-HTTP scheme: ${state.uri.scheme}, redirecting to splash');
      // Return splash to prevent error, deep link handler will navigate properly
      return AppRoutes.splash;
    }
    
    final authService = AuthService();
    final isLoggedIn = authService.isAuthenticated;
    final isGoingToAuth = currentLocation == AppRoutes.landing ||
        currentLocation == AppRoutes.login ||
        currentLocation == AppRoutes.register ||
        currentLocation == AppRoutes.forgotPassword ||
        currentLocation == AppRoutes.resetPasswordCode ||
        currentLocation == AppRoutes.verifyEmail ||
        currentLocation == AppRoutes.checkMail;

    // Check if navigating to a session detail (deep link)
    final isSessionDeepLink = currentLocation.startsWith('/session/');

    // Allow password reset flow screens even when authenticated (special case for password reset flow)
    final isPasswordResetFlow =
        currentLocation == AppRoutes.resetPasswordNew ||
            currentLocation == AppRoutes.resetPasswordSuccess;

    // Allow splash screen to always load
    if (currentLocation == AppRoutes.splash) {
      return null;
    }

    // If user is logged in and trying to access auth screens, redirect to home
    // Exception: allow password reset flow screens
    if (isLoggedIn && isGoingToAuth && !isPasswordResetFlow) {
      return AppRoutes.home;
    }

    // If user is not logged in and trying to access protected screens, redirect to landing
    // NO EXCEPTION: Session deep links now REQUIRE authentication
    if (!isLoggedIn && !isGoingToAuth) {
      // If trying to access a session via deep link, save it for post-login redirect
      if (isSessionDeepLink) {
        debugPrint('[Router] User not authenticated - saving pending deep link: $currentLocation');
        // Save the pending deep link (async, but don't wait)
        PendingDeepLinkService.savePendingDeepLink(currentLocation).then((_) {
          debugPrint('[Router] Pending deep link saved successfully');
        });
      } else {
        debugPrint('[Router] Redirecting to landing - not logged in');
      }
      return AppRoutes.landing;
    }

    // No redirect needed
    return null;
  },
  routes: [
    // Splash Screen
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    // Auth
    GoRoute(
      path: AppRoutes.landing,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => LandingViewModel(),
        child: const EdgeSwipeBack(child: LandingScreen()),
      ),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => LoginViewModel(AuthService()),
        child: const EdgeSwipeBack(child: LoginScreen()),
      ),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => ForgotPasswordViewModel(authService: AuthService()),
        child: const EdgeSwipeBack(child: ForgotPasswordScreen()),
      ),
    ),
    GoRoute(
      path: AppRoutes.resetPasswordCode,
      builder: (context, state) {
        final email = state.extra is String ? state.extra as String : '';
        return ChangeNotifierProvider(
          create: (_) =>
              ResetPasswordCodeViewModel(auth: AuthService(), email: email),
          child: const EdgeSwipeBack(child: ResetPasswordCodeScreen()),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.resetPasswordNew,
      builder: (context, state) {
        return ChangeNotifierProvider(
          create: (_) => ResetPasswordNewViewModel(authService: AuthService()),
          child: const EdgeSwipeBack(child: ResetPasswordNewScreen()),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.resetPasswordSuccess,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => ResetPasswordSuccessViewModel(),
        child: const EdgeSwipeBack(child: ResetPasswordSuccessScreen()),
      ),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => LoginViewModel(AuthService()),
        child: const EdgeSwipeBack(child: LoginScreen()),
      ),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => RegisterViewModel(AuthService()),
        child: const EdgeSwipeBack(child: RegisterScreen()),
      ),
    ),
    GoRoute(
      path: AppRoutes.verifyEmail,
      builder: (context, state) {
        final email = (state.extra is String) ? state.extra as String : '';
        return ChangeNotifierProvider(
          create: (_) => VerifyViewModel(email: email, auth: AuthService()),
          child: const EdgeSwipeBack(child: VerifyEmailScreen()),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.checkMail,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => CheckMailViewModel(),
        child: const EdgeSwipeBack(child: CheckMailScreen()),
      ),
    ),

    // Home with bottom tabs
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ExploreTabViewModel()),
        ],
        child: ScaffoldWithNestedNavigation(
          navigationShell: navigationShell,
        ),
      ),
      branches: [
        // Home
        StatefulShellBranch(
          navigatorKey: shellNavigatorHomeKey,
          routes: [
            GoRoute(
              path: AppRoutes.home,
              pageBuilder: (context, state) => NoTransitionPage(
                child: ChangeNotifierProvider(
                  create: (_) => HomeTabViewModel(AuthService()),
                  child: const HomeTabScreen(),
                ),
              ),
              routes: [
                // Category details as a sub-route of home
                GoRoute(
                  path: 'category/:categoryId',
                  builder: (context, state) {
                    final categoryId = state.pathParameters['categoryId'] ?? '';
                    final categoryName = Uri.decodeComponent(
                        state.uri.queryParameters['name'] ?? '');
                    return ChangeNotifierProvider(
                      create: (_) =>
                          CategoryViewModel(categoryId, categoryName),
                      child: CategoryDetailsScreen(
                        categoryId: categoryId,
                        categoryName: categoryName,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        // Sessions
        StatefulShellBranch(
          navigatorKey: shellNavigatorEventsKey,
          routes: [
            GoRoute(
              path: '/sessions',
              pageBuilder: (context, state) => NoTransitionPage(
                child: ChangeNotifierProvider(
                  create: (_) => SessionsTabViewModel(),
                  child: const SessionsTabScreen(),
                ),
              ),
            ),
          ],
        ),
        // Explore
        StatefulShellBranch(
          navigatorKey: shellNavigatorOrgsKey,
          routes: [
            GoRoute(
              path: '/explore',
              pageBuilder: (context, state) => NoTransitionPage(
                child: ChangeNotifierProvider(
                  create: (context) {
                    final exploreTabVm = Provider.of<ExploreTabViewModel>(
                        context,
                        listen: false);
                    return ExploreViewModel(exploreTabVm);
                  },
                  child: const ExploreTabScreen(),
                ),
              ),
              routes: [
                // Trending sessions page as a sub-route of explore
                GoRoute(
                  path: 'trending',
                  pageBuilder: (context, state) => NoTransitionPage(
                    child: const TrendingSessionsPage(),
                  ),
                ),
                // Recommended sessions page as a sub-route of explore
                GoRoute(
                  path: 'recommended',
                  pageBuilder: (context, state) => NoTransitionPage(
                    child: const ViewAllRecommendedPage(),
                  ),
                ),
              ],
            ),
          ],
        ),
        // Leaderboard
        StatefulShellBranch(
          navigatorKey: shellNavigatorLeaderboardKey,
          routes: [
            GoRoute(
              path: '/leaderboard',
              pageBuilder: (context, state) => NoTransitionPage(
                child: ChangeNotifierProvider(
                  create: (_) => LeaderboardViewModel(PointsService()),
                  child: const LeaderboardTabScreen(),
                ),
              ),
            ),
          ],
        ),
        // Profile
        StatefulShellBranch(
          navigatorKey: shellNavigatorProfileKey,
          routes: [
            GoRoute(
              path: '/profile',
              pageBuilder: (context, state) => NoTransitionPage(
                child: ChangeNotifierProvider(
                  create: (_) => ProfileTabViewModel(AuthService()),
                  child: const ProfileTabScreen(),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    // Standalone scan route (modal/page outside tabs)
    GoRoute(
      path: AppRoutes.scan,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => ScanViewModel(),
        child: const ScanScreen(),
      ),
    ),
    // Session Management routes
    GoRoute(
      path: AppRoutes.sessionManagement,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => SessionManagementViewModel(),
        child: const SessionManagementScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.sessionCreate,
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => SessionCreateViewModel(),
        child: const SessionCreateScreen(),
      ),
    ),
    GoRoute(
      path: AppRoutes.sessionEdit,
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '0';
        return ChangeNotifierProvider(
          create: (_) => SessionEditViewModel(int.tryParse(id) ?? 0),
          child: const SessionEditScreen(),
        );
      },
    ),
    // Session detail
    GoRoute(
      path: AppRoutes.sessionDetail,
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '0';
        return SelectedSessionScreen(sessionId: id);
      },
    ),
    // Explain (Test My Understanding)
    GoRoute(
      path: AppRoutes.explain,
      builder: (context, state) {
        print('\n[Router] Building ExplainScreen route');
        print('[Router] Route path: ${AppRoutes.explain}');
        print('[Router] State extra: ${state.extra}');

        // Check if summary is available in service
        final scanDataService = ScanDataService();
        final _ = scanDataService.currentSummary; // Available for future use

        return ChangeNotifierProvider(
          create: (_) {
            print('[Router] Creating ExplainViewModel');
            return ExplainViewModel();
          },
          child: const ExplainScreen(),
        );
      },
    ),
    // Terms
    GoRoute(
      path: AppRoutes.terms,
      builder: (context, state) => const TermsOfServiceScreen(),
    ),
    // Privacy
    GoRoute(
      path: AppRoutes.privacy,
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    // Notifications
    GoRoute(
      path: '/notifications',
      builder: (context, state) {
        // Get the existing HomeTabViewModel instance if it exists
        try {
          final homeVM = Provider.of<HomeTabViewModel>(context, listen: false);
          return ChangeNotifierProvider.value(
            value: homeVM,
            child: const NotificationsScreen(),
          );
        } catch (e) {
          // If no HomeTabViewModel exists, create a new one
          return ChangeNotifierProvider(
            create: (_) => HomeTabViewModel(AuthService()),
            child: const NotificationsScreen(),
          );
        }
      },
    ),
    // Activity Log
    GoRoute(
      path: AppRoutes.activityLog,
      builder: (context, state) => const ActivityLogScreen(),
    ),
    // Creator public profile
    GoRoute(
      path: AppRoutes.creatorProfile,
      builder: (context, state) {
        final userId = state.pathParameters['userId'] ?? '';
        return PublicProfileScreen(userId: userId);
      },
    ),
  ],
);
