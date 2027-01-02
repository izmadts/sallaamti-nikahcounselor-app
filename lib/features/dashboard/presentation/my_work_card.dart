import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/theme/matchmaker_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clients/data/client_repository.dart';
import '../../clients/presentation/client_list_screen.dart';

// Owner, 29 Dec 2026: "My work" on the dashboard, the same as the website's
// NC dashboard (App\Support\NcStats on the backend): a period like Google
// Analytics (Today, Yesterday, This week, Last week, ... or own dates), a
// tile per number compared with the period before, and a tap opens the
// clients behind it. Labels and help come translated from the server.

typedef MyWorkRange = ({String key, String? from, String? to});

final myWorkRangeProvider = StateProvider<MyWorkRange>((ref) => (key: 'today', from: null, to: null));

/// null when the backend is older than /matchmaker/overview.
final myWorkProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final range = ref.watch(myWorkRangeProvider);
  // Owner, 2 Jan 2027 ("instant today Verified show hona chahy"): fetch again
  // when the app comes back to the screen, and every 2 minutes while it is
  // on screen, so a client verified by the office shows without pulling down.
  final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
  final timer = Timer(const Duration(minutes: 2), () {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) ref.invalidateSelf();
  });
  ref.onDispose(() {
    timer.cancel();
    listener.dispose();
  });
  try {
    return await ref.watch(clientRepositoryProvider).overview(range: range.key, from: range.from, to: range.to);
  } on ApiException catch (e) {
    if (e.statusCode == 404 || e.statusCode == 403) return null;
    rethrow;
  }
});

Color hexColor(String? hex, Color fallback) {
  final h = (hex ?? '').replaceFirst('#', '');
  if (h.length != 6) return fallback;
  final v = int.tryParse(h, radix: 16);
  return v == null ? fallback : Color(0xFF000000 | v);
}

String _shortDate(String? iso) {
  final d = iso == null ? null : DateTime.tryParse(iso);
  if (d == null) return '';
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${months[d.month - 1]}';
}

String _dates(String? from, String? to) {
  final a = _shortDate(from);
  final b = _shortDate(to);
  return a == b ? a : '$a – $b';
}

class MyWorkCard extends ConsumerWidget {
  const MyWorkCard({super.key});

  void _openClients(BuildContext context, WidgetRef ref, String status) {
    ref.read(clientListFilterProvider.notifier).state = (status: status, search: '');
    context.go('/clients');
  }

  Future<void> _pickCustom(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      initialDateRange: DateTimeRange(start: now.subtract(const Duration(days: 6)), end: now),
    );
    if (picked == null) return;
    String d(DateTime x) => '${x.year}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
    ref.read(myWorkRangeProvider.notifier).state = (key: 'custom', from: d(picked.start), to: d(picked.end));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(myWorkProvider);
    final range = ref.watch(myWorkRangeProvider);
    final data = async.valueOrNull;

    if (!async.isLoading && data == null && async.error == null) return const SizedBox.shrink();

    final ranges = (data?['ranges'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ??
        [
          {'key': 'today', 'label': l10n.myWorkToday},
        ];
    final r = data?['range'] is Map ? Map<String, dynamic>.from(data!['range'] as Map) : const <String, dynamic>{};
    final period = (data?['period'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? const [];
    final target = data?['target'] is Map ? Map<String, dynamic>.from(data!['target'] as Map) : const <String, dynamic>{};
    final verified = period.firstWhere((p) => p['key'] == 'verified', orElse: () => const {'count': 0});
    final goal = ((target['daily'] as num?) ?? 0).toInt() * ((target['days'] as num?) ?? 1).toInt();
    final done = (verified['count'] as num?)?.toInt() ?? 0;

    String metricStatus(String metric) =>
        ClientRepository.metricFilter(metric, range.key, from: range.key == 'custom' ? r['from_date'] as String? : null, to: range.key == 'custom' ? r['to_date'] as String? : null);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text('📊', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.myWorkTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
                if (r.isNotEmpty)
                  Text(_dates(r['from_date'] as String?, r['to_date'] as String?),
                      style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final x in ranges)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        label: Text(x['label'] as String? ?? ''),
                        selected: range.key == x['key'],
                        selectedColor: MatchmakerTheme.plum,
                        labelStyle: TextStyle(color: range.key == x['key'] ? Colors.white : null, fontWeight: FontWeight.w700),
                        onSelected: (_) => x['key'] == 'custom'
                            ? _pickCustom(context, ref)
                            : ref.read(myWorkRangeProvider.notifier).state = (key: x['key'] as String, from: null, to: null),
                      ),
                    ),
                ],
              ),
            ),
            if (async.isLoading) const LinearProgressIndicator(minHeight: 2, color: MatchmakerTheme.plum),
            if (async.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(async.error is ApiException ? (async.error as ApiException).displayMessage : l10n.errorGeneric,
                    style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600)),
              ),
            if (r.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l10n.myWorkComparedWith(_dates(r['prev_from_date'] as String?, r['prev_to_date'] as String?)),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ),
            if (goal > 0) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: Text(l10n.myWorkVerifiedTarget, style: const TextStyle(fontWeight: FontWeight.w700))),
                  Text('$done / $goal', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF059669))),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (done / goal).clamp(0, 1).toDouble(),
                  minHeight: 10,
                  backgroundColor: Colors.green.shade50,
                  color: const Color(0xFF059669),
                ),
              ),
              Text(l10n.myWorkTargetPerDay((target['daily'] as num?)?.toInt() ?? 0), style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            ],
            if (period.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.myWorkWhatHappened, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              Text(l10n.dashTapToSee, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.05,
                children: [
                  for (final p in period)
                    MetricTile(
                      metric: p,
                      onTap: p['opens_list'] == true ? () => _openClients(context, ref, metricStatus(p['key'] as String)) : null,
                    ),
                ],
              ),
            ],
            // Owner, 1 Jan 2027: "right now" moved up into "My leads"
            // (MyLeadsNowCard); this card shows the period's work only.
          ],
        ),
      ),
    );
  }
}

