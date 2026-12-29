import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../clients/presentation/client_list_screen.dart';

// Owner, 29 Dec 2026: customer service (CR) checks each paid profile here,
// the same queue as the website's Matchmaker > Verify. "Checked" or
// "Problem" with a note; the admin then confirms the fee and verifies.
// A CR alone never verifies.

final verifyQueueProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final data = await ref.watch(clientRepositoryProvider).verifyQueue();
  return (data['data'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
});

final _tokenProvider = FutureProvider.autoDispose<String?>((ref) => SecureStore.readToken());

class VerifyQueueScreen extends ConsumerWidget {
  const VerifyQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(verifyQueueProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.verifyQueueTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(verifyQueueProvider.future),
        child: AsyncValueView(
          loading: async.isLoading,
          error: async.error,
          data: async.valueOrNull,
          onRetry: () => ref.invalidate(verifyQueueProvider),
          builder: (items) => ListView(
            padding: const EdgeInsets.all(12),
            children: [
              const _HowItWorks(),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.verifyQueueEmpty, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade700, fontSize: 16)),
                ),
              for (final item in items) _QueueCard(item: item),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = [l10n.verifyStep1, l10n.verifyStep2, l10n.verifyStep3, l10n.verifyStep4];
    return Card(
      color: Colors.indigo.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ℹ️ ${l10n.verifyHowItWorks}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 6),
            for (final (i, s) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('${i + 1}. $s'),
              ),
          ],
        ),
      ),
    );
  }
}

class _QueueCard extends ConsumerStatefulWidget {
  final Map<String, dynamic> item;
  const _QueueCard({required this.item});

  @override
  ConsumerState<_QueueCard> createState() => _QueueCardState();
}

class _QueueCardState extends ConsumerState<_QueueCard> {
  bool _busy = false;
  String? _error;

  Future<void> _send({required bool ok}) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) {
        String? err;
        return StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: Text(ok ? l10n.verifyCheckedAllGood : l10n.verifyProblem),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLines: 3,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: ok ? l10n.verifyNoteOptional : l10n.verifyProblemHint,
                errorText: err,
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: ok ? Colors.green.shade700 : Colors.red.shade700),
                onPressed: () {
                  final v = controller.text.trim();
                  if (!ok && v.length < 5) {
                    setLocal(() => err = l10n.verifyProblemTooShort);
                    return;
                  }
                  Navigator.pop(ctx, v);
                },
                child: Text(l10n.verifySave),
              ),
            ],
          ),
        );
      },
    );
    if (text == null || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(clientRepositoryProvider);
      final id = widget.item['profile_id'] as int;
      final res = ok ? await repo.csrChecked(id, note: text) : await repo.csrProblem(id, text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['message'] as String? ?? l10n.verifySaved),
        backgroundColor: ok ? Colors.green.shade700 : Colors.orange.shade800,
      ));
      ref.invalidate(verifyQueueProvider);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.displayMessage);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showReceipt(String url, String? token) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(8),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.network(url, headers: {if (token != null) 'Authorization': 'Bearer $token'}, fit: BoxFit.contain),
            ),
            Positioned(
              right: 4,
              top: 4,
              child: IconButton.filled(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = widget.item;
    final token = ref.watch(_tokenProvider).valueOrNull;
    final receipt = p['receipt_url'] as String?;
    final check = p['csr_check'] as String?;
    final confirmed = p['ready_to_verify'] == true;
    final details = [
      if (p['age'] != null) '${p['age']} ${l10n.verifyYears}',
      if (p['city'] != null) p['city'] as String,
      if (p['counselor'] != null) '${l10n.verifyCounselor}: ${p['counselor']}',
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (receipt != null)
                  GestureDetector(
                    onTap: () => _showReceipt(receipt, token),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: token == null
                          ? Container(width: 72, height: 96, color: Colors.grey.shade200)
                          : Image.network(receipt,
                              headers: {'Authorization': 'Bearer $token'},
                              width: 72,
                              height: 96,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(width: 72, height: 96, color: Colors.grey.shade200, child: const Icon(Icons.receipt_long))),
                    ),
                  ),
                if (receipt != null) const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${p['name'] ?? ''}  #${p['profile_id']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      if (details.isNotEmpty) Text(details, style: TextStyle(color: Colors.grey.shade700)),
                      const SizedBox(height: 4),
                      if (p['payment_amount'] != null || p['payment_method'] != null)
                        Text('Rs ${p['payment_amount'] ?? '?'} · ${p['payment_method'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (p['payment_reference'] != null) Text('${l10n.verifyRef}: ${p['payment_reference']}'),
                      const SizedBox(height: 4),
                      _Badge(
                        text: confirmed ? '✓ ${l10n.verifyPaymentConfirmed}' : '⏳ ${l10n.verifyPaymentNotConfirmed}',
                        color: confirmed ? Colors.green.shade700 : Colors.orange.shade800,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (p['duplicate_receipt'] == true)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.shade300)),
                child: Text('⚠️ ${l10n.verifyDuplicateReceipt}', style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w700)),
              ),
            if (check != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _Badge(
                  text: check == 'ok'
                      ? '✓ ${l10n.verifyChecked}${(p['csr_check_note'] as String?)?.isNotEmpty == true ? ': ${p['csr_check_note']}' : ''}'
                      : '⚠️ ${l10n.verifyProblem}: ${p['csr_check_note'] ?? ''}',
                  color: check == 'ok' ? Colors.green.shade700 : Colors.red.shade700,
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600)),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700, padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: _busy ? null : () => _send(ok: true),
                    icon: const Icon(Icons.check_circle_rounded),
                    label: Text(l10n.verifyCheckedAllGood),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700, padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: _busy ? null : () => _send(ok: false),
                    icon: const Icon(Icons.report_problem_rounded),
                    label: Text(l10n.verifyProblem),
                  ),
                ),
              ],
            ),
            // Owner, 29 Dec 2026: a CR edits the client's profile like the admin.
            if (p['lead_id'] != null) ...[
              const SizedBox(height: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.indigo.shade600, padding: const EdgeInsets.symmetric(vertical: 12)),
                onPressed: _busy
                    ? null
                    : () async {
                        await context.push('/clients/${p['lead_id']}/profile');
                        ref.invalidate(verifyQueueProvider);
                      },
                icon: const Icon(Icons.edit_rounded),
                label: Text(l10n.verifyEditProfile),
              ),
            ],
            if (_busy) const Padding(padding: EdgeInsets.only(top: 6), child: LinearProgressIndicator(color: MatchmakerTheme.plum)),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}
