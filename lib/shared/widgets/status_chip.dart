import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

// Filled, color-coded status pill — matches the project's standing
// "charming, filled-color UI, not flat/outline" convention.
class StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const StatusChip({super.key, required this.label, required this.color});

  // The owner's lead statuses, in order (21 Nov 2026; Contacted, No
  // WhatsApp, Not Interested and Wrong Number added 30 Nov 2026).
  // 'contacted' is shown as Follow-up; 'reached' is Contacted.
  static const leadStatuses = [
    'new', 'reached', 'contacted', 'no_whatsapp', 'account_registered',
    'pending_payment', 'verified', 'not_interested', 'number_not_valid', 'closed',
  ];

  // Display label only — the stored status value is never translated.
  static String leadStatusLabel(AppLocalizations l10n, String status) => switch (status) {
        'new' => l10n.leadStatusNew,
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

  factory StatusChip.forLeadStatus(String status, [AppLocalizations? l10n]) {
    final colors = {
      'new': Colors.blue,
      'reached': Colors.indigo,
      'contacted': Colors.amber,
      'no_whatsapp': Colors.purple,
      'not_interested': Colors.red,
      'number_not_valid': Colors.brown,
      'account_registered': Colors.cyan,
      'pending_payment': Colors.deepOrange,
      'verified': Colors.green,
      'closed': Colors.grey,
    };
    return StatusChip(label: l10n != null ? leadStatusLabel(l10n, status) : _humanize(status), color: colors[status] ?? Colors.grey);
  }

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
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color.withValues(alpha: 0.9), fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
