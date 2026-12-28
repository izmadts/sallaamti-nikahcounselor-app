import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

// Owner, 29 Dec 2026: a counselor / customer service sees the same facts
// about a lead as the admin's lead list (server: Lead::factsPayload, the
// 'facts' key; older backends send none and this shows nothing): fee due /
// sent, who it is for, city, source, when / by whom it was made, how far
// matchmaking got and the last note. Information only.
class LeadFacts extends StatelessWidget {
  final Map<String, dynamic> client;
  final bool full;
  const LeadFacts({super.key, required this.client, this.full = false});

  static String _date(String? iso) {
    final d = iso == null ? null : DateTime.tryParse(iso)?.toLocal();
    if (d == null) return '';
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final f = client['facts'];
    if (f is! Map) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final facts = Map<String, dynamic>.from(f);
    final profile = facts['profile'] is Map ? Map<String, dynamic>.from(facts['profile'] as Map) : null;

    final chips = <Widget>[
      if (profile == null) _chip(l10n.factsNoProfile, Colors.grey.shade200, Colors.grey.shade800),
      if (profile?['deleted'] == true) _chip(l10n.factsProfileDeleted, Colors.grey.shade200, Colors.grey.shade700),
      if (profile?['fee_due'] == true) _chip('💵 ${l10n.factsFeeDue}', const Color(0xFFFFEDD5), const Color(0xFF9A3412)),
      if (profile?['fee_sent'] == true) _chip('💵 ${l10n.factsFeeSent}', const Color(0xFFE0E7FF), const Color(0xFF3730A3)),
      if (facts['fee_hint'] == 'today') _chip('💵 Aaj fee', Colors.green.shade600, Colors.white),
      if (facts['fee_hint'] == 'week') _chip('💵 Is hafte fee', Colors.green.shade100, Colors.green.shade900),
      if (facts['package_payment_sent'] == true) _chip('💳 ${l10n.factsPackagePaymentSent}', Colors.purple.shade50, Colors.purple.shade800),
      switch (facts['journey']) {
        'matched' => _chip('💍 ${l10n.factsMatched}', Colors.pink.shade50, Colors.pink.shade800),
        'proposal_sent' => _chip('📤 ${l10n.factsProposalSent}', Colors.indigo.shade50, Colors.indigo.shade800),
        'shortlisted' => _chip('📝 ${l10n.factsShortlisted(facts['shortlisted'] as int? ?? 0)}', Colors.amber.shade50, Colors.amber.shade900),
        'requirements' => _chip('📋 ${l10n.factsRequirementsSet}', Colors.grey.shade100, Colors.grey.shade800),
        _ => const SizedBox.shrink(),
      },
    ];

    final place = [
      facts['city'] as String?,
      facts['who'] as String?,
      (client['source'] as String?)?.isNotEmpty == true ? '${(client['source'] as String)[0].toUpperCase()}${(client['source'] as String).substring(1)}' : null,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    final made = [
      if (_date(client['created_at'] as String?).isNotEmpty) '🕒 ${_date(client['created_at'] as String?)}',
      if (full && facts['origin'] != null) '🧭 ${facts['origin']}',
      if (facts['created_by'] != null) '✍️ ${facts['created_by']}',
      if (facts['assigned_at'] != null) '📥 ${l10n.factsGivenOn(_date(facts['assigned_at'] as String?))}',
    ].join('   ');
    final note = facts['last_note'] as String?;
    final small = TextStyle(color: Colors.grey.shade700, fontSize: 12);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 4, runSpacing: 4, children: chips),
          if (place.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text('📍 $place', style: small)),
          if (made.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(made, style: small)),
          if (note != null && note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('📝 $note', maxLines: full ? 6 : 1, overflow: TextOverflow.ellipsis, style: small.copyWith(fontStyle: FontStyle.italic)),
            ),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}
