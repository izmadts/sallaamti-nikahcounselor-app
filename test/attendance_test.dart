import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:matchmaker_app/core/push/notification_route_resolver.dart';
import 'package:matchmaker_app/features/attendance/presentation/presence_card.dart';
import 'package:matchmaker_app/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child) => ProviderScope(
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

void main() {
  test('the "still working?" push opens Today', () {
    expect(resolveNotificationRoute(type: 'nc_inactivity'), '/dashboard');
  });

  testWidgets("today's figures show given, touched, verified out of target and follow-ups", (tester) async {
    await tester.pumpWidget(_wrap(const TodayFigures(today: {
      'leads_assigned': 7,
      'leads_touched': 12,
      'verified_count': 3,
      'target': 10,
      'follow_ups_due': 4,
    })));
    await tester.pumpAndSettle();

    expect(find.text('7'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('3/10'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Verified today'), findsOneWidget);
  });
}
