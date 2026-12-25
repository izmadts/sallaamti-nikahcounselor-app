import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../auth/state/auth_controller.dart';

class AppNotification {
  final String id;
  final String? type;
  final String? message;
  final String? url;
  // The notice's own ids (lead_id …), for opening the exact client.
  final Map<String, dynamic> data;
  final bool read;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    this.type,
    this.message,
    this.url,
    this.data = const {},
    required this.read,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        type: json['type'] as String?,
        message: json['message'] as String?,
        url: json['url'] as String?,
        data: json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : const {},
        read: json['read'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class NotificationRepository {
  final ApiClient _client;
  NotificationRepository(this._client);

  Future<({List<AppNotification> notifications, int unreadCount})> index() async {
    final data = await _client.get('/matchmaker/notifications');
    return (
      notifications: (data['notifications'] as List).map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      unreadCount: data['unread_count'] as int? ?? 0,
    );
  }

  Future<int> unreadCount() async {
    final data = await _client.get('/matchmaker/notifications/unread-count');
    return data['unread_count'] as int? ?? 0;
  }

  Future<void> markRead(String id) => _client.post('/matchmaker/notifications/$id/read');

  Future<void> markAllRead() => _client.post('/matchmaker/notifications/read-all');
}

final notificationRepositoryProvider = Provider((ref) => NotificationRepository(ref.watch(apiClientProvider)));

// A single fetch only reflects reality at the moment BrandTopBar happened
// to mount — a push arriving while the counselor is just sitting on a
// screen would otherwise leave the badge stale until some unrelated
// navigation re-triggered it. Polling keeps it honest without needing to
// wire the FCM foreground handler (a plain top-level function, outside the
// widget tree) into Riverpod's provider graph just for this.
final unreadNotificationCountProvider = StreamProvider.autoDispose<int>((ref) async* {
  final repo = ref.watch(notificationRepositoryProvider);
  // Every 20 s from each open phone was the biggest single source of
  // requests on the shared host (Dec 2026), so check every 90 s and only
  // while the app is on screen. Opening the notifications list still
  // refreshes right away.
  while (true) {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) {
      try {
        yield await repo.unreadCount();
      } catch (_) {
        // Transient network hiccup — keep the last-known count on screen and
        // just try again next tick rather than surfacing an error state for
        // what's a minor badge number.
      }
    }
    await Future.delayed(const Duration(seconds: 90));
  }
});

final notificationsListProvider = FutureProvider.autoDispose((ref) => ref.watch(notificationRepositoryProvider).index());
