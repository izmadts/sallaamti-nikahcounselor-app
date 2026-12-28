import '../../../core/api/api_client.dart';

// NC attendance (owner, 28 Dec 2026, Hissa 1): Online / Break / Offline,
// the activity upload and today's figures. An older backend without these
// endpoints answers 404; the screens then simply leave them out.
class AttendanceRepository {
  final ApiClient _client;
  AttendanceRepository(this._client);

  Future<Map<String, dynamic>> presence() => _client.get('/matchmaker/presence');

  Future<Map<String, dynamic>> setPresence(String state, {String? reason, bool consent = false, double? lat, double? lng}) =>
      _client.post('/matchmaker/presence', data: {
        'state': state,
        if (reason != null) 'reason': reason,
        if (consent) 'consent': true,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      });

  Future<Map<String, dynamic>> uploadActivity(List<Map<String, dynamic>> events) =>
      _client.post('/matchmaker/activity/batch', data: {'events': events});
}
