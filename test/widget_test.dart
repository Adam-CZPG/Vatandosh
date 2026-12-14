import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vatandosh/data/models.dart';
import 'package:vatandosh/screens/login_screen.dart';

void main() {
  testWidgets('Kirish ekrani: ro\'yxatdan o\'tish rejimida ism maydoni chiqadi', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Ism va familiya'), findsNothing);

    await tester.tap(find.text('Ro\'yxatdan o\'tish').first);
    await tester.pumpAndSettle();
    expect(find.text('Ism va familiya'), findsOneWidget);
  });

  testWidgets('Bo\'sh forma yuborilmaydi', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.widgetWithText(FilledButton, 'Kirish'));
    await tester.pump();
    expect(find.text('To\'g\'ri email kiriting'), findsOneWidget);
  });

  test('Profil: belgilar va joylashuv', () {
    final p = Profile.fromMap({
      'id': '1',
      'full_name': 'Test',
      'country': 'Germaniya',
      'city': 'Berlin',
      'open_to_mentoring': true,
      'skills': ['Python'],
    });
    expect(p.location, 'Berlin, Germaniya');
    expect(p.badges, ['Mentorlikka tayyor']);
    expect(p.skills, ['Python']);
  });
}
