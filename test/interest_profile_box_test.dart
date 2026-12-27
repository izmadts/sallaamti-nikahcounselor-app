import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:matchmaker_app/features/interests/presentation/interests_screen.dart';
import 'package:matchmaker_app/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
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
  testWidgets('the interest sender box shows their details and a profile button', (tester) async {
    await tester.pumpWidget(_wrap(const OtherProfileBox(profile: {
      'id': 9,
      'age': 27,
      'city': 'Multan',
      'sect': 'Sunni',
      'marital_status': 'never_married',
      'education': 'Masters',
      'profession': 'Teacher',
      'verification_status': 'verified',
    })));
    await tester.pumpAndSettle();

    expect(find.text('27 yrs · Multan'), findsOneWidget);
    expect(find.text('Sunni · Never married'), findsOneWidget);
    expect(find.text('Masters · Teacher'), findsOneWidget);
    expect(find.text('✓ Verified'), findsOneWidget);
    expect(find.text('View profile'), findsOneWidget);
  });

  testWidgets('in Urdu, with only age and city', (tester) async {
    await tester.pumpWidget(_wrap(const OtherProfileBox(profile: {'id': 3, 'age': 30, 'city': 'Lahore'}), locale: const Locale('ur')));
    await tester.pumpAndSettle();

    expect(find.text('30 سال · Lahore'), findsOneWidget);
    expect(find.text('پروفائل دیکھیں'), findsOneWidget);
    expect(find.text('✓ تصدیق شدہ'), findsNothing);
  });
}
