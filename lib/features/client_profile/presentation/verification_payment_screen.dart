import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/picker_field.dart';
import '../../clients/state/client_detail_provider.dart';
import 'walk_in_wizard_screen.dart' show clientProfileRepositoryProvider;

// Customer service (CSR, owner 20 Dec 2026): upload the receipt a client sent
// on WhatsApp for their verification fee. Admin confirms it against the
// account statement; only then is the profile verified and the commission
// earned. Reached from the client's verification banner, which shows the
// button only to accounts with can_collect_verification_fee.
class VerificationPaymentScreen extends ConsumerStatefulWidget {
  final int leadId;
  const VerificationPaymentScreen({super.key, required this.leadId});

  @override
  ConsumerState<VerificationPaymentScreen> createState() => _VerificationPaymentScreenState();
}

class _VerificationPaymentScreenState extends ConsumerState<VerificationPaymentScreen> {
  String _method = 'jazzcash';
  final _referenceController = TextEditingController();
  File? _receipt;
  final _picker = ImagePicker();
  bool _submitting = false;
  String? _error;
  bool _submitted = false;

  bool get _needsReference => _method == 'jazzcash' || _method == 'bank_transfer';

  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null && mounted) setState(() => _receipt = File(picked.path));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.feeGalleryError)));
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_needsReference && _referenceController.text.trim().isEmpty) {
      setState(() => _error = l10n.feeReferenceRequired);
      return;
    }
    if (_receipt == null) {
      setState(() => _error = l10n.feeReceiptRequired);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(clientProfileRepositoryProvider).submitPayment(
            widget.leadId,
            {'payment_method': _method, 'payment_reference': _referenceController.text.trim()},
            _receipt!,
          );
      ref.invalidate(clientDetailProvider(widget.leadId));
      if (mounted) setState(() => _submitted = true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.displayMessage);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.feeGalleryError);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final client = ref.watch(clientDetailProvider(widget.leadId)).valueOrNull;
    final fee = client?['profile_verification_fee'];
    final rejection = client?['profile_payment_rejection_reason'] as String?;

    if (_submitted) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.feeScreenTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 72),
                const SizedBox(height: 16),
                Text(l10n.feeSubmitted, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(l10n.feeSubmittedExplain, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.4)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(onPressed: () => context.pop(), child: Text(l10n.feeDone)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.feeScreenTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (fee != null && fee.toString() != '0' && fee.toString() != '0.0')
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(14)),
                child: Text(
                  l10n.feeToCollect(_amount(fee)),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 12),
            Text(l10n.feeScreenExplain, style: const TextStyle(fontSize: 15, height: 1.4)),
            if (rejection != null && rejection.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.red.shade50, border: Border.all(color: Colors.red.shade300), borderRadius: BorderRadius.circular(12)),
                child: Text(l10n.feeRejectedReason(rejection), style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w600)),
              ),
            ],
            const SizedBox(height: 16),
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                child: Text(_error!, style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w600)),
              ),
            PickerField(
              label: l10n.feeMethodLabel,
              value: _method,
              required: true,
              options: {
                'jazzcash': l10n.feeMethodJazzcash,
                'bank_transfer': l10n.feeMethodBank,
                'cash': l10n.feeMethodCash,
                'other': l10n.feeMethodOther,
              },
              onChanged: (v) => setState(() => _method = v ?? 'jazzcash'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referenceController,
              decoration: InputDecoration(
                labelText: _needsReference ? '${l10n.feeReferenceLabel} *' : l10n.feeReferenceLabel,
                helperText: l10n.feeReferenceHint,
              ),
            ),
            const SizedBox(height: 12),
            Material(
              color: _receipt != null ? Colors.green.shade50 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickReceipt,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(_receipt != null ? Icons.check_circle : Icons.receipt_long, color: _receipt != null ? Colors.green : MatchmakerTheme.plum, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _receipt != null ? l10n.feeReceiptChosen : l10n.feePickReceipt,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
            if (_receipt != null) ...[
              const SizedBox(height: 10),
              ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(_receipt!, height: 220, fit: BoxFit.contain)),
            ],
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: Colors.orange.shade800),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.feeHonestyNote, style: TextStyle(fontSize: 13, color: Colors.orange.shade900))),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send_rounded),
                label: Text(l10n.feeSubmit),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _amount(dynamic v) {
    final n = v is num ? v : num.tryParse('$v');
    if (n == null) return '$v';
    return n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(2);
  }
}
