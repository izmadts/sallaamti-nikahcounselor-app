import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/phone_actions.dart';
import '../../../shared/widgets/status_chip.dart';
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
    final color = StatusChip.leadStatusColor(status);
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
                          StatusChip.filledLeadStatus(status, l10n),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (phone != null && phone.isNotEmpty) PhoneActions(phone: phone),
                      if (profileId != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(l10n.profileNumber(profileId.toString()), style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                        ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FollowUpBadge(client: client),
                          VerificationChip(state: VerificationState.of(client)),
                        ],
                      ),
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
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _QuickUpdateSheet(client: client),
  );
  if (saved == true) {
    final leadId = client['id'] as int;
    ref.invalidate(clientListProvider);
    ref.invalidate(clientDetailProvider(leadId));
    ref.invalidate(dashboardProvider);
    ref.invalidate(dashboardPanelProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context)!.quickUpdateSaved),
        backgroundColor: Colors.green.shade700,
      ));
    }
  }
  return saved == true;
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
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _status = widget.client['status'] as String? ?? 'new';
    _next = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _closing => StatusChip.noFollowUpStatuses.contains(_status);

  Future<void> _pickDate() async {
    final tomorrow = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _next.isBefore(tomorrow) ? tomorrow : _next,
      firstDate: tomorrow,
      lastDate: tomorrow.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _next = picked);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(clientRepositoryProvider).quickUpdate(
            widget.client['id'] as int,
            status: _status,
            nextFollowUpAt: _closing ? null : DateFormat('yyyy-MM-dd').format(_next),
            callNote: _note.text.trim(),
          );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      setState(() => _error = e.displayMessage);
    } catch (_) {
      setState(() => _error = AppLocalizations.of(context)!.errorGeneric);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = widget.client['status'] as String?;
    // Customer service marks a client Verified, never the counselor.
    final choices = StatusChip.leadStatuses.where((s) => s != 'verified' || current == 'verified').toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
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
            else
              OutlinedButton.icon(
                icon: const Icon(Icons.event_rounded),
                label: Text(DateFormat('EEE, d MMM yyyy').format(_next), style: const TextStyle(fontWeight: FontWeight.w700)),
                onPressed: _pickDate,
              ),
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

