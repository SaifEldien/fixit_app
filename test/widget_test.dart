import 'package:fixit_app/app/fixit_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FixIt builds', (WidgetTester tester) async {
    await tester.pumpWidget(const FixItApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
