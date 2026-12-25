import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/generated/app_localizations.dart';

// A client's phone number (owner, 24 Dec 2026): tap the number to copy it,
// or the green button to open their WhatsApp chat straight away. The NC
// web panel (x-phone-actions) does the same two things.
//
// Owner, 25 Dec 2026 ("NC koi fraud na kar paye"): on a lead, pass
// [onContact]. Then the number shows as the server sends it in
// `phone_display` (masked, 0345•••4567, for a plain counselor), there is
// no copy, and the Call / WhatsApp buttons report each tap to the server
// (POST clients/{lead}/contact), so the office sees every contact.
class PhoneActions extends StatelessWidget {
  final String phone;
  final bool large;
  final String? display;
  final void Function(String action)? onContact;
  const PhoneActions({super.key, required this.phone, this.large = false, this.display, this.onContact});

  // Same rule as the backend's normalize_whatsapp_number(): digits only,
  // a local 03xx number becomes 923xx.
  static String whatsappDigits(String phone) {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) digits = '92${digits.substring(1)}';
    return digits;
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: phone.replaceAll(RegExp(r'[\s-]'), '')));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.phoneCopied), duration: const Duration(seconds: 1)),
      );
    }
  }

  Future<void> _openWhatsapp(BuildContext context) async {
    onContact?.call('whatsapp');
    final uri = Uri.parse('https://wa.me/${whatsappDigits(phone)}');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.whatsappOpenFailed)));
    }
  }

  Future<void> _call(BuildContext context) async {
    onContact?.call('call');
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), ''));
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.callOpenFailed)));
    }
  }

  Widget _pill({required Color color, required IconData icon, required String label, required VoidCallback onTap, required double fontSize}) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: large ? 14 : 10, vertical: large ? 8 : 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: fontSize + 1, color: Colors.white),
              const SizedBox(width: 5),
              Text(label, style: TextStyle(fontSize: fontSize - 1, fontWeight: FontWeight.w700, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fontSize = large ? 16.0 : 13.5;
    final logged = onContact != null;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        if (logged)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text(display ?? phone, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: Colors.grey.shade800)),
          )
        else
          Tooltip(
            message: l10n.phoneTapToCopy,
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => _copy(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.call_rounded, size: fontSize + 2, color: Colors.grey.shade700),
                    const SizedBox(width: 4),
                    Text(phone, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: Colors.grey.shade800)),
                    const SizedBox(width: 4),
                    Icon(Icons.copy_rounded, size: fontSize, color: Colors.grey.shade500),
                  ],
                ),
              ),
            ),
          ),
        if (logged)
          _pill(color: const Color(0xFF0D6B6B), icon: Icons.call_rounded, label: l10n.callButton, onTap: () => _call(context), fontSize: fontSize),
        _pill(color: const Color(0xFF25D366), icon: Icons.chat_rounded, label: 'WhatsApp', onTap: () => _openWhatsapp(context), fontSize: fontSize),
      ],
    );
  }
}
