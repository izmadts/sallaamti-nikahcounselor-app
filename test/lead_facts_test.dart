import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:matchmaker_app/l10n/generated/app_localizations.dart';
import 'package:matchmaker_app/shared/widgets/lead_facts.dart';
import 'package:matchmaker_app/shared/widgets/status_chip.dart';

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

// Owner, 29 Dec 2026: NCs see the admin's lead facts; Wrong Number and
// Not Interested are no longer statuses.
void main() {
  test('Wrong Number and Not Interested are not offered any more', () {
    expect(StatusChip.leadStatuses, isNot(contains('not_interested')));
    expect(StatusChip.leadStatuses, isNot(contains('number_not_valid')));
    expect(StatusChip.leadStatuses.last, 'closed');
  });

  testWidgets('the lead facts from the server are shown', (tester) async {
    await tester.pumpWidget(_wrap(const LeadFacts(full: true, client: {
      'source': 'facebook',
      'created_at': '2026-12-28T10:00:00+05:00',
      'facts': {
        'stage': {'key': 'account', 'icon': '👤', 'label': 'Account made, no profile yet', 'bg': '#cffafe', 'fg': '#155e75', 'percent': null},
        'profile': {'id': 12, 'fee_due': false, 'fee_sent': true},
        'city': 'Multan',
        'who': 'Beti',
        'created_by': 'Office',
        'last_note': 'Call after Asr',
        'journey': 'shortlisted',
        'shortlisted': 3,
      },
    })));
    expect(find.textContaining('Account made, no profile yet'), findsOneWidget);
    expect(find.text('Make profile'), findsOneWidget);
    expect(find.textContaining('Fee sent'), findsOneWidget);
    expect(find.textContaining('Shortlisted (3)'), findsOneWidget);
    expect(find.textContaining('Multan · Beti · Facebook'), findsOneWidget);
    expect(find.textContaining('Office'), findsOneWidget);
    expect(find.textContaining('Call after Asr'), findsOneWidget);
  });

  testWidgets('an older backend without facts shows nothing', (tester) async {
    await tester.pumpWidget(_wrap(const LeadFacts(client: {'name': 'X'})));
    expect(find.byType(Wrap), findsNothing);
  });
}
