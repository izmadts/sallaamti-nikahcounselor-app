import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/phone_actions.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/lead_facts.dart';
import '../../../shared/widgets/verification_status.dart';
import '../../dashboard/data/dashboard_repository.dart';
import '../data/client_repository.dart';
import '../state/client_detail_provider.dart';
import 'client_list_screen.dart';

// Owner, 24 Dec 2026: a counselor manages leads the way admin does — change
// the status, set the next call, see who is due — and every client card
// takes its status colour so it can be recognised at a glance.

/// "⏰ 6 days late" / "📞 Call today" / "Next call: 27 Dec" / "No call date".
class FollowUpBadge extends StatelessWidget {
  final Map<String, dynamic> client;
  const FollowUpBadge({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = client['status'] as String?;
    if (StatusChip.noFollowUpStatuses.contains(status)) return const SizedBox.shrink();

    final raw = client['next_follow_up_at'] as String?;
    final date = raw == null ? null : DateTime.tryParse(raw);
    final urgency = client['follow_up_urgency'] as String? ?? _urgencyOf(date);

    final (text, color) = switch (urgency) {
      'overdue' => ('⏰ ${l10n.followUpLate(_daysLate(client, date))}', Colors.red.shade700),
      'today' => ('📞 ${l10n.followUpToday}', Colors.orange.shade800),
      'upcoming' when date != null => ('📅 ${l10n.followUpOn(DateFormat('d MMM').format(date))}', Colors.green.shade700),
      _ => (l10n.followUpNone, Colors.grey.shade600),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }

  static String? _urgencyOf(DateTime? date) {
    if (date == null) return null;
    final today = DateUtils.dateOnly(DateTime.now());
    final d = DateUtils.dateOnly(date);
    if (d == today) return 'today';
    return d.isBefore(today) ? 'overdue' : 'upcoming';
  }

  static int _daysLate(Map<String, dynamic> client, DateTime? date) {
    final fromServer = client['days_late'] as int?;
    if (fromServer != null && fromServer > 0) return fromServer;
    if (date == null) return 0;
    return DateUtils.dateOnly(DateTime.now()).difference(DateUtils.dateOnly(date)).inDays;
  }
}

/// Reports a Call / WhatsApp tap to the server (who contacted whom, when).
/// A New lead becomes Contacted there, so the lists are refreshed then.
Future<void> logLeadContact(WidgetRef ref, Map<String, dynamic> client, String action) async {
  final leadId = client['id'] as int;
  try {
    await ref.read(clientRepositoryProvider).logContact(leadId, action);
    if (client['status'] == 'new') {
      ref.invalidate(clientListProvider);
      ref.invalidate(clientDetailProvider(leadId));
      ref.invalidate(dashboardProvider);
      ref.invalidate(dashboardPanelProvider);
    }
  } catch (_) {
    // Offline, or the card was closed meanwhile: the call itself still goes ahead.
  }
}

/// "⏳ Close request waiting for the admin" / "❌ Admin did not approve the
/// close" (with the admin's note), from the server's close_request.
class CloseRequestNote extends StatelessWidget {
  final Map<String, dynamic> client;
  const CloseRequestNote({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final request = client['close_request'];
    if (request is! Map) return const SizedBox.shrink();
    final state = request['state'] as String?;
    final note = request['review_note'] as String?;
    final (text, color) = switch (state) {
      'pending' => ('⏳ ${l10n.closeRequestPending}', Colors.orange.shade800),
      'rejected' => ('❌ ${l10n.closeRequestRejected}', Colors.red.shade700),
      'approved' => ('✅ ${l10n.closeRequestApproved}', Colors.green.shade700),
      _ => ('', Colors.grey),
    };
    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8)),
      child: Text(
        note != null && note.isNotEmpty && state != 'pending' ? '$text\n“$note”' : text,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

/// "Follow-ups: 2 of 3" (red on the last one).
class FollowUpCountText extends StatelessWidget {
  final Map<String, dynamic> client;
  const FollowUpCountText({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    final limit = client['follow_up_limit'] as int?;
    if (limit == null) return const SizedBox.shrink();
    final count = client['follow_up_count'] as int? ?? 0;
    final last = count >= limit - 1;
    return Text(
      AppLocalizations.of(context)!.followUpCount(count, limit),
      style: TextStyle(fontSize: 12, fontWeight: last ? FontWeight.w800 : FontWeight.w500, color: last ? Colors.red.shade700 : Colors.grey.shade700),
    );
  }
}

/// A client row in the status colour: coloured stripe + tint, status pill,
/// next-call badge, phone actions and the "Call done? Update" button.
class LeadCard extends ConsumerWidget {
  final Map<String, dynamic> client;
  final Widget? leading;
  final Widget? extraTrailing;
  final EdgeInsetsGeometry margin;

  const LeadCard({super.key, required this.client, this.leading, this.extraTrailing, this.margin = EdgeInsets.zero});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final status = client['status'] as String? ?? 'new';
    final shown = StatusChip.shownStatus(client); // Late after 24 hours as New
    final color = StatusChip.leadStatusColor(shown);
    final phone = client['phone'] as String?;
    final profileId = client['nikah_profile_id'] as int?;
    final open = !StatusChip.noFollowUpStatuses.contains(status);

    return Card(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      color: Color.alphaBlend(color.withValues(alpha: 0.07), Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.45), width: 1.2),
      ),
      child: InkWell(
        onTap: () => context.push('/clients/${client['id']}'),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 7, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (leading != null) ...[leading!, const SizedBox(width: 10)],
                          Expanded(
                            child: Text(client['name'] as String? ?? '—',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          if (extraTrailing != null) ...[extraTrailing!, const SizedBox(width: 6)],
                          StatusChip.filledLeadStatus(shown, l10n),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (phone != null && phone.isNotEmpty)
                        PhoneActions(
                          phone: phone,
                          display: client['phone_display'] as String?,
                          onContact: (action) => logLeadContact(ref, client, action),
                        ),
                      if (profileId != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(l10n.profileNumber(profileId.toString()), style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                        ),
                      // The admin's lead facts (29 Dec 2026).
                      LeadFacts(client: client),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FollowUpBadge(client: client),
                          VerificationChip(state: VerificationState.of(client)),
                          if (open) FollowUpCountText(client: client),
                        ],
                      ),
                      CloseRequestNote(client: client),
                      if (open) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 38,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: color,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.check_circle_rounded, size: 18),
                            label: Text(l10n.quickUpdateButton, style: const TextStyle(fontWeight: FontWeight.w700)),
                            onPressed: () => showLeadQuickUpdate(context, ref, client),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet: pick the new status, the next call date (not needed for a
/// closing status) and an optional note. Returns true when saved.
Future<bool> showLeadQuickUpdate(BuildContext context, WidgetRef ref, Map<String, dynamic> client) async {
  final saved = await showModalBottomSheet<String>(
    context: context,
    // Above the bottom tab bar, so Save is never hidden behind it.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _QuickUpdateSheet(client: client),
  );
  if (saved != null) {
    final leadId = client['id'] as int;
    ref.invalidate(clientListProvider);
    ref.invalidate(clientDetailProvider(leadId));
    ref.invalidate(dashboardProvider);
    ref.invalidate(dashboardPanelProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(saved.isNotEmpty ? saved : AppLocalizations.of(context)!.quickUpdateSaved),
        backgroundColor: Colors.green.shade700,
      ));
    }
  }
  return saved != null;
}

class _QuickUpdateSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic> client;
  const _QuickUpdateSheet({required this.client});

  @override
  ConsumerState<_QuickUpdateSheet> createState() => _QuickUpdateSheetState();
}

class _QuickUpdateSheetState extends ConsumerState<_QuickUpdateSheet> {
  late String _status;
  late DateTime _next;
  final _note = TextEditingController();
  final _reason = TextEditingController();
  bool _saving = false;
  String? _error;
  String? _reasonError;

  @override
  void initState() {
    super.initState();
    _status = widget.client['status'] as String? ?? 'new';
    _next = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _note.dispose();
    _reason.dispose();
    super.dispose();
  }

  bool get _closing => StatusChip.noFollowUpStatuses.contains(_status);

  // Closed / Not Interested / Wrong Number by a counselor: a reason for the
  // admin, who approves (or not) and may call the client to check.
  static const _closeStatuses = {'closed', 'not_interested', 'number_not_valid'};
  bool get _needsReason => _closeStatuses.contains(_status) && _status != widget.client['status'];

  Future<void> _pickDate() async {
    final tomorrow = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _next.isBefore(tomorrow) ? tomorrow : _next,
      firstDate: tomorrow,
      // The server allows a next call at most 30 days ahead.
      lastDate: DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _next = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_needsReason && _reason.text.trim().length < 10) {
      setState(() => _reasonError = l10n.closeReasonTooShort);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _reasonError = null;
    });
    try {
      final result = await ref.read(clientRepositoryProvider).quickUpdate(
            widget.client['id'] as int,
            status: _status,
            nextFollowUpAt: _closing ? null : DateFormat('yyyy-MM-dd').format(_next),
            callNote: _note.text.trim(),
            closeReason: _needsReason ? _reason.text.trim() : null,
          );
      final requested = result['close_requested'] == true;
      if (mounted) Navigator.of(context).pop(requested ? (result['message'] as String? ?? l10n.closeRequestSent) : '');
    } on ApiException catch (e) {
      setState(() => _error = e.displayMessage);
    } catch (_) {
      setState(() => _error = l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = widget.client['status'] as String?;
    // Customer service marks a client Verified, never the counselor.
    // Account Created / Payment Pending only once the client has a profile
    // (the server refuses them otherwise, 25 Dec 2026).
    final hasProfile = widget.client['nikah_profile_id'] != null;
    final choices = StatusChip.leadStatuses
        .where((s) => s != 'verified' || current == 'verified')
        .where((s) => hasProfile || current == s || (s != 'account_registered' && s != 'pending_payment'))
        .toList();

    return Padding(
      // Keyboard or the phone's own buttons: Save stays above both.
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).viewPadding.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.quickUpdateTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text(widget.client['name'] as String? ?? '', style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 14),
            Text(l10n.quickUpdateStatus, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in choices)
                  ChoiceChip(
                    label: Text(StatusChip.leadStatusLabel(l10n, s)),
                    selected: _status == s,
                    showCheckmark: false,
                    selectedColor: StatusChip.leadStatusColor(s),
                    backgroundColor: StatusChip.leadStatusColor(s).withValues(alpha: 0.12),
                    side: BorderSide(color: StatusChip.leadStatusColor(s).withValues(alpha: 0.5)),
                    labelStyle: TextStyle(
                      color: _status == s ? Colors.white : StatusChip.leadStatusColor(s),
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => setState(() => _status = s),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.quickUpdateNextCall, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (_closing)
              Text(l10n.quickUpdateNoCallNeeded, style: TextStyle(color: Colors.grey.shade700))
            else ...[
              OutlinedButton.icon(
                icon: const Icon(Icons.event_rounded),
                label: Text(DateFormat('EEE, d MMM yyyy').format(_next), style: const TextStyle(fontWeight: FontWeight.w700)),
                onPressed: _pickDate,
              ),
              const SizedBox(height: 6),
              Text(l10n.followUpRules, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
              FollowUpCountText(client: widget.client),
            ],
            if (_needsReason) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('🔒 ${l10n.closeNeedsApproval}', style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    // Wrong Number / Not Interested are reasons now, not statuses (29 Dec 2026).
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final r in [l10n.closeReasonWrongNumber, l10n.closeReasonNotInterested, l10n.closeReasonNoAnswer, l10n.closeReasonMarried])
                          ActionChip(
                            label: Text(r, style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.w700)),
                            backgroundColor: Colors.white,
                            side: BorderSide(color: Colors.orange.shade300),
                            onPressed: () => setState(() {
                              _reason.text = r;
                              _reasonError = null;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _reason,
                      maxLength: 1000,
                      maxLines: 3,
                      onChanged: (_) {
                        if (_reasonError != null) setState(() => _reasonError = null);
                      },
                      decoration: InputDecoration(labelText: l10n.closeReasonLabel, filled: true, fillColor: Colors.white, errorText: _reasonError, errorMaxLines: 2),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLength: 500,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.quickUpdateNote),
            ),
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10)),
                child: Text(_error!, style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w600)),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: MatchmakerTheme.plum,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(l10n.quickUpdateSave, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashboard card panels: which list the counselor tapped.
enum DashPanel { due, fresh, registered, batches }

/// Up to 25 clients for one dashboard card, most urgent call first.
final dashboardPanelProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, DashPanel>((ref, panel) async {
  final repo = ref.watch(clientRepositoryProvider);
  final filter = switch (panel) {
    DashPanel.due => ClientRepository.dueFilter,
    DashPanel.fresh => 'new',
    DashPanel.registered => ClientRepository.registeredFilter,
    DashPanel.batches => ClientRepository.activeBatchesFilter,
  };
  final data = await repo.index(status: filter);
  return List<Map<String, dynamic>>.from((data['clients'] as List).map((e) => Map<String, dynamic>.from(e as Map)));
});

