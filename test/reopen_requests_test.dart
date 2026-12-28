import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:matchmaker_app/core/push/notification_route_resolver.dart';
import 'package:matchmaker_app/features/clients/presentation/reopen_requests_screen.dart';
import 'package:matchmaker_app/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  test('the admin answer opens the client when approved, else the list', () {
    expect(resolveNotificationRoute(type: 'lead_reopen_decided', data: {'lead_id': '749', 'state': 'approved'}), '/clients/749');
    expect(resolveNotificationRoute(type: 'lead_reopen_decided', data: {'lead_id': '749', 'state': 'rejected'}), '/reopen-requests');
  });

  testWidgets('a not-approved request shows the admin note and no open button', (tester) async {
    await tester.pumpWidget(_wrap(const ReopenRequestCard(request: {
      'lead_id': 749,
      'name': 'Abdul Majid',
      'phone_display': '0314•••9877',
      'state': 'rejected',
      'review_note': 'Client asked not to be called',
      'created_at': '2026-12-28T10:00:00Z',
      'can_open': false,
    })));
    await tester.pumpAndSettle();

    expect(find.text('Abdul Majid  #749'), findsOneWidget);
    expect(find.text('✕ Not approved'), findsOneWidget);
    expect(find.text('Admin: Client asked not to be called'), findsOneWidget);
    expect(find.text('Open client'), findsNothing);
  });

  testWidgets('an approved request that is mine can be opened', (tester) async {
    await tester.pumpWidget(_wrap(const ReopenRequestCard(request: {
      'lead_id': 12, 'name': 'Sana', 'state': 'approved', 'can_open': true,
    })));
    await tester.pumpAndSettle();

    expect(find.text('✓ Approved'), findsOneWidget);
    expect(find.text('Open client'), findsOneWidget);
  });
}
