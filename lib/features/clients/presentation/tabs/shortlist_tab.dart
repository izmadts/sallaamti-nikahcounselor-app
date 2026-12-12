import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/api/api_exception.dart';
import '../../../../core/support/height_label.dart';
import '../../../../core/theme/matchmaker_theme.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/match_score_badge.dart';
import '../../state/client_detail_provider.dart';
import '../client_list_screen.dart';

class ShortlistTab extends ConsumerWidget {
  final int leadId;
  final Map<String, dynamic> client;
  const ShortlistTab({super.key, required this.leadId, required this.client});

  Future<void> _remove(BuildContext context, WidgetRef ref, int itemId) async {
    try {
      await ref.read(clientRepositoryProvider).removeFromShortlist(leadId, itemId);
      ref.invalidate(clientDetailProvider(leadId));
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  // Lets the counselor pick WhatsApp (or any other installed share target)
  // themselves, rather than this screen hardcoding a wa.me link with no
  // destination number to send it to — the whole point is forwarding this
  // candidate's details into whatever chat with the client is already
  // open. Only matchmaker-visible, non-identity fields (no CNIC/photo/
  // contact info), same redaction NikahBrowseController applies.
  Future<void> _share(BuildContext context, Map candidate) async {
    final l10n = AppLocalizations.of(context)!;
    final lines = [
      l10n.shareCandidateTitle,
      if (candidate['age'] != null) '${l10n.shareAge}: ${candidate['age']}',
      if (candidate['city'] != null) '${l10n.shareCity}: ${candidate['city']}',
      if (candidate['marital_status'] != null) '${l10n.shareMaritalStatus}: ${candidate['marital_status']}',
      if (candidate['height'] != null) '${l10n.shareHeight}: ${heightLabel(l10n, candidate['height'] as String?)}',
      if (candidate['sect'] != null) '${l10n.shareSect}: ${candidate['sect']}',
      if (candidate['education'] != null) '${l10n.shareEducation}: ${candidate['education']}',
      if (candidate['profession'] != null) '${l10n.shareProfession}: ${candidate['profession']}',
      '',
      l10n.shareFooter,
    ];
    await SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  Future<void> _markFinal(BuildContext context, WidgetRef ref, int itemId) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<(bool, String?)>(
      context: context,
      builder: (context) => const _MarkFinalDialog(),
    );
    if (result == null) return;

    try {
      await ref.read(clientRepositoryProvider).finalizeShortlistItem(leadId, itemId, notes: result.$2);
      ref.invalidate(clientDetailProvider(leadId));
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.shortlistFinalized)));
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final shortlist = List<Map<String, dynamic>>.from((client['shortlist'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/browse-pick?forLeadId=$leadId'),
        icon: const Icon(Icons.add),
        label: Text(l10n.shortlistAdd),
        backgroundColor: MatchmakerTheme.plum,
      ),
      body: shortlist.isEmpty
          ? Center(child: Text(l10n.shortlistEmpty, style: TextStyle(color: Colors.grey.shade600)))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: shortlist.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final item = shortlist[i];
                final candidate = item['candidate'] as Map?;
                final score = MatchScore.fromJson(item['match_score']);
                return Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(candidate != null ? l10n.candidateAgeCity(candidate['age'].toString(), (candidate['city'] as String?) ?? '—') : '—',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (item['note'] != null) Text(item['note'] as String),
                            if (score != null) ...[
                              const SizedBox(height: 4),
                              MatchScoreBadge(score: score, small: true),
                            ],
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, color: Colors.redAccent),
                          onPressed: () => _remove(context, ref, item['id'] as int),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                        child: Row(
                          children: [
                            if (candidate != null)
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.share, size: 18),
                                  label: Text(l10n.shortlistShare),
                                  onPressed: () => _share(context, candidate),
                                ),
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.check_circle_outline, size: 18),
                                label: Text(l10n.shortlistMarkFinal),
                                style: ElevatedButton.styleFrom(backgroundColor: MatchmakerTheme.plum),
                                onPressed: () => _markFinal(context, ref, item['id'] as int),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// Just "did the client agree?" plus an optional note — no consent-method
// picker any more (the Consent step was removed, 28 Nov 2026).
class _MarkFinalDialog extends StatefulWidget {
  const _MarkFinalDialog();

  @override
  State<_MarkFinalDialog> createState() => _MarkFinalDialogState();
}

class _MarkFinalDialogState extends State<_MarkFinalDialog> {
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.shortlistMarkFinal),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.shortlistMarkFinalExplain, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          const SizedBox(height: 16),
          TextField(controller: _notesController, decoration: InputDecoration(labelText: l10n.clientNotesLabel), maxLines: 2),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, (true, _notesController.text.trim().isEmpty ? null : _notesController.text.trim())),
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}