/// Owner, 1 Jan 2027 ("aik hi section"): the old four lead boxes and the
/// "right now" chips were the same numbers twice. One "My leads" card now:
/// every status with its count (Active batches too); a tap opens the list.
class MyLeadsNowCard extends ConsumerWidget {
  const MyLeadsNowCard({super.key});

  void _open(BuildContext context, WidgetRef ref, String status) {
    ref.read(clientListFilterProvider.notifier).state = (status: status, search: '');
    context.go('/clients');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final data = ref.watch(myWorkProvider).valueOrNull;
    final now = data?['now'] is Map ? Map<String, dynamic>.from(data!['now'] as Map) : const <String, dynamic>{};
    if (now.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('👥 ${l10n.dashMyLeads}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            Text(l10n.dashTapToSee, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _NowChip(label: l10n.clientsAll, count: now['total'], bg: MatchmakerTheme.plum, fg: Colors.white, onTap: () => _open(context, ref, '')),
                _NowChip(label: '⏰ ${l10n.clientsCallsDue}', count: now['calls_due_today'], bg: Colors.red.shade600, fg: Colors.white,
                    onTap: () => _open(context, ref, ClientRepository.dueFilter)),
                for (final s in (now['statuses'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)))
                  _NowChip(
                    label: s['label'] as String? ?? '',
                    count: s['count'],
                    bg: hexColor(s['bg'] as String?, Colors.grey.shade200),
                    fg: hexColor(s['fg'] as String?, Colors.black87),
                    onTap: () => _open(context, ref, s['key'] as String),
                  ),
                if (now['active_batches'] != null)
                  _NowChip(label: '📦 ${l10n.statActiveBatches}', count: now['active_batches'], bg: MatchmakerTheme.gold, fg: Colors.white,
                      onTap: () => _open(context, ref, ClientRepository.activeBatchesFilter)),
              ],
            ),
            if (((now['overdue'] as num?) ?? 0) > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.myWorkOverdue((now['overdue'] as num).toInt()),
                    style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
  }
}

class MetricTile extends StatelessWidget {
  final Map<String, dynamic> metric;
  final VoidCallback? onTap;
  const MetricTile({super.key, required this.metric, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = hexColor(metric['color'] as String?, MatchmakerTheme.plum);
    final change = metric['change_percent'] as num?;
    final previous = (metric['previous'] as num?)?.toInt() ?? 0;
    final changeText = change == null
        ? l10n.myWorkBefore(previous)
        : '${change > 0 ? '▲' : (change < 0 ? '▼' : '•')} ${change.abs()}%  ·  ${l10n.myWorkBefore(previous)}';

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(metric['icon'] as String? ?? '', style: const TextStyle(fontSize: 18)),
                  const Spacer(),
                  if (onTap != null) const Icon(Icons.chevron_right, color: Colors.white70, size: 18),
                ],
              ),
              Text('${metric['count'] ?? 0}', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, height: 1.1)),
              Text(metric['label'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
              Text(changeText, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Expanded(
                child: Text(metric['help'] as String? ?? '', maxLines: 3, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NowChip extends StatelessWidget {
  final String label;
  final Object? count;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  const _NowChip({required this.label, required this.count, required this.bg, required this.fg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text('$label  ${count ?? 0}', style: TextStyle(color: fg, fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}
