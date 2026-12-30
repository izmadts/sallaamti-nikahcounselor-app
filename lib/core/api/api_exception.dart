// 30 Dec 2026: the hosting server's firewall (Imunify360 bot-protection)
// sometimes stops a request before it reaches Sallaamti and answers with
// its own English text. Shown as a clear message instead.
bool isFirewallBlock(dynamic data) {
  final text = (data is Map ? (data['message'] ?? data['error'] ?? '') : (data ?? '')).toString().toLowerCase();
  return text.contains('imunify') || text.contains('bot-protection') || text.contains('ips used for automation');
}

String firewallMessage({bool urdu = false}) => urdu
    ? 'سرور کی سیکیورٹی نے یہ درخواست روک دی۔ چند منٹ بعد یا وائی فائی / دوسرے انٹرنیٹ پر دوبارہ کوشش کریں۔ مسئلہ رہے تو ہمیں واٹس ایپ کریں۔'
    : 'The server\'s security check stopped this request. Please try again in a few minutes, or on Wi-Fi / another internet. If it keeps happening, message us on WhatsApp.';

// Wraps every failure shape the Laravel API can hand back so screens never
// have to parse a Dio error directly — they just show `message`, and forms
// can additionally look up `fieldErrors['email']` etc. for inline field
// feedback (standing project rule: every form shows real validation
// feedback, never fails silently).
class ApiException implements Exception {
  final String message;
  final Map<String, List<String>> fieldErrors;
  final int? statusCode;

  ApiException({required this.message, this.fieldErrors = const {}, this.statusCode});

  String? firstErrorFor(String field) => fieldErrors[field]?.first;

  // Laravel's top-level `message` on a 422 is a generic "The given data
  // was invalid." — the actually useful, specific text is the first field
  // error.
  String get displayMessage {
    if (fieldErrors.isNotEmpty) {
      return fieldErrors.values.first.first;
    }
    return message;
  }

  factory ApiException.network() => ApiException(message: 'Couldn\'t connect. Check your internet connection.');

  factory ApiException.fromResponseData(dynamic data, int? statusCode) {
    if (isFirewallBlock(data)) {
      return ApiException(message: firewallMessage(urdu: true), statusCode: statusCode);
    }
    if (data is Map) {
      final message = data['message']?.toString() ?? 'Something went wrong. Please try again.';
      final rawErrors = data['errors'];
      final fieldErrors = <String, List<String>>{};

      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          if (value is List) {
            fieldErrors[key.toString()] = value.map((e) => e.toString()).toList();
          }
        });
      }

      return ApiException(message: message, fieldErrors: fieldErrors, statusCode: statusCode);
    }

    return ApiException(message: 'Something went wrong. Please try again.', statusCode: statusCode);
  }
}
