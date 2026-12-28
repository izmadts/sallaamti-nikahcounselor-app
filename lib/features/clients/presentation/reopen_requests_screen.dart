import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import 'client_list_screen.dart' show clientRepositoryProvider;

final reopenRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(clientRepositoryProvider).reopenRequests());

// Owner, 28 Dec 2026: "My reopen requests". When a counselor adds a client
// whose closed lead belonged to someone else, the admin is asked to reopen
// it; here the counselor sees each request and the admin's answer.
class ReopenRequestsScreen extends ConsumerWidget {
  const ReopenRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(reopenRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reopenRequestsTitle)),
      body: AsyncValueView(
        loading: async.isLoading,
        error: async.error,
        data: async.valueOrNull,
        onRetry: () => ref.invalidate(reopenRequestsProvider),
        builder: (data) {
          final rows = (data['requests'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          return RefreshIndicator(
            onRefresh: () => ref.refresh(reopenRequestsProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.reopenRequestsHint, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                const SizedBox(height: 12),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 80),
                    child: Text(l10n.reopenRequestsEmpty, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
                  ),
                for (final r in rows) ...[ReopenRequestCard(request: r), const SizedBox(height: 10)],
              ],
            ),
          );
        },
      ),
    );
  }
}

class ReopenRequestCard extends StatelessWidget {
  final Map<String, dynamic> request;
  const ReopenRequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, color) = switch (request['state']) {
      'approved' => ('✓ ${l10n.reopenStateApproved}', const Color(0xFF16A34A)),
      'rejected' => ('✕ ${l10n.reopenStateRejected}', const Color(0xFFDC2626)),
      'cancelled' => (l10n.reopenStateCancelled, const Color(0xFF6B7280)),
      _ => ('⏳ ${l10n.reopenStatePending}', const Color(0xFFD97706)),
    };
    final asked = DateTime.tryParse(request['created_at']?.toString() ?? '')?.toLocal();
    final note = request['note']?.toString() ?? '';
    final reviewNote = request['review_note']?.toString() ?? '';
    final leadId = request['lead_id'];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: color, width: 5)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${request['name'] ?? '—'}  #$leadId', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    if ((request['phone_display'] ?? '').toString().isNotEmpty)
                      Text(request['phone_display'].toString(), style: TextStyle(color: Colors.grey.shade700)),
                    if (asked != null)
                      Text(l10n.reopenAskedOn(DateFormat('d MMM, h:mm a').format(asked)), style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
                child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          if (note.isNotEmpty) ...[const SizedBox(height: 8), Text('📝 $note', style: TextStyle(color: Colors.grey.shade800))],
          if (reviewNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
              child: Text(l10n.reopenAdminNote(reviewNote)),
            ),
          ],
          if (request['can_open'] == true && leadId != null) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => context.push('/clients/$leadId'),
              icon: const Icon(Icons.lock_open_rounded, size: 18),
              label: Text(l10n.reopenOpenClient),
            ),
          ],
        ],
      ),
    );
  }
}
