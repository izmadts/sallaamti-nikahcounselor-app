import 'dart:io';

import '../../../core/api/api_client.dart';

class ClientRepository {
  final ApiClient _client;
  ClientRepository(this._client);

  // `status` may also be one of the list shortcuts below (not a real lead
  // status): calls due, registered, batches out — the same filters as the
  // dashboard cards. The server sorts by call urgency (most urgent first).
  static const dueFilter = '__due';
  static const registeredFilter = '__registered';
  static const activeBatchesFilter = '__active_batches';
  // Owner, 28 Dec 2026: given to me today / status changed today.
  static const todayAssignedFilter = '__today_assigned';
  static const todayChangedFilter = '__today_changed';
  // Owner, 29 Dec 2026: a "My work" number opens its clients, e.g.
  // verified this week: '__m:verified:this_week' (custom: '__m:x:custom:from:to').
  static const metricPrefix = '__m:';
  static String metricFilter(String metric, String range, {String? from, String? to}) =>
      '$metricPrefix$metric:$range:${from ?? ''}:${to ?? ''}';
  static bool isMetricFilter(String? status) => status != null && status.startsWith(metricPrefix);

  // My requests to reopen a closed lead, with the admin's answer (28 Dec 2026).
  Future<Map<String, dynamic>> reopenRequests() => _client.get('/matchmaker/reopen-requests');

  Future<Map<String, dynamic>> index({String? status, String? search, int page = 1}) {
    final m = isMetricFilter(status) ? status!.substring(metricPrefix.length).split(':') : const <String>[];
    return _client.get('/matchmaker/clients', query: {
        if (m.isNotEmpty) ...{
          'metric': m[0],
          if (m.length > 1 && m[1].isNotEmpty) 'range': m[1],
          if (m.length > 2 && m[2].isNotEmpty) 'from': m[2],
          if (m.length > 3 && m[3].isNotEmpty) 'to': m[3],
        }
        else if (status == dueFilter) 'due': 1
        else if (status == registeredFilter) 'registered': 1
        else if (status == activeBatchesFilter) 'active_batches': 1
        else if (status == todayAssignedFilter) 'today': 'assigned'
        else if (status == todayChangedFilter) 'today': 'changed'
        else if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
      });
  }

  // "My work" (29 Dec 2026): the counselor's numbers for a period.
  Future<Map<String, dynamic>> overview({required String range, String? from, String? to}) =>
      _client.get('/matchmaker/overview', query: {'range': range, if (from != null) 'from': from, if (to != null) 'to': to});

  // Customer service (CR) verify queue: CR checks, the admin verifies.
  Future<Map<String, dynamic>> verifyQueue({int page = 1}) => _client.get('/matchmaker/verify-queue', query: {'page': page});

  Future<Map<String, dynamic>> csrChecked(int profileId, {String? note}) =>
      _client.post('/matchmaker/verify/$profileId/approve', data: {if (note != null && note.isNotEmpty) 'note': note});

  Future<Map<String, dynamic>> csrProblem(int profileId, String reason) =>
      _client.post('/matchmaker/verify/$profileId/reject', data: {'rejection_reason': reason});

  // "Call done? Update": status + next call date + note in one step.
  // A counselor's close (Closed / Not Interested / Wrong Number) needs a
  // reason and becomes a request for the admin: the reply then has
  // close_requested: true and the lead keeps its status (25 Dec 2026).
  Future<Map<String, dynamic>> quickUpdate(int leadId, {required String status, String? nextFollowUpAt, String? callNote, String? closeReason}) =>
      _client.post('/matchmaker/clients/$leadId/quick-update', data: {
        'status': status,
        if (nextFollowUpAt != null) 'next_follow_up_at': nextFollowUpAt,
        if (callNote != null && callNote.isNotEmpty) 'call_note': callNote,
        if (closeReason != null && closeReason.isNotEmpty) 'close_reason': closeReason,
      });

  // Every Call / WhatsApp tap on a client is logged on the server; a New
  // lead turns Contacted on the first one.
  Future<Map<String, dynamic>> logContact(int leadId, String action) =>
      _client.post('/matchmaker/clients/$leadId/contact', data: {'action': action});

  Future<Map<String, dynamic>> create(Map<String, dynamic> fields) => _client.post('/matchmaker/clients', data: fields);

