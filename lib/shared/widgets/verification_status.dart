import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/support/representative_contact.dart';
import '../../l10n/generated/app_localizations.dart';

// A client's verification state as the backend reports it
// (App\Support\NcClientState::verificationState()). Counselors don't verify
// anyone themselves any more — customer service does — so this only tells
// the counselor whether they may work the client yet.
enum VerificationState {
  notRegistered,
  pending,
  rejected,
  verified;

  // An older backend sends nothing: fall back to what we can infer, so the
  // app never locks a client that the server would have allowed.
  static VerificationState of(Map<String, dynamic> client) {
    switch (client['verification_state'] as String?) {
      case 'not_registered':
        return VerificationState.notRegistered;
      case 'pending':
        return VerificationState.pending;
      case 'rejected':
        return VerificationState.rejected;
      case 'verified':
        return VerificationState.verified;
    }
    final converted = client['is_converted'] as bool? ?? client['nikah_profile_id'] != null;
    return converted ? VerificationState.verified : VerificationState.notRegistered;
  }

  bool get canWork => this == VerificationState.verified;

  Color get color => switch (this) {
        VerificationState.notRegistered => Colors.blueGrey,
        VerificationState.pending => Colors.orange.shade800,
        VerificationState.rejected => Colors.red.shade700,
        VerificationState.verified => Colors.green.shade700,
      };

  IconData get icon => switch (this) {
        VerificationState.notRegistered => Icons.person_add_alt_1,
        VerificationState.pending => Icons.hourglass_top_rounded,
        VerificationState.rejected => Icons.cancel_rounded,
        VerificationState.verified => Icons.verified_rounded,
      };

  String label(AppLocalizations l10n) => switch (this) {
        VerificationState.notRegistered => l10n.vsNotRegistered,
        VerificationState.pending => l10n.vsPending,
        VerificationState.rejected => l10n.vsRejected,
        VerificationState.verified => l10n.vsVerified,
      };
}

// Small coloured pill for list rows ("Verification baaqi", "Verified" …).
class VerificationChip extends StatelessWidget {
  final VerificationState state;
  const VerificationChip({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: state.color, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(state.icon, size: 13, color: Colors.white),
          const SizedBox(width: 4),
          Text(state.label(l10n), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// The big coloured card at the top of a client's page: what state they're
// in, what it means in plain words, and the one button that moves it on.
class VerificationBanner extends ConsumerWidget {
  final int leadId;
  final Map<String, dynamic> client;
  const VerificationBanner({super.key, required this.leadId, required this.client});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = VerificationState.of(client);
    final name = client['name'] as String? ?? '';
    final profileId = client['nikah_profile_id'] as int?;

    final (message, buttonLabel, buttonIcon, onPressed) = switch (state) {
      VerificationState.notRegistered => (
          l10n.vsNotRegisteredExplain,
          l10n.vsRegisterButton,
          Icons.app_registration_rounded,
          () => context.push('/clients/$leadId/profile'),
        ),
      VerificationState.pending => (
          l10n.vsPendingExplain,
          l10n.vsTellRepresentative,
          Icons.chat_rounded,
          () => contactRepresentative(context, ref, clientName: name, profileId: profileId),
        ),
      VerificationState.rejected => (
          l10n.vsRejectedExplain,
          l10n.vsTellRepresentative,
          Icons.chat_rounded,
          () => contactRepresentative(context, ref, clientName: name, profileId: profileId),
        ),
      VerificationState.verified => (l10n.vsVerifiedExplain, null, null, null),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: state.color.withValues(alpha: 0.1),
        border: Border.all(color: state.color, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 22, backgroundColor: state.color, child: Icon(state.icon, color: Colors.white)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(state.label(l10n), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: state.color)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(message, style: const TextStyle(fontSize: 15, height: 1.4)),
          if (buttonLabel != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: state == VerificationState.notRegistered ? state.color : Colors.green.shade700,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                icon: Icon(buttonIcon),
                label: Text(buttonLabel),
                onPressed: onPressed,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Replaces Shortlist/Proposals while a client isn't verified yet — the
// counselor must not work them until customer service has verified them.
class LockedUntilVerified extends StatelessWidget {
  final int leadId;
  final Map<String, dynamic> client;
  final Widget child;
  const LockedUntilVerified({super.key, required this.leadId, required this.client, required this.child});

  @override
  Widget build(BuildContext context) {
    final state = VerificationState.of(client);
    if (state.canWork) return child;

    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 12),
        Icon(Icons.lock_rounded, size: 64, color: state.color),
        const SizedBox(height: 12),
        Text(
          l10n.vsLockedTitle,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: state.color),
        ),
        const SizedBox(height: 8),
        Text(l10n.vsLockedExplain, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 20),
        VerificationBanner(leadId: leadId, client: client),
      ],
    );
  }
}
