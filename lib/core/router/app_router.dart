import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/application/presentation/application_screen.dart';
import '../../features/apply/presentation/apply_screen.dart';
import '../../features/auth/presentation/language_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/pending_approval_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/update_required_screen.dart';
import '../../features/auth/state/auth_controller.dart';
import '../../features/browse/presentation/browse_screen.dart';
import '../../features/browse/presentation/candidate_detail_screen.dart';
import '../../features/clients/presentation/reopen_requests_screen.dart';
import '../../features/client_profile/presentation/walk_in_wizard_screen.dart';
import '../../features/clients/presentation/client_create_screen.dart';
import '../../features/clients/presentation/client_detail_screen.dart';
import '../../features/clients/presentation/client_list_screen.dart';
import '../../features/clients/presentation/requirements_screen.dart';
import '../../features/packages/presentation/package_payment_screen.dart';
import '../../features/client_profile/presentation/verification_payment_screen.dart';
import '../../features/commission/presentation/commission_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/guide/presentation/guide_screen.dart';
import '../../features/interests/presentation/interests_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/packages/presentation/packages_screen.dart';
import '../../features/verify/presentation/verify_queue_screen.dart';
import '../../features/payment_accounts/presentation/payment_accounts_screen.dart';
import '../../features/performance/presentation/performance_screen.dart';
import '../../features/training/presentation/training_guide_screen.dart';
import '../../features/training/presentation/training_quiz_screen.dart';
import '../../features/referral/presentation/referral_screen.dart';
import '../../shared/widgets/app_shell.dart';
import '../state/locale_controller.dart';

// A tiny ChangeNotifier bridge so GoRouter's redirect re-evaluates whenever
// auth or locale state changes, without recreating the router (which would
// lose the navigation stack) on every rebuild.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider, (_, _) => notifyListeners());
    ref.listen(localeControllerProvider, (_, _) => notifyListeners());
  }
}

