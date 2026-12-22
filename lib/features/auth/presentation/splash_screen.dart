import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/push/push_notification_service.dart';
import '../../../core/state/locale_controller.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../core/update/app_version_checker.dart';
import '../../../core/update/play_in_app_update.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../state/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decideRoute();
  }

  // Awaits both restores explicitly instead of reacting to build-time
  // provider snapshots — the previous version read `locale` via ref.watch()
  // on the very first frame, before the async secure-storage read behind it
  // had any chance to finish, so it reliably looked null and sent every
  // app open (not just first install) to the language picker.
  Future<void> _decideRoute() async {
    // Checked before anything else, logged in or not — the provider itself
    // fails open on any error, so a check that can't complete just falls
    // through to the normal locale/auth flow instead of blocking forever.
    final updateStatus = await ref.read(appUpdateProvider.future);
    if (!mounted) return;

    if (updateStatus.updateRequired) {
      context.go('/update-required', extra: updateStatus.updateUrl);
      return;
    }

    final locale = await ref.read(localeControllerProvider.notifier).ensureRestored();
    if (!mounted) return;

    if (locale == null) {
      context.go('/language');
      return;
    }

    // A newer version on Play: download it in the background (once per launch).
    final l10n = AppLocalizations.of(context)!;
    PlayInAppUpdate.offerFlexible(readyMessage: l10n.inAppUpdateReady, installLabel: l10n.inAppUpdateInstall);

    final auth = await ref.read(authControllerProvider.notifier).ensureRestored();
    if (!mounted) return;

    if (auth.status == AuthStatus.authenticated) {
      final pushRoute = await initialPushRoute();
      if (!mounted) return;
      context.go('/dashboard');
      if (pushRoute != null) context.push(pushRoute);
    } else if (auth.status == AuthStatus.pendingApplication) {
      context.go('/pending-approval');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MatchmakerTheme.plumDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Semantics(
              label: 'Sallaamti Nikah Counselor',
              child: Image.asset('assets/icon.png', width: 200),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
