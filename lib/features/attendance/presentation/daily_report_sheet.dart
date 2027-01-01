import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../dashboard/presentation/my_work_card.dart' show hexColor;
import '../state/attendance_providers.dart';

/// Owner, 1 Jan 2027: before going Offline the counselor sends today's
/// report. The figures come from the server by themselves; they only write
/// one line about the day. Returns true once the report is sent (or when
/// the backend is older and has no reports), false when they close it.
Future<bool> ensureDailyReport(BuildContext context, WidgetRef ref) async {
  Map<String, dynamic> report;
  try {
    report = await ref.read(attendanceRepositoryProvider).dailyReport();
  } on ApiException catch (e) {
    if (e.statusCode == 404 || e.statusCode == 403) return true;
    rethrow;
  }
  if (report['submitted'] == true) return true;
  if (!context.mounted) return false;

  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _DailyReportSheet(report: report),
  );
  return sent ?? false;
}

class _DailyReportSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic> report;
  const _DailyReportSheet({required this.report});

  @override
  ConsumerState<_DailyReportSheet> createState() => _DailyReportSheetState();
}

class _DailyReportSheetState extends ConsumerState<_DailyReportSheet> {
  final _note = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    if (_note.text.trim().length < 3) {
      setState(() => _error = l10n.dailyReportNoteNeeded);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref.read(attendanceRepositoryProvider).submitDailyReport(_note.text.trim());
      if (!mounted) return;
      final message = res['message'] as String?;
      if (message != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      Navigator.pop(context, true);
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
    final figures = (widget.report['figures'] as List? ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('📝 ${l10n.dailyReportTitle}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(l10n.dailyReportSub, style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final f in figures)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: hexColor(f['color'] as String?, Colors.blueGrey),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${f['icon'] ?? ''} ${f['label'] ?? ''}: ${f['count'] ?? 0}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _note,
              maxLines: 3,
              maxLength: 1000,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                labelText: l10n.dailyReportNoteLabel,
                hintText: l10n.dailyReportNoteHint,
                border: const OutlineInputBorder(),
                errorText: _error,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF059669), minimumSize: const Size.fromHeight(52)),
              onPressed: _busy ? null : _send,
              icon: _busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_rounded),
              label: Text(l10n.dailyReportSendAndGoOffline, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}