// Lets a push tap (a plain Firebase callback, no BuildContext) navigate.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final locale = ref.read(localeControllerProvider);
      final auth = ref.read(authControllerProvider);
      final path = state.matchedLocation;

      if (path == '/') return null; // splash decides the first hop itself
      // A forced update blocks regardless of locale/auth state — it must
      // never bounce to /language or /login once SplashScreen has routed
      // here.
      if (path == '/update-required') return null;

      if (locale == null) return '/language';

      // '/apply' works for anyone, signed in or not — it's a distinct
      // public flow (become a counselor), not an auth screen — so it's
      // excluded from both checks below rather than folded into
      // guestOnlyRoutes (which would bounce an already-authenticated
      // counselor away from it for no reason).
      if (path == '/apply') return null;

      const guestOnlyRoutes = ['/language', '/login', '/forgot-password'];
      final isGuestOnlyRoute = guestOnlyRoutes.contains(path);

      if (auth.status == AuthStatus.checking) return null;

      if (auth.status == AuthStatus.unauthenticated && !isGuestOnlyRoute) {
        return '/login';
      }

      if (auth.status == AuthStatus.authenticated && isGuestOnlyRoute) {
        return '/dashboard';
      }

      // A pending applicant is authenticated (has a valid token) but has no
      // 'matchmaker' role yet — every real screen below is behind
      // EnsureUserIsMatchmakerApi server-side anyway, so there is nowhere
      // else for them to be but this one waiting screen until they're
      // certified or they log out.
      if (auth.status == AuthStatus.pendingApplication && path != '/pending-approval') {
        return '/pending-approval';
      }
      if (auth.status != AuthStatus.pendingApplication && path == '/pending-approval') {
        return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: '/update-required',
        builder: (context, state) => UpdateRequiredScreen(updateUrl: state.extra as String?),
      ),
      GoRoute(path: '/language', builder: (context, state) => const LanguageScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
      GoRoute(path: '/apply', builder: (context, state) => const ApplyScreen()),
      GoRoute(path: '/pending-approval', builder: (context, state) => const PendingApprovalScreen()),

      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
          GoRoute(path: '/clients', builder: (context, state) => const ClientListScreen()),
          GoRoute(
            path: '/browse',
            builder: (context, state) => BrowseScreen(
              forLeadId: state.uri.queryParameters['forLeadId'] != null ? int.parse(state.uri.queryParameters['forLeadId']!) : null,
              forBatchId: state.uri.queryParameters['forBatchId'] != null ? int.parse(state.uri.queryParameters['forBatchId']!) : null,
            ),
          ),
          GoRoute(path: '/interests', builder: (context, state) => const InterestsScreen()),
          GoRoute(path: '/more', builder: (context, state) => const MoreScreen()),
        ],
      ),

      // The candidate-picker use of BrowseScreen (forLeadId/forBatchId set)
      // is pushed from ClientDetailScreen, which lives outside the shell
      // above — pushing the shell's own '/browse' route from outside it
      // creates two Pages with the same GoRouter key and crashes with
      // "'!keyReservation.contains(key)': is not true" the moment it's
      // reached (e.g. Shortlist tab's "Add to Shortlist" button). A
      // separate top-level route sidesteps that entirely, and BrowseScreen
      // already renders its own AppBar+back-button in this "pick mode"
      // rather than the shared bottom-nav chrome, so nothing else changes.
      GoRoute(
        path: '/browse-pick',
        builder: (context, state) => BrowseScreen(
          forLeadId: state.uri.queryParameters['forLeadId'] != null ? int.parse(state.uri.queryParameters['forLeadId']!) : null,
          forBatchId: state.uri.queryParameters['forBatchId'] != null ? int.parse(state.uri.queryParameters['forBatchId']!) : null,
        ),
      ),

      GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
      GoRoute(path: '/guide', builder: (context, state) => const GuideScreen()),
      GoRoute(path: '/training-guide', builder: (context, state) => const TrainingGuideScreen()),
      GoRoute(path: '/training-quiz', builder: (context, state) => const TrainingQuizScreen()),
      GoRoute(path: '/payment-accounts', builder: (context, state) => const PaymentAccountsScreen()),
      GoRoute(path: '/packages', builder: (context, state) => const PackagesScreen()),

      GoRoute(path: '/clients/new', builder: (context, state) => ClientCreateScreen(forProfile: state.uri.queryParameters['profile'] == '1')),
      GoRoute(path: '/reopen-requests', builder: (context, state) => const ReopenRequestsScreen()),
      GoRoute(path: '/verify-queue', builder: (context, state) => const VerifyQueueScreen()),
      GoRoute(
        path: '/clients/:id',
        builder: (context, state) => ClientDetailScreen(leadId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/clients/:id/profile',
        builder: (context, state) => WalkInWizardScreen(leadId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/clients/:id/package-payment',
        builder: (context, state) => PackagePaymentScreen(leadId: int.parse(state.pathParameters['id']!)),
      ),
      // Verification payment moved to customer service (28 Nov 2026). Customer
      // service staff (CSR) use this same app and upload the client's fee
      // receipt here (20 Dec 2026); plain counselors never see the button.
      GoRoute(
        path: '/clients/:id/verification-payment',
        builder: (context, state) => VerificationPaymentScreen(leadId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/clients/:id/requirements',
        builder: (context, state) => RequirementsScreen(leadId: int.parse(state.pathParameters['id']!)),
      ),

      GoRoute(
        path: '/browse/:id',
        builder: (context, state) => CandidateDetailScreen(
          profileId: int.parse(state.pathParameters['id']!),
          forLeadId: state.uri.queryParameters['forLeadId'] != null ? int.parse(state.uri.queryParameters['forLeadId']!) : null,
        ),
      ),

      GoRoute(path: '/commission', builder: (context, state) => const CommissionScreen()),
      GoRoute(path: '/performance', builder: (context, state) => const PerformanceScreen()),
      GoRoute(path: '/referral', builder: (context, state) => const ReferralScreen()),
      GoRoute(path: '/application', builder: (context, state) => const ApplicationScreen()),
    ],
  );
});
