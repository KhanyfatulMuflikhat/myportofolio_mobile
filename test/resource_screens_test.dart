import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';

import 'test_helpers.dart';

/// Opens [screen] from a button so that popping it is possible.
Widget launcher(Widget screen) => Scaffold(
  body: Builder(
    builder: (context) => TextButton(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => screen),
      ),
      child: const Text('open'),
    ),
  ),
);

void main() {
  testWidgets('list shows the fetched items', (tester) async {
    final api = fakeApiClient(
      (_) async => http.Response(jsonEncode([experienceJson]), 200),
    );
    await tester.pumpWidget(testApp(const ExperienceListScreen(), client: api));
    await tester.pumpAndSettle();
    expect(find.text('Asisten Dosen'), findsOneWidget);
  });

  testWidgets('list shows the empty message', (tester) async {
    await tester.pumpWidget(testApp(const ExperienceListScreen()));
    await tester.pumpAndSettle();
    expect(find.text('No experiences found.'), findsOneWidget);
  });

  testWidgets('list shows an error with Retry and recovers', (tester) async {
    var fail = true;
    final api = fakeApiClient(
      (_) async => fail
          ? http.Response('boom', 500)
          : http.Response(jsonEncode([experienceJson]), 200),
    );
    await tester.pumpWidget(testApp(const ExperienceListScreen(), client: api));
    await tester.pumpAndSettle();
    expect(find.textContaining('Server error'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Asisten Dosen'), findsOneWidget);
  });

  testWidgets('tapping an item opens its detail screen', (tester) async {
    final api = fakeApiClient(
      (_) async => http.Response(jsonEncode([experienceJson]), 200),
    );
    await tester.pumpWidget(testApp(const ExperienceListScreen(), client: api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asisten Dosen'));
    await tester.pumpAndSettle();
    expect(find.byType(ExperienceDetailScreen), findsOneWidget);
    expect(find.text('Part-Time'), findsOneWidget);
  });

  testWidgets('detail hides Edit and Delete when logged out', (tester) async {
    final screen = ExperienceDetailScreen(
      experience: Experience.fromJson(experienceJson),
    );
    await tester.pumpWidget(testApp(screen));
    expect(find.byIcon(Icons.edit), findsNothing);
    expect(find.byIcon(Icons.delete), findsNothing);
  });

  testWidgets('detail deletes through the API after confirmation', (
    tester,
  ) async {
    late http.Request sent;
    final api = fakeApiClient((request) async {
      sent = request;
      return http.Response('', 204);
    });
    final screen = ExperienceDetailScreen(
      experience: Experience.fromJson(experienceJson),
    );
    await tester.pumpWidget(
      testApp(launcher(screen), client: api, token: 'tok'),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(sent.method, 'DELETE');
    expect(sent.url.path, '/api/v1/experiences/e1/');
    expect(find.text('Deleted.'), findsOneWidget);
  });
}
