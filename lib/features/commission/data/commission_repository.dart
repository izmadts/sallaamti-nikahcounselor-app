import '../../../core/api/api_client.dart';

class CommissionRepository {
  final ApiClient _client;
  CommissionRepository(this._client);

  Future<Map<String, dynamic>> index() => _client.get('/matchmaker/commissions');

  /// Withdrawals (owner, 1 Jan 2027): once approved commission reaches the
  /// minimum the admin set, the counselor asks for it. 404 on an older backend.
  Future<Map<String, dynamic>> withdrawals() => _client.get('/matchmaker/withdrawals');

  Future<Map<String, dynamic>> requestWithdrawal({String? method, String? accountTitle, String? accountNumber, String? bankName}) =>
      _client.post('/matchmaker/withdrawals', data: {
        if (method != null) 'payout_method': method,
        if (accountTitle != null && accountTitle.isNotEmpty) 'payout_account_title': accountTitle,
        if (accountNumber != null && accountNumber.isNotEmpty) 'payout_account_number': accountNumber,
        if (bankName != null && bankName.isNotEmpty) 'payout_bank_name': bankName,
      });
}
