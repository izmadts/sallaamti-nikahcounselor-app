import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

// Filled, color-coded status pill — matches the project's standing
// "charming, filled-color UI, not flat/outline" convention.
class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;

  const StatusChip({super.key, required this.label, required this.color, this.filled = false});

  // The owner's lead statuses, in order (21 Nov 2026; Contacted, No
  // WhatsApp added 30 Nov 2026). 'contacted' is shown as Follow-up;
  // 'reached' is Contacted. Not Interested and Wrong Number were removed on
  // 29 Dec 2026 (Closed + a reason); old leads may still show their label.
  static const leadStatuses = [
    'new', 'reached', 'contacted', 'no_whatsapp', 'account_registered',
    'pending_payment', 'verified', 'closed',
  ];

  // The filter chips on My Clients: Late right after New (owner, 29 Dec
  // 2026: a lead is New for 24 hours, then Late until someone calls).
  // 'late' is never a status to save.
  static const filterStatuses = [
    'new', 'late', 'reached', 'contacted', 'no_whatsapp', 'account_registered',
    'pending_payment', 'verified', 'closed',
  ];

  // The status to show for a client: 'late' when the server says so.
  static String shownStatus(Map<String, dynamic> client) =>
      client['is_late'] == true ? 'late' : (client['status'] as String? ?? 'new');

  // Display label only — the stored status value is never translated.
  static String leadStatusLabel(AppLocalizations l10n, String status) => switch (status) {
        'new' => l10n.leadStatusNew,
        'late' => l10n.leadStatusLate,
        'reached' => l10n.leadStatusReached,
        'contacted' => l10n.leadStatusContacted,
        'no_whatsapp' => l10n.leadStatusNoWhatsapp,
        'not_interested' => l10n.leadStatusNotInterested,
        'number_not_valid' => l10n.leadStatusWrongNumber,
        'account_registered' => l10n.leadStatusAccountCreated,
        'pending_payment' => l10n.leadStatusPaymentPending,
        'verified' => l10n.leadStatusVerified,
        'closed' => l10n.leadStatusClosed,
        _ => _humanize(status),
      };

  // One colour per lead status (owner, 24 Dec 2026: the whole client card
  // takes this colour, so a counselor tells statuses apart at a glance).
  static const _leadColors = <String, Color>{
    'new': Colors.blue,
    'late': Color(0xFFDC2626),
    'reached': Colors.indigo,
    'contacted': Color(0xFFF59E0B),
    'no_whatsapp': Colors.purple,
    'not_interested': Colors.red,
    'number_not_valid': Colors.brown,
    'account_registered': Colors.cyan,
    'pending_payment': Colors.deepOrange,
    'verified': Colors.green,
    'closed': Colors.grey,
  };

  static Color leadStatusColor(String? status) => _leadColors[status] ?? Colors.grey;

  // Closed / Not Interested / Wrong Number / Verified: no next call needed
  // (same as Lead::NO_FOLLOW_UP_STATUSES on the server).
  static const noFollowUpStatuses = ['verified', 'not_interested', 'number_not_valid', 'closed'];

  factory StatusChip.forLeadStatus(String status, [AppLocalizations? l10n]) {
    return StatusChip(label: l10n != null ? leadStatusLabel(l10n, status) : _humanize(status), color: leadStatusColor(status));
  }

  // Solid pill with white text, for the coloured client cards.
  factory StatusChip.filledLeadStatus(String status, AppLocalizations l10n) =>
      StatusChip(label: leadStatusLabel(l10n, status), color: leadStatusColor(status), filled: true);

  factory StatusChip.forCommissionStatus(String status) {
    final colors = {
      'pending': Colors.amber,
      'approved': Colors.blue,
      'paid': Colors.green,
    };
    return StatusChip(label: _humanize(status), color: colors[status] ?? Colors.grey);
  }

  static String _humanize(String value) {
    final spaced = value.replaceAll('_', ' ');
    return spaced[0].toUpperCase() + spaced.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: filled ? Colors.white : color.withValues(alpha: 0.9), fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
