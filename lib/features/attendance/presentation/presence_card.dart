import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clients/data/client_repository.dart';
import '../../clients/presentation/client_list_screen.dart';
import '../state/attendance_providers.dart';
import 'daily_report_sheet.dart';

// Owner, 28 Dec 2026 (NC attendance, Hissa 1): Online / Break / Offline at
// the top of "Today", like a rider app, and today's own figures under it.
// The first press shows how activity is recorded; nothing is recorded
// before the counselor accepts. An office counselor's location is read
// once, when they press Online (office check), never in the background.
class PresenceCard extends ConsumerStatefulWidget {
  const PresenceCard({super.key});

  @override
  ConsumerState<PresenceCard> createState() => _PresenceCardState();
}

class _PresenceCardState extends ConsumerState<PresenceCard> {
  bool _busy = false;
  String? _error;

  static const _colors = {
    'online': Color(0xFF059669),
    'break': Color(0xFFD97706),
    'offline': Color(0xFF6B7280),
  };

  Future<void> _go(Map<String, dynamic> presence, String state) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _error = null);

    String? reason;
    if (state == 'break') {
      reason = await _pickBreakReason(presence);
      if (reason == null) return;
    }

    var consent = false;
    if (presence['consent_needed'] == true) {
      if (!mounted) return;
      consent = await _askConsent(presence['consent_text'] as String? ?? l10n.attendanceConsentText) ?? false;
      if (!consent) return;
    }

    double? lat;
    double? lng;
    if (state == 'online' && presence['state'] == 'offline' && presence['needs_location'] == true) {
      final pos = await _location();
      if (pos == null) {
        setState(() => _error = l10n.attendanceLocationNeeded);
        return;
      }
      lat = pos.latitude;
      lng = pos.longitude;
    }

    // Owner, 1 Jan 2027: today's report goes before Offline.
    if (state == 'offline') {
      try {
        if (!await ensureDailyReport(context, ref)) return;
      } on ApiException catch (e) {
        setState(() => _error = e.displayMessage);
        return;
      } catch (_) {
        setState(() => _error = l10n.errorGeneric);
        return;
      }
    }

    final tracker = ref.read(activityTrackerProvider);
    if (state == 'offline') await tracker.flush();

    setState(() => _busy = true);
    try {
      final res = await ref.read(attendanceRepositoryProvider).setPresence(state, reason: reason, consent: consent, lat: lat, lng: lng);
      tracker.presence = res['state'] as String? ?? state;
      ref.invalidate(presenceProvider);
      final message = res['message'] as String?;
      if (mounted && message != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } on ApiException catch (e) {
      setState(() => _error = e.displayMessage);
    } catch (_) {
      setState(() => _error = l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Position?> _location() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool?> _askConsent(String text) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.shield_outlined, color: Color(0xFF059669)),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.attendanceConsentTitle)),
        ]),
        content: Text(text, style: const TextStyle(height: 1.4)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.attendanceNotNow)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF059669)),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.attendanceIUnderstand),
          ),
        ],
      ),
    );
  }

  Future<String?> _pickBreakReason(Map<String, dynamic> presence) {
    final l10n = AppLocalizations.of(context)!;
    final reasons = (presence['break_reasons'] as List? ?? const [])
        .whereType<Map>()
        .map((r) => (value: r['value'] as String, label: r['label'] as String? ?? r['value'] as String))
        .toList();
    const icons = {'namaz': Icons.mosque_outlined, 'khana': Icons.restaurant_rounded, 'zaati': Icons.person_outline};
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.attendanceBreakWhy, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              for (final r in reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      minimumSize: const Size.fromHeight(52),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    icon: Icon(icons[r.value] ?? Icons.free_breakfast_outlined),
                    label: Text(r.label),
                    onPressed: () => Navigator.pop(context, r.value),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(presenceProvider);
    final presence = async.valueOrNull;
    if (presence == null) return const SizedBox.shrink();

    final state = presence['state'] as String? ?? 'offline';
    final color = _colors[state] ?? _colors['offline']!;
    final reasonLabel = (presence['break_reasons'] as List? ?? const [])
        .whereType<Map>()
        .firstWhere((r) => r['value'] == presence['break_reason'], orElse: () => const {})['label'] as String?;
    final (title, sub) = switch (state) {
      'online' => (l10n.attendanceYouAreOnline, l10n.attendanceOnlineSub),
      'break' => (l10n.attendanceOnBreak, reasonLabel ?? ''),
      _ => (l10n.attendanceYouAreOffline, l10n.attendanceOfflineSub),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      state == 'online' ? Icons.radio_button_checked : (state == 'break' ? Icons.free_breakfast_rounded : Icons.power_settings_new_rounded),
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                          if (sub.isNotEmpty) Text(sub, style: const TextStyle(color: Colors.white, fontSize: 13)),
                        ],
                      ),
                    ),
                    if (_busy) const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StateButton(label: l10n.attendanceOnline, icon: Icons.play_arrow_rounded, color: _colors['online']!, enabled: !_busy && state != 'online', onTap: () => _go(presence, 'online')),
                    const SizedBox(width: 8),
                    _StateButton(label: l10n.attendanceBreak, icon: Icons.free_breakfast_rounded, color: _colors['break']!, enabled: !_busy && state != 'offline', onTap: () => _go(presence, 'break')),
                    const SizedBox(width: 8),
                    _StateButton(label: l10n.attendanceOffline, icon: Icons.stop_rounded, color: _colors['offline']!, enabled: !_busy && state != 'offline', onTap: () => _go(presence, 'offline')),
                  ],
                ),
              ],
            ),
          ),
          if (_error != null)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.shade200)),
              child: Text(_error!, style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w600)),
            ),
          // Today's figures now sit in "My work" right below (29 Dec 2026).
        ],
      ),
    );
  }
}

class _StateButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;
  const _StateButton({required this.label, required this.icon, required this.color, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: 46,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: color,
            disabledBackgroundColor: Colors.white.withValues(alpha: 0.35),
            disabledForegroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          icon: Icon(icon, size: 20),
          label: FittedBox(child: Text(label)),
          onPressed: enabled ? onTap : null,
        ),
      ),
    );
  }
}

/// Today's own figures: leads given, touched, verified X/target, follow-ups left.
class TodayFigures extends ConsumerWidget {
  final Map<String, dynamic> today;
  const TodayFigures({super.key, required this.today});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    int n(String k) => (today[k] as num?)?.toInt() ?? 0;

    void openList(String filter) {
      ref.read(clientListFilterProvider.notifier).state = (status: filter, search: '');
      context.go('/clients');
    }

    final tiles = [
      (l10n.todayLeadsGiven, '${n('leads_assigned')}', Colors.indigo.shade500, () => openList(ClientRepository.todayAssignedFilter)),
      (l10n.todayLeadsTouched, '${n('leads_touched')}', Colors.lightBlue.shade700, null),
      (l10n.todayVerified, '${n('verified_count')}/${n('target')}', Colors.green.shade700, null),
      (l10n.todayFollowUpsLeft, '${n('follow_ups_due')}', Colors.red.shade600, () => openList(ClientRepository.dueFilter)),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          for (final (i, (label, value, color, onTap)) in tiles.indexed) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Material(
                color: color,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Column(
                      children: [
                        FittedBox(child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800))),
                        const SizedBox(height: 2),
                        Text(label, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
