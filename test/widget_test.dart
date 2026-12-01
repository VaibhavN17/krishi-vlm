import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sugarcane_model_bundle/main.dart';

void main() {
  testWidgets('SugarcaneLeafApp renders language picker on first launch', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SugarcaneLeafApp());
    await tester.pumpAndSettle();

    expect(find.text('मराठी'), findsOneWidget);
    expect(find.text('हिंदी'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });
}
