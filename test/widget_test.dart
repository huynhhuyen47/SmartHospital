import 'package:flutter_test/flutter_test.dart';
import 'package:smarthospital/shared/widgets/custom_button.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('CustomButton renders properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomButton(
            text: 'Test',
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.text('Test'), findsOneWidget);
  });
}
