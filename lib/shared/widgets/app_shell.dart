import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/matchmaker_theme.dart';
import '../../features/auth/state/auth_controller.dart';
import '../../l10n/generated/app_localizations.dart';

// Bottom-nav shell — 4 items (owner-approved plan, 28 Nov 2026): Today's
// work, My clients, Matches (Browse with Interests one tap away), and
// Help & more (help, customer service, Commission, Performance, Referral,
// Certification, Logout). Fewer, bigger choices for low-literacy users.
//
// Trainee-access addendum (15/16 Nov 2026) still applies: below the
// Assessed stage Browse is locked, so the Matches tab opens Interests
// (always allowed) instead of Browse.
class AppShell extends ConsumerWidget {
  final Widget child;
  final String location;

  const AppShell({super.key, required this.child, required this.location});

  int _indexFor(String location) {
    if (location.startsWith('/clients')) return 1;
    if (location.startsWith('/browse') || location.startsWith('/interests')) return 2;
    if (location.startsWith('/more') ||
        location.startsWith('/commission') ||
        location.startsWith('/performance') ||
        location.startsWith('/referral') ||
        location.startsWith('/application')) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final index = _indexFor(location);
    final user = ref.watch(authControllerProvider).user;
    final browseUnlocked = user == null || user.hasFeature('browse');

    return Scaffold(
      body: child,
      // Scaffold insets bottomNavigationBar from the system nav bar
      // automatically — unlike a fixed footer living directly in `body`
      // (see walk_in_wizard_screen.dart's own SafeArea fix), this slot is
      // always safe from being covered by it.
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 72,
            backgroundColor: Colors.white,
            indicatorColor: MatchmakerTheme.plum.withValues(alpha: 0.14),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontSize: 13,
                fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
                color: states.contains(WidgetState.selected) ? MatchmakerTheme.plum : Colors.grey.shade600,
              ),
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
                color: states.contains(WidgetState.selected) ? MatchmakerTheme.plum : Colors.grey.shade500,
                size: 27,
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: index,
            elevation: 0,
            onDestinationSelected: (i) {
              switch (i) {
                case 0:
                  context.go('/dashboard');
                  break;
                case 1:
                  context.go('/clients');
                  break;
                case 2:
                  context.go(browseUnlocked ? '/browse' : '/interests');
                  break;
                case 3:
                  context.go('/more');
                  break;
              }
            },
            destinations: [
              NavigationDestination(icon: const Icon(Icons.today_outlined), selectedIcon: const Icon(Icons.today_rounded), label: l10n.navToday),
              NavigationDestination(icon: const Icon(Icons.people_outline), selectedIcon: const Icon(Icons.people_rounded), label: l10n.navClients),
              NavigationDestination(icon: const Icon(Icons.favorite_border_rounded), selectedIcon: const Icon(Icons.favorite_rounded), label: l10n.navMatches),
              NavigationDestination(icon: const Icon(Icons.support_agent_outlined), selectedIcon: const Icon(Icons.support_agent_rounded), label: l10n.navHelpMore),
            ],
          ),
        ),
      ),
    );
  }
}
