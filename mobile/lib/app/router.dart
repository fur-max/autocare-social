import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/auth_controller.dart';
import '../features/authentication/auth_screens.dart';
import '../features/authentication/legal_screens.dart';
import '../features/community/community_screen.dart';
import '../features/community/compose_screen.dart';
import '../features/community/post_detail_screen.dart';
import '../features/dashboard/home_screen.dart';
import '../features/garage/garage_screen.dart';
import '../features/garage/vehicle_detail_screen.dart';
import '../features/garage/vehicle_wizard_screen.dart';
import '../features/issue_matching/similar_screen.dart';
import '../features/maintenance/maintenance_detail_screen.dart';
import '../features/maintenance/maintenance_form_screen.dart';
import '../features/maintenance/maintenance_history_screen.dart';
import '../features/moderation/moderation_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/profile/profile_screens.dart';
import '../features/reminders/reminders_screen.dart';
import '../features/settings/settings_screens.dart';
import 'preferences.dart';
import 'shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

const _publicRoutes = {'/onboarding', '/login', '/register', '/forgot-password', '/legal/terms', '/legal/privacy'};

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider.select((s) => s.status), (_, __) => notifyListeners());
    ref.listen(preferencesProvider.select((p) => p.onboardingDone), (_, __) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final prefs = ref.read(preferencesProvider);
      final loc = state.matchedLocation;
      switch (auth.status) {
        case AuthStatus.loading:
          return loc == '/splash' ? null : '/splash';
        case AuthStatus.signedOut:
          if (_publicRoutes.contains(loc)) return null;
          return prefs.onboardingDone ? '/login' : '/onboarding';
        case AuthStatus.needsProfile:
          return loc == '/profile-setup' || loc.startsWith('/legal') ? null : '/profile-setup';
        case AuthStatus.signedIn:
          // Right after sign-up (register or profile setup) show the e-mail verification step.
          if ((loc == '/register' || loc == '/profile-setup') && !auth.emailVerified) return '/verify-email';
          if (loc == '/splash' || _publicRoutes.contains(loc) && !loc.startsWith('/legal') || loc == '/profile-setup') return '/home';
          return null;
      }
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/verify-email', builder: (_, __) => const VerifyEmailScreen()),
      GoRoute(path: '/profile-setup', builder: (_, __) => const ProfileSetupScreen()),
      GoRoute(path: '/legal/terms', builder: (_, __) => const LegalScreen(kind: LegalKind.terms)),
      GoRoute(path: '/legal/privacy', builder: (_, __) => const LegalScreen(kind: LegalKind.privacy)),

      // Full-screen flows above the tab bar.
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: '/vehicles/new', builder: (_, __) => const VehicleWizardScreen()),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: '/vehicles/:id/edit', builder: (_, s) => VehicleWizardScreen(editId: s.pathParameters['id'])),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/maintenance/new',
        builder: (_, s) => MaintenanceFormScreen(vehicleId: s.uri.queryParameters['vehicleId'], categoryId: s.uri.queryParameters['categoryId']),
      ),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: '/maintenance/:id', builder: (_, s) => MaintenanceDetailScreen(recordId: s.pathParameters['id']!)),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: '/maintenance/:id/edit', builder: (_, s) => MaintenanceFormScreen(editId: s.pathParameters['id'])),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: '/compose', builder: (_, s) => ComposeScreen(vehicleId: s.uri.queryParameters['vehicleId'])),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: '/moderation', builder: (_, __) => const ModerationScreen()),
      GoRoute(parentNavigatorKey: rootNavigatorKey, path: '/users/:uid', builder: (_, s) => PublicProfileScreen(uid: s.pathParameters['uid']!)),

      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, __) => const HomeScreen())]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/garage', builder: (_, __) => const GarageScreen(), routes: [
              GoRoute(path: ':id', builder: (_, s) => VehicleDetailScreen(vehicleId: s.pathParameters['id']!), routes: [
                GoRoute(path: 'maintenance', builder: (_, s) => MaintenanceHistoryScreen(vehicleId: s.pathParameters['id']!)),
                GoRoute(path: 'reminders', builder: (_, s) => RemindersScreen(vehicleId: s.pathParameters['id']!)),
              ]),
            ]),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/community', builder: (_, __) => const CommunityScreen(), routes: [
              GoRoute(path: 'posts/:id', builder: (_, s) => PostDetailScreen(postId: s.pathParameters['id']!), routes: [
                GoRoute(path: 'similar', builder: (_, s) => SimilarScreen(postId: s.pathParameters['id']!)),
              ]),
            ]),
          ]),
          StatefulShellBranch(routes: [GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen())]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen(), routes: [
              GoRoute(path: 'edit', builder: (_, __) => const EditProfileScreen()),
              GoRoute(path: 'saved', builder: (_, __) => const CommunityScreen(initialScope: 'saved', standalone: true)),
              GoRoute(path: 'posts', builder: (_, __) => const CommunityScreen(initialScope: 'mine', standalone: true)),
              GoRoute(path: 'settings', builder: (_, __) => const SettingsScreen(), routes: [
                GoRoute(path: 'notifications', builder: (_, __) => const NotificationPrefsScreen()),
                GoRoute(path: 'privacy', builder: (_, __) => const PrivacySettingsScreen()),
                GoRoute(path: 'password', builder: (_, __) => const ChangePasswordScreen()),
                GoRoute(path: 'delete', builder: (_, __) => const DeleteAccountScreen()),
                GoRoute(path: 'help', builder: (_, __) => const HelpScreen()),
                GoRoute(path: 'about', builder: (_, __) => const AboutScreen()),
              ]),
            ]),
          ]),
        ],
      ),
    ],
  );
});
