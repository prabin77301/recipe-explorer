import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/main.dart';
import 'package:recipe_explorer/screens/about_screen.dart';

void main() {
  setUp(() {
    // Use an empty in-memory store so the Favorites screen works in tests.
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App shows the bottom navigation tabs', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
  });

  testWidgets('About screen shows student information', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    expect(find.text('About Recipe Explorer'), findsOneWidget);
    expect(find.text('Developed by: Bhusal Prabin'), findsOneWidget);
    expect(find.text('Student ID: 2024891036'), findsOneWidget);
    expect(find.text('Department: Global IT Engineering'), findsOneWidget);
    expect(find.text('University: Kyungsung University'), findsOneWidget);
  });
}
