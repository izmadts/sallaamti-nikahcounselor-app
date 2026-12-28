import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/api/api_exception.dart';
import '../../auth/state/auth_controller.dart';
import '../data/attendance_repository.dart';

final attendanceRepositoryProvider = Provider((ref) => AttendanceRepository(ref.watch(apiClientProvider)));

/// Online / Break / Offline and today's figures, or null when the backend
/// is older than these endpoints (or nobody is signed in).
final FutureProvider<Map<String, dynamic>?> presenceProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final userId = ref.watch(authControllerProvider.select((s) => s.user?.id));
  if (userId == null) return null;
  try {
    final data = await ref.watch(attendanceRepositoryProvider).presence();
    ref.read(activityTrackerProvider).presence = data['state'] as String? ?? 'offline';
    return data;
  } on ApiException catch (e) {
    // 404: older backend. 403: not a counselor (yet), e.g. an applicant.
    if (e.statusCode == 404 || e.statusCode == 403) return null;
    rethrow;
  }
});

final Provider<ActivityTracker> activityTrackerProvider = Provider<ActivityTracker>((ref) {
  final tracker = ActivityTracker(ref.watch(attendanceRepositoryProvider));
  // Back in the app (after a call, or a while away): the server may have
  // switched them Offline meanwhile.
  tracker.onResume = () => ref.invalidate(presenceProvider);
  ref.onDispose(tracker.dispose);
  return tracker;
});

/// Keeps the counselor's app activity (foreground/background, opened leads)
/// while they are Online or on Break, and sends it every 15 minutes, when
/// the app goes to the back, or when they go Offline. Kept in a small file,
/// so nothing is lost without internet or when the app is closed.
class ActivityTracker {
  final AttendanceRepository _repo;
  String presence = 'offline';
  VoidCallback? onResume;

  final List<Map<String, dynamic>> _queue = [];
  Timer? _timer;
  AppLifecycleListener? _listener;
  bool _flushing = false;
  bool _disabled = false;

  static const _maxKept = 500;
  static const _perUpload = 200;

  ActivityTracker(this._repo) {
    _listener = AppLifecycleListener(
      onResume: () {
        add('app_foreground');
        onResume?.call();
      },
      onPause: () {
        add('app_background');
        flush();
      },
    );
    _timer = Timer.periodic(const Duration(minutes: 15), (_) => flush());
    _restore();
  }

  void dispose() {
    _timer?.cancel();
    _listener?.dispose();
  }

  bool get _recording => !_disabled && presence != 'offline';

  void add(String type, {int? leadId, Map<String, dynamic>? meta}) {
    if (!_recording) return;
    _queue.add({
      'type': type,
      if (leadId != null) 'lead_id': leadId,
      'happened_at': DateTime.now().toUtc().toIso8601String(),
      if (meta != null && meta.isNotEmpty) 'meta': meta,
    });
    if (_queue.length > _maxKept) _queue.removeRange(0, _queue.length - _maxKept);
    _persist();
  }

  Future<void> flush() async {
    if (_flushing || _queue.isEmpty) return;
    _flushing = true;
    try {
      while (_queue.isNotEmpty) {
        final batch = _queue.take(_perUpload).toList();
        try {
          await _repo.uploadActivity(batch);
        } on ApiException catch (e) {
          // An older backend: stop collecting. A rejected batch is dropped
          // rather than tried for ever. Anything else (no internet, a
          // server error) waits for the next try.
          if (e.statusCode == 404) {
            _disabled = true;
            _queue.clear();
          } else if (e.statusCode == 422) {
            _queue.removeRange(0, batch.length);
            continue;
          }
          break;
        }
        _queue.removeRange(0, batch.length);
      }
    } catch (_) {
      // Keep the events for the next try.
    } finally {
      _flushing = false;
      _persist();
    }
  }

  Future<File?> _file() async {
    try {
      final dir = await getApplicationSupportDirectory();
      return File('${dir.path}/nc_activity_queue.json');
    } catch (_) {
      return null;
    }
  }

  Future<void> _persist() async {
    final f = await _file();
    if (f == null) return;
    try {
      await f.writeAsString(jsonEncode(_queue));
    } catch (_) {}
  }

  Future<void> _restore() async {
    final f = await _file();
    if (f == null || !await f.exists()) return;
    try {
      final saved = jsonDecode(await f.readAsString());
      if (saved is List) {
        _queue.insertAll(0, saved.whereType<Map>().map((e) => Map<String, dynamic>.from(e)));
      }
    } catch (_) {}
  }
}
