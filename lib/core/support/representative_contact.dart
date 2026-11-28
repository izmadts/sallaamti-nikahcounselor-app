import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/auth/state/auth_controller.dart';
import '../../features/dashboard/data/dashboard_repository.dart';
import '../../l10n/generated/app_localizations.dart';

// Customer service (0339 111 4962) — the counselor's verification
// representative (owner decision, 28 Nov 2026). The live number comes from
// the backend's admin setting (dashboard API `support.whatsapp_number`, the
// same one the member app's support button uses), so changing it in the
// admin panel changes it here too. This is only the fallback for an older
// backend or before the dashboard has loaded.
const kRepresentativeFallbackWhatsapp = '923391114962';

String representativeNumber(WidgetRef ref) {
  final fromServer = ref.read(dashboardProvider).valueOrNull?.supportWhatsapp;
  return (fromServer != null && fromServer.isNotEmpty) ? fromServer : kRepresentativeFallbackWhatsapp;
}

// Opens WhatsApp to customer service with the request already written, so a
// counselor who can't type well only has to press Send. With a client it
// asks for that client's verification + payment (Profile # lets customer
// service find them immediately); without one it's a general help message.
Future<void> contactRepresentative(
  BuildContext context,
  WidgetRef ref, {
  String? clientName,
  int? profileId,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final counselorName = ref.read(authControllerProvider).user?.name ?? '';
  final message = clientName == null
      ? l10n.repMessageGeneral(counselorName)
      : l10n.repMessageVerify(counselorName, clientName, profileId?.toString() ?? '—');

  final uri = Uri.parse('https://wa.me/${representativeNumber(ref)}?text=${Uri.encodeComponent(message)}');
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.whatsappOpenFailed)));
  }
}
