import 'package:agapai/data/services/auth_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:agapai/routing/routes.dart';

// Views
import 'package:agapai/ui/login/widgets/login_screen.dart';
import 'package:agapai/ui/register/widgets/register_screen.dart';
import 'package:agapai/ui/verify/widgets/verify_email_screen.dart';
import 'package:agapai/ui/verify/view_model/verify_view_model.dart';
import 'package:agapai/ui/verify/widgets/check_mail_screen.dart';
import 'package:agapai/ui/verify/view_model/check_mail_view_model.dart';
import 'package:agapai/ui/home/widgets/home_tab_screen.dart';
import 'package:agapai/ui/home/widgets/sessions_tab_screen.dart';
import 'package:agapai/ui/home/widgets/explore_tab_screen.dart';
import 'package:agapai/ui/home/widgets/profile_tab_screen.dart';
import 'package:agapai/ui/core/widgets/scaffold_with_nav.dart';

// ViewModels
import 'package:agapai/ui/login/view_model/login_view_model.dart';
import 'package:agapai/ui/register/view_model/register_view_model.dart';
import 'package:agapai/ui/home/view_model/home_view_models.dart';

export 'package:agapai/routing/routes.dart' show rootNavigatorKey;

final goRouter = GoRouter(
	initialLocation: AppRoutes.login,
	navigatorKey: rootNavigatorKey,
	routes: [
		// Auth
		GoRoute(
			path: AppRoutes.login,
			builder: (context, state) => ChangeNotifierProvider(
				create: (_) => LoginViewModel(AuthService()),
				child: const LoginScreen(),
			),
		),
		GoRoute(
			path: AppRoutes.register,
			builder: (context, state) => ChangeNotifierProvider(
				create: (_) => RegisterViewModel(AuthService()),
				child: const RegisterScreen(),
			),
		),
		GoRoute(
			path: AppRoutes.verifyEmail,
			builder: (context, state) {
				final email = (state.extra is String) ? state.extra as String : '';
				return ChangeNotifierProvider(
					create: (_) => VerifyViewModel(email: email, auth: AuthService()),
					child: const VerifyEmailScreen(),
				);
			},
		),
			GoRoute(
				path: AppRoutes.checkMail,
				builder: (context, state) => ChangeNotifierProvider(
					create: (_) => CheckMailViewModel(),
					child: const CheckMailScreen(),
				),
			),

		// Home with bottom tabs
		StatefulShellRoute.indexedStack(
			builder: (context, state, navigationShell) => ScaffoldWithNestedNavigation(
				navigationShell: navigationShell,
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
									create: (_) => HomeTabViewModel(),
									child: const HomeTabScreen(),
								),
							),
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
				    create: (_) => ExploreTabViewModel(),
				    child: const ExploreTabScreen(),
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
									create: (_) => ProfileTabViewModel(),
									child: const ProfileTabScreen(),
								),
							),
						),
					],
				),
			],
		),
	],
);

