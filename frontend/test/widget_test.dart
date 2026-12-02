// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:glow_diet/providers/session.dart';
import 'package:glow_diet/screens/authentication/auth_flow.dart';
import 'package:glow_diet/screens/dashboard/dashboard_screen.dart';
import 'package:glow_diet/screens/main_shell.dart';
import 'package:glow_diet/services/api_client.dart';
import 'package:glow_diet/services/glow_api.dart';
import 'package:glow_diet/services/token_store.dart';
import 'package:glow_diet/theme/app_theme.dart';
import 'package:glow_diet/widgets/common.dart';

void main() {
  testWidgets('Welcome screen opens account registration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AuthFlow()));
    await tester.pumpAndSettle();

    expect(find.text('Glow Diet'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Create account'), findsNWidgets(2));
  });

  testWidgets('Welcome screen scrolls without overflowing a short viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AuthFlow()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Android scrolling does not stretch at its boundaries', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        scrollBehavior: const GlowScrollBehavior(),
        home: ListView(children: const [SizedBox(height: 1800)]),
      ),
    );

    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 240));
    await tester.pumpAndSettle();
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard shows a retry action when its request fails', (
    WidgetTester tester,
  ) async {
    final client = MockClient(
      (http.Request request) async => http.Response(
        '{"error":{"message":"Dashboard request failed"}}',
        503,
      ),
    );
    final session = Session(
      GlowApi(ApiClient(client: client, token: () => 'test-token')),
      TokenStore(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<Session>.value(
        value: session,
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard unavailable'), findsOneWidget);
    expect(find.text('Dashboard request failed'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    session.dispose();
    client.close();
  });

  testWidgets('Compact GlowButton lays out in a row', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              Expanded(child: Text('Workout')),
              GlowButton(label: 'Log', onPressed: null, fullWidth: false),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('GlowCard supports interactive expansion tiles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GlowCard(
            child: ExpansionTile(
              title: Text('Exercise instructions'),
              children: [ListTile(title: Text('Neck turns'))],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard movement ring stays compact on a phone viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient(
      (http.Request request) async => http.Response(
        jsonEncode({
          'greeting': 'Good morning',
          'name': 'Test User',
          'date': '2026-12-02',
          'steps': {
            'count': 1200,
            'target': 8000,
            'percent': 15,
            'caloriesEstimate': 48,
            'estimateLabel': 'Estimate',
          },
          'calories': {'consumed': 0, 'target': 1800},
          'macros': {
            'protein': {'consumed': 0, 'target': 100},
            'carbohydrates': {'consumed': 0, 'target': 200},
            'fiber': {'consumed': 0, 'target': 25},
          },
          'meals': {'breakfast': [], 'lunch': [], 'dinner': [], 'snack': []},
          'workout': null,
          'workoutDone': false,
          'streak': 0,
          'motivation': 'One step at a time.',
          'targetsHidden': false,
          'reminders': [],
        }),
        200,
      ),
    );
    final session = Session(
      GlowApi(ApiClient(client: client, token: () => 'test-token')),
      TokenStore(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<Session>.value(
        value: session,
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily movement'), findsOneWidget);
    expect(tester.getSize(find.byType(RingStat)).width, 104);
    expect(tester.takeException(), isNull);

    session.dispose();
    client.close();
  });

  testWidgets('Main shell keeps content visible above bottom navigation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final requestPaths = <String>[];
    final client = MockClient((http.Request request) async {
      requestPaths.add(request.url.path);
      if (request.url.path.endsWith('/dashboard')) {
        return http.Response(
          jsonEncode({
            'greeting': 'Good morning',
            'name': 'Test User',
            'date': '2026-12-02',
            'steps': {'count': 0, 'target': null, 'percent': null},
            'calories': {'consumed': 0, 'target': null},
            'macros': {
              'protein': {'consumed': 0, 'target': null},
              'carbohydrates': {'consumed': 0, 'target': null},
              'fiber': {'consumed': 0, 'target': null},
            },
            'meals': {'breakfast': [], 'lunch': [], 'dinner': [], 'snack': []},
            'workout': null,
            'workoutDone': false,
            'streak': 0,
            'motivation': 'One step at a time.',
            'targetsHidden': false,
            'reminders': [],
          }),
          200,
        );
      }
      return http.Response('{"error":{"message":"Test API unavailable"}}', 503);
    });
    final session = Session(
      GlowApi(ApiClient(client: client, token: () => 'test-token')),
      TokenStore(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<Session>.value(
        value: session,
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily movement'), findsOneWidget);
    expect(tester.getRect(find.byType(GlowNavBar)).bottom, greaterThan(700));
    expect(requestPaths, hasLength(1));
    expect(requestPaths.single, endsWith('/dashboard'));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Nutrition'));
    await tester.pumpAndSettle();
    expect(requestPaths.any((path) => path.endsWith('/meals')), isTrue);
    expect(tester.takeException(), isNull);

    session.dispose();
    client.close();
  });
}
