// Where a counselor notification opens, from either the system push
// (type + data, never a url) or the in-app list (type, data and url).
// Shared by notifications_screen.dart and push_notification_service.dart
// so both always land on the same exact screen (owner, 22 Dec 2026).
library;

// Notices about one client: open that client.
const _clientTypes = {
  'lead_assigned',
  'client_registered',
  'client_hired',
  'consent_responded',
  'mutual_interest',
  'proposal_responded',
  'lead_client_message',
  'proposal_batch_approval_rejected',
};

String? resolveNotificationRoute({String? url, String? type, Map<String, dynamic> data = const {}}) {
  if (_clientTypes.contains(type)) {
    final leadId = int.tryParse(data['lead_id']?.toString() ?? '');
    if (leadId != null) return '/clients/$leadId';
  }
  // Admin's answer on a reopen request (28 Dec 2026): approved opens the
  // client, not approved opens the list with the admin's note.
  if (type == 'lead_reopen_decided') {
    final leadId = int.tryParse(data['lead_id']?.toString() ?? '');
    return data['state'] == 'approved' && leadId != null ? '/clients/$leadId' : '/reopen-requests';
  }
  // Daily "finish your leads" nudge (leads:remind-counselors, 25 Dec 2026).
  if (type == 'leads_batch_assigned' || type == 'leads_reminder') return '/clients';
  // 'Are you still working?' (NC attendance, 28 Dec 2026): back to Today.
  if (type == 'nc_inactivity') return '/dashboard';
  if (type == 'commission_earned') return '/commission';
  if (type == 'level_promoted') return '/performance';
  if (type == 'counselor_certified' || type == 'training_assessment_passed') return '/dashboard';

  // Older rows, and anything not listed above: read the web url.
  if (url == null) return null;
  final uri = Uri.tryParse(url);
  if (uri == null) return null;

  final segments = uri.pathSegments;
  final clientsIndex = segments.indexOf('clients');
  if (clientsIndex != -1 && clientsIndex + 1 < segments.length && int.tryParse(segments[clientsIndex + 1]) != null) {
    return '/clients/${segments[clientsIndex + 1]}';
  }
  if (clientsIndex != -1) return '/clients';
  if (uri.path.contains('performance')) return '/performance';
  if (uri.path.contains('commission')) return '/commission';
  return null;
}