  Future<Map<String, dynamic>> show(int leadId) => _client.get('/matchmaker/clients/$leadId');

  Future<Map<String, dynamic>> update(int leadId, Map<String, dynamic> fields) => _client.patch('/matchmaker/clients/$leadId', data: fields);

  Future<Map<String, dynamic>> saveRequirement(int leadId, {String? notes, required List<Map<String, dynamic>> items}) =>
      _client.post('/matchmaker/clients/$leadId/requirements', data: {'notes': notes, 'items': items});

  Future<Map<String, dynamic>> addToShortlist(int leadId, int nikahProfileId, {String? note}) =>
      _client.post('/matchmaker/clients/$leadId/shortlist', data: {'nikah_profile_id': nikahProfileId, 'note': note});

  Future<void> removeFromShortlist(int leadId, int itemId) => _client.delete('/matchmaker/clients/$leadId/shortlist/$itemId');

  // The consent method is optional since the Consent step was removed
  // (28 Nov 2026) — the backend records it as 'other' when omitted.
  Future<Map<String, dynamic>> finalizeShortlistItem(int leadId, int itemId, {String? method, String? notes}) =>
      _client.post('/matchmaker/clients/$leadId/shortlist/$itemId/finalize', data: {if (method != null) 'method': method, 'notes': notes});

  Future<Map<String, dynamic>> recordConsent(int leadId, {required String consentType, required String method, String? notes}) =>
      _client.post('/matchmaker/clients/$leadId/consents', data: {'consent_type': consentType, 'method': method, 'notes': notes});

  Future<Map<String, dynamic>> requestConsent(int leadId, String consentType) =>
      _client.post('/matchmaker/clients/$leadId/consents/request', data: {'consent_type': consentType});

  Future<Map<String, dynamic>> revokeConsent(int leadId, int consentId) => _client.post('/matchmaker/clients/$leadId/consents/$consentId/revoke');

  Future<Map<String, dynamic>> setLoginPassword(int leadId, String password) => _client
      .post('/matchmaker/clients/$leadId/set-password', data: {'password': password, 'password_confirmation': password});

  Future<Map<String, dynamic>> createBatch(int leadId) => _client.post('/matchmaker/clients/$leadId/proposal-batches');

  Future<Map<String, dynamic>> addProposal(int leadId, int batchId, int candidateProfileId) =>
      _client.post('/matchmaker/clients/$leadId/proposal-batches/$batchId/proposals', data: {'candidate_profile_id': candidateProfileId});

  Future<void> removeProposal(int leadId, int batchId, int proposalId) =>
      _client.delete('/matchmaker/clients/$leadId/proposal-batches/$batchId/proposals/$proposalId');

  Future<Map<String, dynamic>> sendBatch(int leadId, int batchId) => _client.post('/matchmaker/clients/$leadId/proposal-batches/$batchId/send');

  Future<Map<String, dynamic>> submitPackagePayment(
    int leadId, {
    required int nikahPackageId,
    required String paymentMethod,
    String? paymentReference,
    required File screenshot,
  }) =>
      _client.postMultipart(
        '/matchmaker/clients/$leadId/package-payment',
        fields: {
          'nikah_package_id': nikahPackageId,
          'payment_method': paymentMethod,
          'payment_reference': paymentReference,
        },
        files: {'payment_screenshot': screenshot},
      );

  // Deliberately not under /matchmaker/clients/* — this channel is
  // reachable by either party (the client too, from the member app), see
  // Api\V1\NikahHireCounselorController::authorizeLeadParty() on the
  // backend, so it's routed once at the top level instead of duplicated
  // under both apps' own prefixes.
  Future<Map<String, dynamic>> messages(int leadId) => _client.get('/leads/$leadId/messages');

  Future<Map<String, dynamic>> sendMessage(int leadId, String message) =>
      _client.post('/leads/$leadId/messages', data: {'message': message});

  Future<void> reportConversation(int leadId, {required String reason, String? details, int? messageId}) =>
      _client.post('/leads/$leadId/report', data: {
        'reason': reason,
        if (details != null && details.isNotEmpty) 'details': details,
        if (messageId != null) 'lead_client_message_id': messageId,
      });
}
