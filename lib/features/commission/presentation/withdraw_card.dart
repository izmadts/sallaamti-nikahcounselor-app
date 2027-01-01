import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'commission_screen.dart';

/// null when the backend is older than /matchmaker/withdrawals.
final withdrawalsProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  try {
    return await ref.watch(commissionRepositoryProvider).withdrawals();
  } on ApiException catch (e) {
    if (e.statusCode == 404 || e.statusCode == 403) return null;
    rethrow;
  }
});

String _rs(dynamic v) {
  final n = (v as num?)?.round() ?? 0;
  final s = n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return 'Rs. $s';
}

/// Owner, 1 Jan 2027: a counselor whose approved commission reaches the
/// minimum (Rs 1,000 unless the admin changed it) asks for a withdrawal here.
class WithdrawCard extends ConsumerStatefulWidget {
  const WithdrawCard({super.key});

  @override
  ConsumerState<WithdrawCard> createState() => _WithdrawCardState();
}

class _WithdrawCardState extends ConsumerState<WithdrawCard> {
  bool _busy = false;
  String? _error;

  String _methodLabel(AppLocalizations l10n, String? m) => switch (m) {
        'jazzcash' => 'JazzCash',
        'easypaisa' => 'EasyPaisa',
        'bank_transfer' => l10n.withdrawBank,
        _ => m ?? '',
      };

  Future<void> _request(Map<String, dynamic> data) async {
    final l10n = AppLocalizations.of(context)!;
    final payout = Map<String, dynamic>.from(data['payout'] as Map? ?? const {});
    final details = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PayoutSheet(amount: data['available'], payout: payout, methodLabel: (m) => _methodLabel(l10n, m)),
    );
    if (details == null || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref.read(commissionRepositoryProvider).requestWithdrawal(
            method: details['method'],
            accountTitle: details['title'],
            accountNumber: details['number'],
            bankName: details['bank'],
          );
      ref.invalidate(withdrawalsProvider);
      ref.invalidate(commissionProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message']?.toString() ?? l10n.withdrawSent)));
      }
    } on ApiException catch (e) {
      setState(() => _error = e.displayMessage);
    } catch (_) {
      setState(() => _error = l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = ref.watch(withdrawalsProvider).valueOrNull;
    if (data == null || data['enabled'] == false) return const SizedBox.shrink();

    final open = data['open_request'] is Map ? Map<String, dynamic>.from(data['open_request'] as Map) : null;
    final history = (data['history'] as List? ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((w) => w['status'] != 'requested').toList();
    final canRequest = data['can_request'] == true;

    return Card(
      margin: const EdgeInsets.only(top: 16),
      color: const Color(0xFFECFDF5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFF6EE7B7))),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('💸 ${l10n.withdrawTitle}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 6),
            Text(l10n.withdrawAvailable(_rs(data['available'])), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF047857))),
            Text(l10n.withdrawMinimum(_rs(data['minimum'])), style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5)),
            const SizedBox(height: 10),
            if (open != null)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.amber.shade300)),
                child: Text('⏳ ${l10n.withdrawWaiting(_rs(open['amount']))}', style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.w700)),
              )
            else if (canRequest)
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF059669), minimumSize: const Size.fromHeight(50)),
                onPressed: _busy ? null : () => _request(data),
                icon: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.account_balance_wallet_rounded),
                label: Text(l10n.withdrawButton(_rs(data['available'])), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              )
            else
              Text('🔒 ${l10n.withdrawRemaining(_rs(data['remaining_to_minimum']))}', style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600)),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600)),
              ),
            if (history.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.withdrawHistory, style: const TextStyle(fontWeight: FontWeight.w700)),
              for (final w in history)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(w['status'] == 'paid' ? Icons.check_circle : Icons.cancel, color: w['status'] == 'paid' ? Colors.green.shade700 : Colors.red.shade600),
                  title: Text(_rs(w['amount']), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(w['status'] == 'paid'
                      ? l10n.withdrawPaidRef(w['payment_reference']?.toString() ?? '')
                      : l10n.withdrawRejected(w['reject_reason']?.toString() ?? '')),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PayoutSheet extends StatefulWidget {
  final dynamic amount;
  final Map<String, dynamic> payout;
  final String Function(String?) methodLabel;
  const _PayoutSheet({required this.amount, required this.payout, required this.methodLabel});

  @override
  State<_PayoutSheet> createState() => _PayoutSheetState();
}

class _PayoutSheetState extends State<_PayoutSheet> {
  late String? _method = widget.payout['method'] as String?;
  late final _title = TextEditingController(text: widget.payout['account_title'] as String? ?? '');
  late final _number = TextEditingController(text: widget.payout['account_number'] as String? ?? '');
  late final _bank = TextEditingController(text: widget.payout['bank_name'] as String? ?? '');
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _number.dispose();
    _bank.dispose();
    super.dispose();
  }

  void _confirm() {
    final l10n = AppLocalizations.of(context)!;
    if (_method == null || _number.text.trim().isEmpty || _title.text.trim().isEmpty || (_method == 'bank_transfer' && _bank.text.trim().isEmpty)) {
      setState(() => _error = l10n.withdrawDetailsNeeded);
      return;
    }
    Navigator.pop(context, {
      'method': _method!,
      'title': _title.text.trim(),
      'number': _number.text.trim(),
      'bank': _method == 'bank_transfer' ? _bank.text.trim() : '',
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.withdrawButton(_rs(widget.amount)), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(l10n.withdrawWhereToSend, style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _method,
              decoration: InputDecoration(labelText: l10n.withdrawMethod, border: const OutlineInputBorder()),
              items: [
                for (final m in const ['jazzcash', 'easypaisa', 'bank_transfer']) DropdownMenuItem(value: m, child: Text(widget.methodLabel(m))),
              ],
              onChanged: (v) => setState(() => _method = v),
            ),
            const SizedBox(height: 10),
            TextField(controller: _title, decoration: InputDecoration(labelText: l10n.withdrawAccountTitle, border: const OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(
              controller: _number,
              keyboardType: _method == 'bank_transfer' ? TextInputType.text : TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.withdrawAccountNumber, border: const OutlineInputBorder()),
            ),
            if (_method == 'bank_transfer') ...[
              const SizedBox(height: 10),
              TextField(controller: _bank, decoration: InputDecoration(labelText: l10n.withdrawBankName, border: const OutlineInputBorder())),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600)),
              ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF059669), minimumSize: const Size.fromHeight(50)),
              onPressed: _confirm,
              child: Text(l10n.withdrawSend, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
