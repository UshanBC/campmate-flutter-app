import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campmate/main.dart';

void main() {
  testWidgets('CampMate app builds MaterialApp', (WidgetTester tester) async {
    await tester.pumpWidget(const CampMateApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('CampMate'), findsOneWidget);
  });
}
