import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vatandosh/main.dart';

void main() {
  testWidgets('Kirish ekranidan asosiy oynaga o\'tish', (tester) async {
    await tester.pumpWidget(const VatandoshApp());
    expect(find.text('OneID orqali kirish'), findsOneWidget);

    await tester.tap(find.text('OneID orqali kirish'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Lenta'), findsOneWidget);
  });
}
