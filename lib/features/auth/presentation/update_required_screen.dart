import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/update/play_in_app_update.dart';

import '../../../core/theme/matchmaker_theme.dart';

// Reached only from SplashScreen, when appUpdateProvider says the installed
// build is below the admin-set minimum — no back button, no way to reach
// the rest of the app. Mirrors the member app's own UpdateRequiredScreen.
class UpdateRequiredScreen extends StatelessWidget {
  final String? updateUrl;
  const UpdateRequiredScreen({super.key, this.updateUrl});

  Future<void> _openStore(BuildContext context) async {
    // Play's own full-screen update first (installs without leaving the
    // app); the store page only when that isn't possible.
    if (await PlayInAppUpdate.startImmediate()) return;
    if (!context.mounted) return;
    if (updateUrl == null) return;
    final uri = Uri.tryParse(updateUrl!);
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the Play Store. Please update manually from there.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: MatchmakerTheme.plumDark,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('⬆️', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 24),
                  const Text(
                    'A New Version is Available',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Please update the Nikah Counselor app to keep using it. This version is no longer supported.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14, height: 1.4),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _openStore(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: MatchmakerTheme.plumDark,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Update Now', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
