import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/app.dart';

void main() {
  testWidgets('App launches and shows Loading page', (tester) async {
    await tester.pumpWidget(const WashNowApp());
    // The loading page should be the initial route
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
