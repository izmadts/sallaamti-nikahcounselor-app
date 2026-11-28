import 'package:flutter/material.dart';

import '../../core/theme/matchmaker_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'verification_status.dart';

// "Rishte ka safar" (owner-approved plan, 28 Nov 2026) — the client's whole
// journey as one road of six stops at the top of their page: done stops are
// green ticks, the current one glows, the rest wait. Computed purely from
// the client payload the page already has; nothing new is stored.
class JourneyRoad extends StatelessWidget {
  final Map<String, dynamic> client;
  const JourneyRoad({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final requirement = client['requirement'] as Map?;
    final batches = (client['proposal_batches'] as List?) ?? const [];

    final steps = <(String, IconData, bool)>[
      (l10n.roadAdded, Icons.person_add_alt_1_rounded, true),
      (l10n.roadRegistered, Icons.app_registration_rounded, client['is_converted'] == true),
      (l10n.roadVerified, Icons.verified_rounded, VerificationState.of(client).canWork),
      (l10n.roadPreferences, Icons.checklist_rounded, ((requirement?['items'] as List?)?.isNotEmpty ?? false)),
      (l10n.roadPackage, Icons.workspace_premium_rounded, client['nikah_package_id'] != null),
      (
        l10n.roadSent,
        Icons.send_rounded,
        batches.any((b) => const ['sent', 'partially_responded', 'completed'].contains((b as Map)['status'])),
      ),
    ];
    final current = steps.indexWhere((s) => !s.$3);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(l10n.roadTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < steps.length; i++)
                Expanded(child: _Stop(label: steps[i].$1, icon: steps[i].$2, done: steps[i].$3, isCurrent: i == current, isFirst: i == 0, isLast: i == steps.length - 1)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool done;
  final bool isCurrent;
  final bool isFirst;
  final bool isLast;
  const _Stop({required this.label, required this.icon, required this.done, required this.isCurrent, required this.isFirst, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final color = done ? Colors.green.shade600 : (isCurrent ? MatchmakerTheme.plum : Colors.grey.shade400);
    final line = Colors.grey.shade300;

    return Column(
      children: [
        SizedBox(
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  Expanded(child: Container(height: 4, color: isFirst ? Colors.transparent : line)),
                  Expanded(child: Container(height: 4, color: isLast ? Colors.transparent : line)),
                ],
              ),
              Container(
                width: isCurrent ? 40 : 34,
                height: isCurrent ? 40 : 34,
                decoration: BoxDecoration(
                  color: done || isCurrent ? color : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 3),
                  boxShadow: isCurrent ? [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 10, spreadRadius: 2)] : null,
                ),
                child: Icon(done ? Icons.check_rounded : icon, size: 18, color: done || isCurrent ? Colors.white : color),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(fontSize: 11.5, height: 1.15, fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500, color: isCurrent ? MatchmakerTheme.plum : Colors.grey.shade800),
        ),
      ],
    );
  }
}
