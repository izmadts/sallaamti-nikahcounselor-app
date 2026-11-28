import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../auth/state/auth_controller.dart';

class DashboardData {
  final Map<String, int> stats;
  final List<Map<String, dynamic>> followUps;
  final List<Map<String, dynamic>> recentActivity;

  // "Aaj ka kaam" — each open client's one next step (call / register /
  // verify / requirements / package / shortlist / send), already ordered by
  // the backend (Api\V1\Matchmaker\DashboardController::todaysTasks()).
  // Empty against an older backend that doesn't send it yet.
  final List<Map<String, dynamic>> tasks;

  // Customer service's WhatsApp number — the counselor's verification
  // representative. Null against an older backend; see
  // representative_contact.dart for the fallback.
  final String? supportWhatsapp;

  DashboardData({
    required this.stats,
    required this.followUps,
    required this.recentActivity,
    this.tasks = const [],
    this.supportWhatsapp,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        stats: Map<String, dynamic>.from(json['stats'] as Map).map((k, v) => MapEntry(k, v as int)),
        followUps: List<Map<String, dynamic>>.from((json['follow_ups'] as List).map((e) => Map<String, dynamic>.from(e as Map))),
        recentActivity: List<Map<String, dynamic>>.from((json['recent_activity'] as List).map((e) => Map<String, dynamic>.from(e as Map))),
        tasks: List<Map<String, dynamic>>.from(((json['tasks'] as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map))),
        supportWhatsapp: (json['support'] as Map?)?['whatsapp_number'] as String?,
      );
}

class DashboardRepository {
  final ApiClient _client;
  DashboardRepository(this._client);

  Future<DashboardData> fetch() async {
    final data = await _client.get('/matchmaker/dashboard');
    return DashboardData.fromJson(data);
  }
}

final dashboardRepositoryProvider = Provider((ref) => DashboardRepository(ref.watch(apiClientProvider)));

// Declared here (not in the Dashboard screen file) so BrandTopBar — shown
// on every shell screen, not just Dashboard — can watch it too, e.g. for
// the notification bell's follow-ups-due badge, without an import cycle.
final dashboardProvider = FutureProvider.autoDispose((ref) => ref.watch(dashboardRepositoryProvider).fetch());
