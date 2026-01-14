import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('App loads and shows welcome text', (WidgetTester tester) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(const PneumothoraxApp());

    // Verify that the welcome text is shown
    expect(find.text('Welcome to Pneumothorax'), findsOneWidget);
    print('✅ Test 1 PASSED: Welcome page loads correctly');
  });

  testWidgets('Analysis page button exists', (WidgetTester tester) async {
    await tester.pumpWidget(const PneumothoraxApp());

    // Find the X-ray upload button
    final uploadButtons = find.byIcon(Icons.upload_file);
    expect(uploadButtons, findsOneWidget);
    print('✅ Test 2 PASSED: Upload button found');
  });
}
